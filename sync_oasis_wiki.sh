#!/usr/bin/env bash
set -euo pipefail

# ================= 1. 配置区域 =================
BASE_URL="https://developer.gp.qq.com"
TREE_API="${BASE_URL}/user/docssvr/GetTree"
DOC_API="${BASE_URL}/user/docssvr/GetDocument"
DOC_WEB_PREFIX="${BASE_URL}/oasiswikiweb/#/index?path_hash="

CATEGORY="wiki"                                # 文档分类（wiki 等）
SAVE_DIR="./Oasis_Wiki_Docs"                   # 文档保存根目录
STATE_FILE="./wiki_sync_state.tsv"             # 本地同步状态记录文件

WORKERS=4                                      # 并发拉取数（建议 2~6，过高易限流）
REQUEST_DELAY="0.05"                           # 单线程每次请求前间隔（秒）
ADD_FRONTMATTER=true                           # true: 注入 YAML Frontmatter（含原链接与面包屑）
REWRITE_INTERNAL_LINKS=true                    # true: 将站内 path_hash 链接转为本地相对路径
FIX_RELATIVE_IMAGES=true                       # true: 将站内相对图片路径补全为官网绝对地址
GENERATE_LLMS_TXT=true                         # true: 在根目录生成供 Agent 检索的 llms.txt
PRUNE_DELETED=true                             # true: 自动清理官方已下线的旧文档
FORCE_REFRESH=false                            # true: 忽略本地哈希，强制覆写全部文档
COOKIE="${OASIS_COOKIE:-}"                     # 可选：需要登录态时通过此处或环境变量传入
# ===============================================

while [ $# -gt 0 ]; do
    case "$1" in
        --category) CATEGORY="$2"; shift 2 ;;
        --output) SAVE_DIR="$2"; shift 2 ;;
        --workers) WORKERS="$2"; shift 2 ;;
        --force) FORCE_REFRESH=true; shift ;;
        -h|--help)
            echo "用法: $0 [--category <name>] [--output <dir>] [--workers <n>] [--force]"
            exit 0
            ;;
        *) echo "未知参数: $1" >&2; exit 1 ;;
    esac
done

for cmd in curl python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "[!] 缺少依赖: $cmd" >&2
        exit 1
    fi
done

mkdir -p "$SAVE_DIR"
touch "$STATE_FILE"

python3 - \
    "$BASE_URL" "$TREE_API" "$DOC_API" "$DOC_WEB_PREFIX" \
    "$CATEGORY" "$SAVE_DIR" "$STATE_FILE" \
    "$WORKERS" "$REQUEST_DELAY" \
    "$ADD_FRONTMATTER" "$REWRITE_INTERNAL_LINKS" "$FIX_RELATIVE_IMAGES" \
    "$GENERATE_LLMS_TXT" "$PRUNE_DELETED" "$FORCE_REFRESH" "$COOKIE" <<'PY'
import sys
import os
import re
import json
import time
import hashlib
import posixpath
import subprocess
from concurrent.futures import ThreadPoolExecutor, as_completed
from urllib.parse import urlparse, parse_qs

(
    BASE_URL, TREE_API, DOC_API, DOC_WEB_PREFIX,
    CATEGORY, SAVE_DIR, STATE_FILE,
    WORKERS_S, DELAY_S,
    ADD_FM_S, REWRITE_LINKS_S, FIX_IMGS_S,
    GEN_LLMS_S, PRUNE_S, FORCE_S, COOKIE
) = sys.argv[1:17]

WORKERS = max(1, int(WORKERS_S))
REQUEST_DELAY = float(DELAY_S)
ADD_FRONTMATTER = ADD_FM_S == "true"
REWRITE_INTERNAL_LINKS = REWRITE_LINKS_S == "true"
FIX_RELATIVE_IMAGES = FIX_IMGS_S == "true"
GENERATE_LLMS_TXT = GEN_LLMS_S == "true"
PRUNE_DELETED = PRUNE_S == "true"
FORCE_REFRESH = FORCE_S == "true"

BASE_NETLOC = urlparse(BASE_URL).netloc
CODE_SPLIT_RE = re.compile(r'(```[\s\S]*?```|~~~[\s\S]*?~~~|`[^`\r\n]+`)')
MD_LINK_RE = re.compile(r'(!?\[[^\]]*\])\(([^)\r\n]+)\)')


def api_post(url, payload):
    cmd = [
        "curl", "-fsSL",
        "--retry", "3",
        "--retry-delay", "1",
        "--connect-timeout", "10",
        "--max-time", "25",
        "-H", "accept: application/json, text/plain, */*",
        "-H", "accept-language: zh-CN,zh;q=0.9,en;q=0.8",
        "-H", "cache-control: no-cache",
        "-H", "content-type: application/json",
        "-H", f"origin: {BASE_URL}",
        "-H", "pragma: no-cache",
        "-H", f"referer: {BASE_URL}/oasiswikiweb/",
        "-H", "user-agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
        "-H", "x-requested-with: XMLHttpRequest",
        "-X", "POST",
        "--data-raw", json.dumps(payload, ensure_ascii=False),
        url,
    ]
    if COOKIE:
        cmd.extend(["-H", f"cookie: {COOKIE}"])

    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        raise RuntimeError(f"curl exit {proc.returncode}: {err}")
    res = json.loads(proc.stdout.decode("utf-8"))
    if res.get("code") != 0:
        raise RuntimeError(f"API code={res.get('code')} msg={res.get('msg', '')}")
    return res


def sanitize_segment(seg, fallback):
    cleaned = re.sub(r'[\\/:*?"<>|\r\n\t]+', "_", str(seg)).strip().strip(".")
    cleaned = re.sub(r"\s+", " ", cleaned)
    return cleaned[:100] if cleaned else fallback


def clean_title(s):
    return " ".join(str(s).split()).replace("： ", "：").strip()


def normalize_rel_path(raw_path, trail, title, path_hash):
    """优先使用官方 GetTree 返回的 path（去掉 category/ 前缀），缺失时回退到面包屑路径。"""
    if raw_path:
        p = raw_path.strip().lstrip("/")
        prefix = f"{CATEGORY}/"
        if p.startswith(prefix):
            p = p[len(prefix):]
        parts = [seg for seg in p.split("/") if seg and seg not in (".", "..")]
    else:
        parts = list(trail[:-1]) + [f"{title}.md"]

    if not parts:
        parts = [f"{path_hash}.md"]

    dirs = [sanitize_segment(seg, "dir") for seg in parts[:-1]]
    fname = parts[-1]
    stem, ext = posixpath.splitext(fname)
    if ext.lower() != ".md":
        stem = fname
    stem = sanitize_segment(stem, path_hash)
    return posixpath.join(*dirs, f"{stem}.md") if dirs else f"{stem}.md"


def parse_tree(tree_res):
    items = (tree_res.get("data") or {}).get("items") or []
    docs = []

    def walk(nodes, trail):
        for node in nodes:
            if not isinstance(node, dict) or node.get("hidden"):
                continue
            name = clean_title(node.get("name") or node.get("title") or "")
            cur_trail = trail + ([name] if name else [])
            node_type = node.get("type")
            path_hash = str(node.get("path_hash") or "").strip()

            if node_type == "file" and path_hash:
                title = name or path_hash
                docs.append({
                    "path_hash": path_hash,
                    "title": title,
                    "raw_path": str(node.get("path") or ""),
                    "breadcrumb": cur_trail or [title],
                })

            children = node.get("children") or []
            if children:
                walk(children, cur_trail)

    walk(items, [])

    used = set()
    path_map = {}
    for d in docs:
        cand = normalize_rel_path(d["raw_path"], d["breadcrumb"], d["title"], d["path_hash"])
        if cand.lower() in used:
            base, ext = posixpath.splitext(cand)
            cand = f"{base}_{d['path_hash']}{ext}"
        used.add(cand.lower())
        d["rel_path"] = cand
        path_map[d["path_hash"]] = cand

    return docs, path_map


def encode_md_path(rel_path):
    return (
        rel_path.replace("%", "%25")
        .replace(" ", "%20")
        .replace("(", "%28")
        .replace(")", "%29")
    )


def parse_wiki_target(url):
    u = url.strip()
    if u.startswith("<") and u.endswith(">"):
        u = u[1:-1].strip()

    if u.startswith("#/"):
        frag = u[1:]
    else:
        parsed = urlparse(u)
        if parsed.netloc and parsed.netloc != BASE_NETLOC:
            return None, None
        if "/oasiswikiweb" not in parsed.path:
            return None, None
        frag = parsed.fragment or (("?" + parsed.query) if parsed.query else "")

    if "?" not in frag:
        return None, None
    qs = parse_qs(frag.split("?", 1)[1])
    return (qs.get("path_hash") or [None])[0], (qs.get("anchor") or [None])[0]


def transform_markdown(text, cur_rel, path_map):
    cur_dir = posixpath.dirname(cur_rel) or "."

    def repl(match):
        prefix = match.group(1)
        raw_inner = match.group(2).strip()
        is_image = prefix.startswith("!")

        m_title = re.match(r'^(\S+)(\s+["\'].*["\'])$', raw_inner)
        if m_title:
            target_url, title_suffix = m_title.group(1), m_title.group(2)
        else:
            target_url, title_suffix = raw_inner, ""

        if is_image:
            if FIX_RELATIVE_IMAGES and not target_url.startswith(("http://", "https://", "data:", "//")):
                if target_url.startswith("/"):
                    return f"{prefix}({BASE_URL}{target_url}{title_suffix})"
                cleaned = target_url[2:] if target_url.startswith("./") else target_url
                return f"{prefix}({BASE_URL}/oasiswikiweb/{cleaned}{title_suffix})"
            return match.group(0)

        if REWRITE_INTERNAL_LINKS:
            target_hash, anchor = parse_wiki_target(target_url)
            if target_hash and target_hash in path_map:
                target_rel = path_map[target_hash]
                if target_rel == cur_rel and anchor:
                    new_url = f"#{anchor}"
                else:
                    rel = posixpath.relpath(target_rel, start=cur_dir)
                    new_url = encode_md_path(rel)
                    if anchor:
                        new_url = f"{new_url}#{anchor}"
                return f"{prefix}({new_url}{title_suffix})"

        return match.group(0)

    parts = CODE_SPLIT_RE.split(text)
    for idx in range(0, len(parts), 2):
        parts[idx] = MD_LINK_RE.sub(repl, parts[idx])
    return "".join(parts)


def render_doc(doc, raw_md, path_map):
    body = raw_md.lstrip("\ufeff").replace("\r\n", "\n").rstrip()
    if REWRITE_INTERNAL_LINKS or FIX_RELATIVE_IMAGES:
        body = transform_markdown(body, doc["rel_path"], path_map)

    if ADD_FRONTMATTER:
        crumb = " / ".join(doc["breadcrumb"])
        fm = (
            "---\n"
            f"title: {json.dumps(doc['title'], ensure_ascii=False)}\n"
            f"path_hash: {json.dumps(doc['path_hash'], ensure_ascii=False)}\n"
            f"category: {json.dumps(CATEGORY, ensure_ascii=False)}\n"
            f"breadcrumb: {json.dumps(crumb, ensure_ascii=False)}\n"
            f"source_url: {json.dumps(DOC_WEB_PREFIX + doc['path_hash'], ensure_ascii=False)}\n"
            "---\n\n"
        )
        return fm + body + "\n"
    return body + "\n"


def atomic_write(path, text):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    tmp = f"{path}.tmp.{os.getpid()}"
    with open(tmp, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    os.replace(tmp, path)


def load_state(path):
    state = {}
    if not os.path.exists(path):
        return state
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if not line:
                continue
            cols = line.split("\t")
            # 兼容旧 4 列格式 (hash, ver, sha, rel) 与新 3 列格式 (hash, sha, rel)
            if len(cols) >= 4:
                state[cols[0]] = {"sha": cols[2], "rel": cols[3]}
            elif len(cols) == 3:
                state[cols[0]] = {"sha": cols[1], "rel": cols[2]}
    return state


def main():
    print(f"1. 正在拉取文档目录树 (GetTree, category={CATEGORY})...")
    tree_res = api_post(TREE_API, {"category": CATEGORY})
    docs, path_map = parse_tree(tree_res)
    total = len(docs)
    if total == 0:
        print("[!] 未获取到任何 file 类型文档节点。", file=sys.stderr)
        sys.exit(1)

    old_state = load_state(STATE_FILE)
    print(f"共解析到 {total} 篇文档，启动 {WORKERS} 并发幂等同步...")
    print("-" * 60)

    new_state = {}
    stats = {"updated": 0, "moved": 0, "skipped": 0, "empty": 0, "failed": 0, "pruned": 0}

    def sync_one(doc):
        if REQUEST_DELAY > 0:
            time.sleep(REQUEST_DELAY)
        ph = doc["path_hash"]
        rel = doc["rel_path"]
        target = os.path.join(SAVE_DIR, rel)
        prev = old_state.get(ph)

        res = api_post(DOC_API, {"category": CATEGORY, "path_hash": ph})
        raw_md = (res.get("data") or {}).get("markdown")
        if not isinstance(raw_md, str) or not raw_md.strip():
            return "empty", ph, None, rel

        final_md = render_doc(doc, raw_md, path_map)
        digest = hashlib.sha256(final_md.encode("utf-8")).hexdigest()

        old_rel = prev["rel"] if prev else ""
        old_sha = prev["sha"] if prev else ""

        moved_from = ""
        if old_rel and old_rel != rel:
            old_abs = os.path.join(SAVE_DIR, old_rel)
            if os.path.exists(old_abs):
                if not FORCE_REFRESH and old_sha == digest:
                    os.makedirs(os.path.dirname(target) or ".", exist_ok=True)
                    os.replace(old_abs, target)
                    return "moved", ph, {"sha": digest, "rel": rel}, f"{old_rel} -> {rel}"
                os.remove(old_abs)
                moved_from = old_rel

        if not FORCE_REFRESH and os.path.exists(target) and old_sha == digest:
            return "skipped", ph, {"sha": digest, "rel": rel}, rel

        atomic_write(target, final_md)
        info = f"{moved_from} -> {rel} (含内容更新)" if moved_from else rel
        return "updated", ph, {"sha": digest, "rel": rel}, info

    done = 0
    with ThreadPoolExecutor(max_workers=WORKERS) as pool:
        future_map = {pool.submit(sync_one, d): d for d in docs}
        for fut in as_completed(future_map):
            doc = future_map[fut]
            done += 1
            try:
                status, ph, entry, info = fut.result()
                stats[status] += 1
                if entry:
                    new_state[ph] = entry
                if status == "updated":
                    print(f"[{done}/{total}] 更新文档: {info}")
                elif status == "moved":
                    print(f"[{done}/{total}] 移动路径: {info}")
            except Exception as exc:
                stats["failed"] += 1
                ph = doc["path_hash"]
                if ph in old_state:
                    new_state[ph] = old_state[ph]
                print(f"[{done}/{total}] [!] 失败: {doc['rel_path']} ({ph}) -> {exc}", file=sys.stderr)

    # 清理官方已下线或变为空内容的旧文档
    if PRUNE_DELETED:
        for old_hash, prev in old_state.items():
            if old_hash not in new_state:
                old_abs = os.path.join(SAVE_DIR, prev["rel"])
                if os.path.exists(old_abs):
                    os.remove(old_abs)
                    stats["pruned"] += 1
                    print(f"[清理下线文档] {prev['rel']}")

    # 清理空目录
    for root, dirs, files in os.walk(SAVE_DIR, topdown=False):
        if os.path.abspath(root) != os.path.abspath(SAVE_DIR) and not dirs and not files:
            os.rmdir(root)

    # 按 path_hash 排序保存状态文件（无变动不落盘，保持 git diff 干净）
    state_lines = [f"{k}\t{v['sha']}\t{v['rel']}" for k, v in sorted(new_state.items())]
    state_text = ("\n".join(state_lines) + "\n") if state_lines else ""
    old_state_text = open(STATE_FILE, "r", encoding="utf-8").read() if os.path.exists(STATE_FILE) else ""
    if state_text != old_state_text:
        atomic_write(STATE_FILE, state_text)

    # 按官方目录树顺序生成 llms.txt（无变动不落盘）
    if GENERATE_LLMS_TXT:
        llms_lines = [
            f"# 绿洲启元官方文档镜像 ({CATEGORY})",
            "",
            "> 供 Agent 检索使用的文档目录索引。",
            "",
        ]
        for d in docs:
            if d["path_hash"] in new_state:
                crumb = " / ".join(d["breadcrumb"])
                safe_rel = encode_md_path(d["rel_path"])
                llms_lines.append(f"- [{crumb}](./{safe_rel}) — [官方页面]({DOC_WEB_PREFIX}{d['path_hash']})")
        llms_text = "\n".join(llms_lines) + "\n"
        llms_path = os.path.join(SAVE_DIR, "llms.txt")
        old_llms = open(llms_path, "r", encoding="utf-8").read() if os.path.exists(llms_path) else ""
        if llms_text != old_llms:
            atomic_write(llms_path, llms_text)

    print("-" * 60)
    print(
        f"同步完成！更新: {stats['updated']} | 移动: {stats['moved']} | "
        f"跳过: {stats['skipped']} | 空节点: {stats['empty']} | "
        f"清理: {stats['pruned']} | 失败: {stats['failed']}"
    )


if __name__ == "__main__":
    main()
PY
