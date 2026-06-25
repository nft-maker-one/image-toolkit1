# Image Toolkit Plugin — 结构详解与发布教程

本文档从三个层面讲解这个插件：**结构剖析**、**本地打包安装**、**远程发布到 Marketplace**。

---

## 一、插件结构剖析

### 1.1 完整目录树

```
image-toolkit/                        ← 插件根目录
├── .claude-plugin/
│   └── plugin.json                   ← [必须] 插件清单文件
├── skills/                           ← [可选] 技能目录
│   ├── crop/
│   │   └── SKILL.md                  ← 裁剪技能定义
│   ├── rotate/
│   │   └── SKILL.md                  ← 旋转技能定义
│   └── grayscale/
│       └── SKILL.md                  ← 灰度转换技能定义
├── agents/                           ← [可选] Agent 目录
│   └── image-processor.md            ← 图像处理 Agent
├── hooks/                            ← [可选] 钩子目录
│   └── hooks.json                    ← 钩子配置
├── scripts/                          ← [可选] 辅助脚本
│   └── validate-image.sh            ← 图像校验脚本
├── LICENSE                           ← 开源协议
└── README.md                         ← 使用说明
```

> **关键规则**：`skills/`、`agents/`、`hooks/` 等目录必须放在**插件根目录**下，不能放进 `.claude-plugin/` 里。`.claude-plugin/` 目录内只有 `plugin.json`。

### 1.2 plugin.json — 插件清单

```json
{
  "name": "image-toolkit",          // 唯一标识符，同时也是命名空间前缀
  "displayName": "Image Toolkit",   // 显示名称（可含空格）
  "version": "1.0.0",               // 语义化版本号
  "description": "...",             // 插件简述，在插件管理器中显示
  "author": {
    "name": "Jerry",
    "email": "G250010@e.ntu.edu.sg"
  },
  "homepage": "https://...",        // 文档链接
  "repository": "https://...",      // 源码仓库
  "license": "MIT",                 // 协议标识
  "keywords": ["image", "crop"]     // 发现标签
}
```

**字段说明：**

| 字段 | 必需 | 作用 |
|------|------|------|
| `name` | 是 | 唯一标识 + 命名空间。skill 会变成 `/image-toolkit:crop` |
| `displayName` | 否 | UI 显示用的可读名称，默认回退到 `name` |
| `version` | 否 | 设置后用户只在你 bump 版本时收到更新；不设置则每次 git commit 都算新版本 |
| `description` | 否 | 在 `/plugin` 界面浏览时展示 |
| `author` | 否 | 归属信息 |
| `homepage` | 否 | 外链到文档 |
| `repository` | 否 | 外链到源码 |
| `license` | 否 | 协议标识符 |
| `keywords` | 否 | 帮助在 marketplace 中被搜索到 |

**高级字段**（本插件未用到，但你可以按需添加）：

| 字段 | 作用 |
|------|------|
| `skills` | 自定义 skills 目录路径，如 `"./custom/skills/"` |
| `agents` | 自定义 agents 文件路径数组 |
| `hooks` | 自定义 hooks.json 路径 |
| `mcpServers` | 内联或指向 `.mcp.json` 的 MCP 服务器配置 |
| `lspServers` | 内联或指向 `.lsp.json` 的 LSP 服务器配置 |
| `outputStyles` | 自定义输出样式目录 |
| `defaultEnabled` | 安装后是否默认启用（默认 `true`） |
| `dependencies` | 声明依赖的其他插件 |

### 1.3 SKILL.md — 技能定义

每个技能是 `skills/<名称>/SKILL.md` 文件。以 `crop` 为例：

```yaml
---
name: crop                           # 技能名，调用时 /image-toolkit:crop
description: Crop images to ...      # Claude 根据此描述判断何时自动使用
argument-hint: <image_path> [l t r b] # 在 /help 中展示的参数提示
allowed-tools: [Read, Bash, Write]   # 预授权的工具列表，减少权限弹窗
---
```

**Frontmatter 字段一览：**

| 字段 | 用途 |
|------|------|
| `name` | 技能标识符 |
| `description` | 触发条件——Claude 据此决定是否自动调用 |
| `argument-hint` | 用户 `/help` 时看到的参数格式提示 |
| `allowed-tools` | 此 skill 可以免弹窗使用的工具 |
| `disable-model-invocation` | 设为 `true` 则 Claude 不会自动触发，只能用户手动 `/xxx` 调用 |
| `model` | 覆盖使用的模型（`haiku`、`sonnet`、`opus`） |
| `version` | 技能版本号 |

Frontmatter 之后是 Markdown 正文，即给 Claude 的详细指令。正文中可以用 `$ARGUMENTS` 占位符接收用户输入。

**两种技能类型：**
- **用户调用型**：用户显式输入 `/image-toolkit:crop photo.jpg 0 0 100 100`
- **模型调用型**：Claude 根据 `description` 判断是否自动启用（去掉 `disable-model-invocation` 即可）

### 1.4 Agent 定义

文件位于 `agents/image-processor.md`：

```yaml
---
name: image-processor
description: Image processing specialist...   # Claude 据此判断何时调用
model: sonnet                                 # 使用的模型
tools: Read, Write, Edit, Bash, Grep, Glob    # 可用工具
---
```

**Agent Frontmatter 字段：**

| 字段 | 用途 |
|------|------|
| `name` | Agent 标识符 |
| `description` | 何时触发此 Agent |
| `model` | 指定模型：`haiku`、`sonnet`、`opus` |
| `tools` | 允许使用的工具列表 |
| `disallowedTools` | 禁止使用的工具列表 |
| `effort` | 推理强度：`low`、`medium`、`high` |
| `maxTurns` | 最大对话轮数 |
| `isolation` | 设为 `"worktree"` 在独立 git worktree 中运行 |
| `background` | 是否后台运行 |

Frontmatter 之后是系统提示词，描述 Agent 的角色、能力和行为约束。

### 1.5 hooks.json — 事件钩子

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash \"${CLAUDE_PLUGIN_ROOT}/scripts/validate-image.sh\""
          }
        ]
      }
    ]
  }
}
```

**核心概念：**

- **事件类型**：`SessionStart`、`UserPromptSubmit`、`PreToolUse`、`PostToolUse`、`Stop`、`SubagentStart` 等（共 20+ 种）
- **matcher**：过滤触发条件。`"Write|Edit"` 表示在 Write 或 Edit 工具使用后触发
- **hook type**：
  - `command` — 执行 shell 命令
  - `http` — 发送 POST 请求到 URL
  - `mcp_tool` — 调用 MCP 服务器上的工具
  - `prompt` — 用 LLM 评估一段 prompt
  - `agent` — 运行一个带工具的 Agent 做验证

**环境变量**：`${CLAUDE_PLUGIN_ROOT}` 自动指向插件的安装目录，用于引用插件内部的脚本和资源。

---

## 二、本地打包与安装

### 方式 A：`--plugin-dir` 开发模式（推荐开发阶段使用）

直接指向本地目录，无需任何安装步骤：

```bash
# 确保依赖可用
pip3 install Pillow

# 启动 Claude Code 并加载插件
claude --plugin-dir ./image-toolkit
```

验证加载成功：
```
# 在 Claude Code 中输入
/help                          # 应该能看到 image-toolkit:crop 等命令
/image-toolkit:crop            # 测试裁剪技能
```

开发过程中修改了 SKILL.md 会即时生效；修改了 hooks、agents、.mcp.json 需要执行 `/reload-plugins`。

也支持加载 zip 压缩包：
```bash
cd image-toolkit && zip -r ../image-toolkit.zip . && cd ..
claude --plugin-dir ./image-toolkit.zip
```

### 方式 B：Skills 目录安装（个人持久化）

将插件放到 `~/.claude/skills/` 下，Claude Code 启动时自动加载：

```bash
cp -r ./image-toolkit ~/.claude/skills/image-toolkit
```

下次启动 Claude Code 时，插件以 `image-toolkit@skills-dir` 的身份自动加载，无需每次传 `--plugin-dir`。

管理命令：
```bash
# 禁用
claude plugin disable image-toolkit@skills-dir

# 重新启用
claude plugin enable image-toolkit@skills-dir
```

### 方式 C：项目级 Skills 目录安装（团队共享）

将插件放到项目的 `.claude/skills/` 下并提交到 git：

```bash
cp -r ./image-toolkit .claude/skills/image-toolkit
git add .claude/skills/image-toolkit
git commit -m "feat: add image-toolkit plugin"
```

团队成员 clone 后首次启动 Claude Code，通过信任对话框确认后自动加载。

> 注意：项目级插件只从你启动 Claude Code 的那个目录的 `.claude/skills/` 加载，不会向上遍历到仓库根目录。

### 方式 D：脚手架创建（空白起步）

如果从零开始，Claude Code 提供了初始化命令：

```bash
claude plugin init my-plugin-name
```

会在 `~/.claude/skills/my-plugin-name/` 下生成一个带 `.claude-plugin/plugin.json` 和起步 `SKILL.md` 的模板。

---

## 三、远程发布到 Marketplace

### 3.1 发布前准备

#### 步骤 1：验证插件

```bash
# 基础验证
claude plugin validate ./image-toolkit

# 严格模式（CI 推荐，拼写错误字段也会报错）
claude plugin validate ./image-toolkit --strict
```

#### 步骤 2：确保结构完整

检查清单：
- [ ] `.claude-plugin/plugin.json` 存在且 `name` 字段已设置
- [ ] 所有 SKILL.md 都有 `description` 字段
- [ ] hooks.json 格式正确
- [ ] README.md 包含安装和使用说明
- [ ] LICENSE 文件存在

#### 步骤 3：初始化 Git 仓库并推送

```bash
cd image-toolkit
git init
git add .
git commit -m "feat: initial image-toolkit plugin"
git remote add origin https://github.com/your-username/image-toolkit.git
git push -u origin main
```

### 3.2 发布路径 A：创建自己的 Marketplace（团队/个人分发）

这是最灵活的方式，适合团队内部分发或个人发布。

#### 步骤 1：创建 Marketplace 仓库

```bash
mkdir my-marketplace
cd my-marketplace
git init
mkdir .claude-plugin
```

#### 步骤 2：编写 marketplace.json

创建 `.claude-plugin/marketplace.json`：

```json

```json
{
  "name": "my-marketplace",
  "description": "My personal plugin marketplace",
  "owner": {
    "name": "your_name",
    "email": "your_email"
  },
  "plugins": [
    {
      "name": "image-toolkit",
      "description": "Image processing — crop, rotate, and grayscale conversion",
      "author": { "name": "Jerry" },
      "category": "development",
      "source": {
        "source": "github",
        "repo": "your-username/image-toolkit"
      },
      "homepage": "https://github.com/your-username/image-toolkit"
    }
  ]
}
```

**source 类型支持：**

| 字段 | 类型 | 说明 |
|------|------|------|
| `name` | string | marketplace 的唯一标识符 |
| `owner` | object | 维护者信息，至少包含 `name` 字段 |
| `plugins` | array | 插件列表 |

Git-based source 还可以指定 `ref`（分支/tag）和 `sha`（锁定到特定 commit）。

#### 步骤 3：推送 Marketplace 仓库

```bash
git add .
git commit -m "feat: add image-toolkit to marketplace"
git remote add origin https://github.com/your-username/my-marketplace.git
git push -u origin main
```

#### 步骤 4：用户安装流程

用户执行以下命令添加你的 marketplace：

```bash
# 添加 marketplace
claude plugin marketplace add your-username/my-marketplace

# 浏览可用插件
# 在 Claude Code 中输入 /plugin > Discover

# 安装插件
claude plugin install image-toolkit@my-marketplace

# 或使用 /plugin install image-toolkit@my-marketplace
```

#### 私有仓库

如果是团队内部使用，marketplace 仓库可以设为 private。用户只要有仓库的读权限（通过 `gh auth login` 认证），就能正常添加和安装。

### 3.3 发布路径 B：提交到 Anthropic 社区 Marketplace

Anthropic 维护两个官方 marketplace：

| Marketplace | 说明 |
|-------------|------|
| `claude-plugins-official` | Anthropic 官方维护的插件，由 Anthropic 自行决定收录 |
| `claude-community` | 社区插件，经审核后收录，任何人可提交 |

#### 提交步骤：

1. **确保插件仓库已公开**并推送到 GitHub

2. **运行验证**：
   ```bash
   claude plugin validate ./image-toolkit --strict
   ```

3. **提交审核**（二选一）：
   - **claude.ai 表单**：`claude.ai/admin-settings/directory/submissions/plugins/new`
     （需要 Team 或 Enterprise 组织 + 目录管理权限）
   - **Console 表单**：`platform.claude.com/plugins/submit`
     （个人开发者使用）

4. **审核流程**：
   - 自动化安全扫描
   - 与 `claude plugin validate` 相同的检查
   - 人工审核

5. **审核通过后**：
   - 插件被锁定到特定 commit SHA 并录入 `anthropics/claude-plugins-community` 目录
   - CI 会在你推送新 commit 时自动更新 pin
   - 目录每日同步，可能有延迟

6. **用户安装**：
   ```bash
   # 用户先添加社区 marketplace（只需一次）
   claude plugin marketplace add anthropics/claude-plugins-community

   # 安装你的插件
   claude plugin install image-toolkit@claude-community
   ```

### 3.4 版本管理策略

| 策略 | 做法 | 效果 |
|------|------|------|
| **显式版本** | 在 plugin.json 中设置 `"version": "1.0.0"` | 用户只在你 bump 版本号时收到更新 |
| **Git SHA 跟踪** | 不设置 version 字段 | 每次 git commit 都视为新版本，用户总是获取最新 |

推荐稳定发布使用显式版本，开发阶段使用 Git SHA 跟踪。

### 3.5 更新已发布的插件

```bash
# 修改代码
# ...

# 更新版本号（如果使用显式版本）
# 编辑 .claude-plugin/plugin.json 中的 version 字段

# 提交并推送
git add .
git commit -m "feat: add batch processing support"
git push

# 如果是自建 marketplace，更新 marketplace 仓库（如需锁定新 SHA）
# 如果是社区 marketplace，CI 自动更新
```

用户端刷新：
```bash
claude plugin marketplace update
# 或在 Claude Code 中 /plugin > Update
```

---

## 四、快速参考

### 常用命令

| 命令 | 作用 |
|------|------|
| `claude --plugin-dir ./path` | 开发模式加载本地插件 |
| `claude plugin init name` | 脚手架创建新插件 |
| `claude plugin validate ./path` | 验证插件结构 |
| `claude plugin validate ./path --strict` | 严格验证 |
| `claude plugin install name@marketplace` | 从 marketplace 安装 |
| `claude plugin disable name` | 禁用插件 |
| `claude plugin enable name` | 启用插件 |
| `claude plugin marketplace add owner/repo` | 添加 marketplace |
| `claude plugin marketplace update` | 刷新 marketplace |
| `/reload-plugins` | 会话内重新加载所有插件 |
| `/help` | 查看已加载的 skill 列表 |
| `/plugin` | 打开插件管理界面 |

### 插件组件速查

| 组件 | 位置 | 作用 |
|------|------|------|
| 清单 | `.claude-plugin/plugin.json` | 插件元数据 |
| 技能 | `skills/<name>/SKILL.md` | 可调用的技能 |
| 命令 | `commands/<name>.md` | 旧版技能格式 |
| Agent | `agents/<name>.md` | 子代理定义 |
| 钩子 | `hooks/hooks.json` | 事件处理 |
| MCP | `.mcp.json` | 外部工具集成 |
| LSP | `.lsp.json` | 语言服务器 |
| 监控 | `monitors/monitors.json` | 后台监控 |
| 可执行文件 | `bin/` | 添加到 Bash PATH |
| 默认设置 | `settings.json` | 插件启用时的默认配置 |
| 主题 | `themes/` | 颜色主题 |
