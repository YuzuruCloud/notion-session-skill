# notion-session

一个将 Notion 作为持久状态层的 Claude 技能，用于跨会话的项目管理和学习追踪。

**解决的问题**：Claude 在会话之间没有记忆。如果你正在进行一个长期项目或跨多个会话学习某个复杂主题，对话结束后所有上下文都会丢失。

**解决方案**：每次会话时，Claude 从 Notion 读取当前状态，执行任务，然后将更新后的状态写回。你的 Notion 工作区成为 Claude 所缺乏的持久记忆。

---

## 工作原理

```
开始新对话
      ↓
Claude 读取你的 Notion 页面（项目状态或知识页面）
      ↓
输出 5 行状态摘要 → 你确认
      ↓
开始工作（编码、分析、学习、设计）
      ↓
你说 "archive" → Claude 将结果写回 Notion
      ↓
安全关闭对话 —— 状态已保存
```

---

## 快速开始

### 1. 安装技能

从 [Releases](../../releases) 下载 `notion-session-skill.zip`，解压后将 `.skill` 文件上传至：
Claude.ai → 设置 → 技能 → 上传技能

### 2. 连接 Notion

确保你的 Claude 账号已连接 **Notion MCP**。
Claude.ai → 设置 → 集成 → Notion

### 3. 第一次会话

开始新对话并说：

```
Set up Notion session
```

Claude 将自动创建：
- 一个中心页面（"Claude × Notion"）
- 一个项目数据库
- 一个知识数据库
- 一个配置页面（"Claude Session Config"），作为整体的锚点

### 4. 开始工作

```
Continue [项目名称]
```
```
Start learning [主题]
```
```
What should I work on today?
```

### 5. 结束每次会话

```
Archive
```

Claude 将总结已完成的工作，更新所有相关 Notion 字段，并确认已保存的内容。

---

## 与现有 Notion 设置配合使用

如果你在 Notion 中已有项目或知识数据库：

```
Connect to my existing Notion setup
```

Claude 将询问你的数据库 URL，并只创建配置页面——不会创建新的数据库。

---

## 打包成 skill 文件

Claude 技能必须是**单个自包含文件**。由于 `SKILL.md` 引用了 `references/` 下的文件，
需要先将它们合并打包。

### 构建

```bash
chmod +x build.sh
./build.sh
# → notion-session-skill.zip
```

可选——指定自定义输出路径：

```bash
./build.sh dist/notion-session-skill.zip
```

### 构建过程

```
SKILL.md  +  references/templates.md  +  references/workflows.md
                            ↓
                   notion-session-skill.zip   （单个合并文件）
```

输出文件保留 `SKILL.md` 顶部的 frontmatter（Claude 用它识别技能名称和触发条件），
然后以 `---` 分隔符追加各参考文件内容。

### 上传

1. 运行 `./build.sh` → 得到 `notion-session-skill.zip`
2. 在 Claude.ai：**设置 → 技能 → 上传技能**
3. 选择 `notion-session-skill.zip`

发布 Release 时，将构建好的 `.skill` 文件作为附件上传，用户无需克隆仓库或运行构建步骤。

---

## 在 Claude Code CLI 中使用

Claude Code 从 `~/.claude/skills/`（全局）或 `.claude/skills/`（项目级）加载技能。
构建好的 `.skill` 文件本质上是一个 Markdown 文件，直接复制到该目录即可。

### 一步构建并安装

```bash
./build.sh --install
# Built: notion-session-skill.zip (N lines)
# Installed: ~/.claude/skills/notion-session-skill.md
```

### 或手动安装

```bash
unzip -p notion-session-skill.zip notion-session-skill.skill > ~/.claude/skills/notion-session-skill.md
```

安装后，技能在每次 Claude Code 会话中自动生效，触发短语与网页版相同（`continue [项目]`、`archive` 等）。

> **注意**：Notion MCP 也需要在 Claude Code 中配置。在 MCP 设置文件中添加
> （`~/.claude/mcp.json` 或项目级 `.claude/mcp.json`）。

---

## 技能结构

```
notion-session/
├── SKILL.md                  ← 核心技能逻辑（frontmatter 在此定义）
├── build.sh                  ← 将所有文件打包成 notion-session-skill.zip
└── references/
    ├── templates.md          ← 页面模板（项目、知识、中心、配置）
    └── workflows.md          ← 边缘情况的详细流程
```

### 配置页面

设置完成后，一个名为 **"Claude Session Config"** 的页面将存在于你的 Notion 工作区中。它存储了数据库的 URL，以便 Claude 在每次会话开始时找到它们。

你可以将此页面移动到工作区的任意位置，但**不要重命名它**——技能通过名称来搜索它。

---

## 触发短语

技能在以下短语时激活：

| 你说的话 | 发生的事情 |
|---|---|
| `continue [项目]` | 加载项目状态，汇总，等待确认 |
| `open [项目]` | 同上 |
| `start learning [主题]` | 创建知识页面，开始第一次会话 |
| `go deeper on [主题]` | 加载知识页面，从上次方向继续 |
| `archive` | 将会话结果写回 Notion |
| `sync to Notion` | 同上 |
| `what should I work on?` | 列出所有活跃项目 + 理解最浅的知识主题 |
| `set up Notion session` | 运行首次设置 |

---

## 知识深度等级

使用知识页面时，Claude 以 1–5 的等级追踪你的理解程度：

| 等级 | 含义 |
|-------|---------|
| 1 | 初次接触——知道它的存在 |
| 2 | 基本概念——能解释它是什么 |
| 3 | 机制理解——了解它如何工作 |
| 4 | 框架掌握——能用它做决策 |
| 5 | 精通——能教授它，处理边缘情况 |

一次对话很少能跨越超过一个等级。这是有意为之——真正的理解需要时间。

---

## 要求

- 支持技能的 Claude.ai，**或** Claude Code CLI（将技能安装到 `~/.claude/skills/`）
- 已连接 Claude 的 Notion MCP
- 一个 Notion 账号（免费版即可）

---

## 设计说明

**为什么选择 Notion 而不是普通文档？**
Notion 的 MCP 集成让 Claude 能够读写结构化数据（数据库、属性），而不仅仅是自由格式文本。项目数据库和知识数据库有类型化字段（状态、深度等级、日期），使系统可查询——"显示所有活跃项目"或"按深度升序排序"之所以有效，是因为数据是结构化的。

**为什么使用配置页面而不是硬编码？**
每个用户的 Notion 有不同的数据库 ID。配置页面是通用技能逻辑与用户特定工作区之间的适配器。这也意味着你可以将技能指向不同的数据库，而无需重新安装。

**为什么不直接使用 Claude 的记忆功能？**
Claude 的内置记忆可以跨会话存储事实，但它并不适合存储结构化状态，例如"某个软件项目的当前下一步列表"或"我对某个主题建立的完整心智模型"。Notion 提供了一个有历史记录、结构化且可手动编辑的真正文档。

---

## 许可证

MIT
