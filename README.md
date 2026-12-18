# 绿洲启元开发者文档镜像（Oasis Developer Docs Mirror）

和平精英「绿洲启元」编辑器**官方 Wiki 文档**与**工坊教学课程文档**的自动化幂等镜像仓库，专为开发者离线查阅及 **AI Agent（Cursor、Claude Code 等）** 本地检索优化。

- 官方文档来源：[绿洲启元官方 Wiki](https://developer.gp.qq.com/oasiswikiweb/) · [工坊教学视频与文档](https://developer.gp.qq.com/video/)
- 同步策略：GitHub Actions 定时增量同步，无变动不产生多余 Commit

---

## 🤖 AI Agent 使用指引

本仓库已对 Markdown 文档做了 Agent 友好化处理：

1. **优先读取索引入口**：让 Agent 先读取 [`Oasis_Wiki_Docs/llms.txt`](./Oasis_Wiki_Docs/llms.txt) 获取全站 Wiki 标题、分类路径与本地相对路径，再按需精准读取具体 `.md` 文件，避免盲目全目录扫描。
2. **支持站内跳转追踪**：所有 Wiki 文档内部的 `path_hash` 跳转链接均已改写为本地相对路径，Agent 可直接顺着文档内链继续阅读关联章节。
3. **保留官方溯源信息**：每篇 Wiki 文档顶部均包含 YAML Frontmatter（`title`、`breadcrumb`、`path_hash`、`source_url`），方便 Agent 在回答中附带官方原链。

**示例提示词（适用于 Cursor / Claude Code 等本地 Agent）：**

> 请先查阅 `Oasis_Wiki_Docs/llms.txt` 定位与「XXX」相关的绿洲启元官方文档路径，再读取对应 Markdown 文件回答我的问题；如涉及配套案例或入门教学，可补充检索 `Oasis_Course_Docs/` 目录。

---

## 📚 官方 Wiki 文档（`Oasis_Wiki_Docs/`）

<!-- WIKI_TREE_START -->
```text
（提交后运行一次 Update README Directory Tree 工作流自动填充）
```
<!-- WIKI_TREE_END -->

---

## 🎓 工坊教学课程文档（`Oasis_Course_Docs/`）

<!-- TREE_START -->
```text
（提交后运行一次 Update README Directory Tree 工作流自动填充）
```
<!-- TREE_END -->

---

## ⚙️ 同步机制与目录说明

| 内容 | 目录 / 状态文件 | 同步脚本与自动触发频率 |
| :--- | :--- | :--- |
| 官方 Wiki | `Oasis_Wiki_Docs/` · `wiki_sync_state.tsv` | `sync_oasis_wiki.sh`（每天 02:30 UTC+8） |
| 工坊教学课程 | `Oasis_Course_Docs/` · `course_sync_state.tsv` | `sync_oasis_course.sh`（每周一 03:00 UTC+8） |
| README 目录树 | `README.md` | `update-readme.yml`（文档有变更时自动触发） |

---

## 🛠️ 本地手动同步

仅依赖系统自带的 `curl` 与 `python3`，无需安装额外第三方包：

```bash
# 幂等同步官方 Wiki 文档
./sync_oasis_wiki.sh

# 强制全量刷新 Wiki 文档
./sync_oasis_wiki.sh --force

# 幂等同步工坊教学课程文档
./sync_oasis_course.sh
```

---

## 📄 说明

本仓库仅对绿洲启元官方公开文档做自动化归档与格式化镜像，方便开发者与 AI 工具检索，文档原始版权归腾讯《和平精英》绿洲启元官方所有。
