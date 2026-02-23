# 🔑 Claude Auth Key 完整指南

## 这是什么？
这是一份完整的 Claude Code CLI OAuth 授权教程。当你的 Auth Key 过期、OpenClaw 断线、或需要在新电脑设置时，按照这个指南操作就能恢复。

**重要**：Auth Key 会过期！定期检查状态，过期就重新生成。

---

## 📋 目录
1. [环境准备（从零开始）](#1-环境准备从零开始)
2. [安装 Claude Code CLI](#2-安装-claude-code-cli)
3. [生成 Auth Key（登录授权）](#3-生成-auth-key登录授权)
4. [验证登录状态](#4-验证登录状态)
5. [OpenClaw 集成配置](#5-openclaw-集成配置)
6. [Auth Key 过期处理](#6-auth-key-过期处理)
7. [故障排除](#7-故障排除)
8. [技术参考](#8-技术参考)

---

## 1. 环境准备（从零开始）

### 1.1 确认操作系统
- macOS（推荐）/ Linux / Windows
- 本教程以 macOS 为主

### 1.2 安装 Homebrew（如果没有）
打开 **终端**（Terminal.app），输入：
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```
按提示完成安装。

### 1.3 安装 Node.js（如果没有）
```bash
brew install node
```
验证：
```bash
node --version   # 应该显示 v18+ 或更高
npm --version    # 应该显示 9+ 或更高
```

### 1.4 安装浏览器
需要一个浏览器来完成 OAuth 授权。以下任选一个：

**Google Chrome（推荐）**：
- 下载：https://www.google.com/chrome/
- 安装后打开，登录你的 Google 账号

**DuckDuckGo Browser**：
- 下载：https://duckduckgo.com/app
- 也可以用

**Safari**：
- macOS 自带，直接用

**任何浏览器都行**，只要能打开 claude.ai 并登录。

### 1.5 确认你有 Claude 订阅
- 打开 https://claude.ai 并登录
- 确认你有 **Pro**（$20/月）或 **Max**（$100/$200/月）订阅
- 免费用户无法使用 Claude Code

---

## 2. 安装 Claude Code CLI

### 2.1 安装
```bash
npm install -g @anthropic-ai/claude-code
```

### 2.2 验证安装
```bash
claude --version
```
应该显示类似 `2.1.50 (Claude Code)` 的版本号。

### 2.3 如果安装失败
```bash
# 权限问题：
sudo npm install -g @anthropic-ai/claude-code

# 或者用 npx 临时运行（不安装）：
npx @anthropic-ai/claude-code
```

---

## 3. 生成 Auth Key（登录授权）

### ⚠️ 这是最关键的步骤！

### 3.1 运行登录命令
```bash
claude auth login
```

### 3.2 浏览器会自动打开
- 如果浏览器**自动打开了** → 跳到步骤 3.3
- 如果浏览器**没有打开** → 终端会显示一个链接，像这样：
  ```
  If the browser didn't open, visit: https://claude.ai/oauth/authorize?code=true&client_id=...
  ```
  **复制这个完整链接**，粘贴到任何浏览器地址栏打开

### 3.3 在浏览器中授权
1. 如果没登录 claude.ai → 先登录（用 Google 或邮箱）
2. 看到授权页面 → 点 **"Authorize"** 或 **"允许"**
3. 页面会显示 "Authorization successful" 或类似提示
4. **不要关闭终端！** 等终端显示 "Login successful"

### 3.4 确认成功
终端应该显示：
```
Login successful.
```

### ❌ 常见错误

**错误：授权后终端没反应**
- 原因：终端的 `claude auth login` 进程已经被关掉了
- 解决：重新运行 `claude auth login`，**不要在授权完成前关闭终端**

**错误：浏览器显示错误页面**
- 原因：链接过期了（约5分钟有效）
- 解决：重新运行 `claude auth login` 生成新链接

**错误：选择了默认浏览器但打开的不对**
- 解决：不管它，手动复制链接到你想用的浏览器打开

---

## 4. 验证登录状态

### 4.1 检查状态
```bash
claude auth status
```

### 4.2 正确的输出
```json
{
  "loggedIn": true,
  "authMethod": "claude.ai",
  "apiProvider": "firstParty",
  "email": "你的邮箱@example.com",
  "orgId": "xxx-xxx-xxx",
  "subscriptionType": "max"
}
```

### 4.3 关键字段说明
| 字段 | 含义 | 正确值 |
|------|------|--------|
| loggedIn | 是否已登录 | **true** |
| authMethod | 认证方式 | **claude.ai** |
| subscriptionType | 订阅类型 | **max** 或 **pro** |

### 4.4 快速测试
```bash
claude -p "说你好"
```
如果返回"你好"之类的回复，说明一切正常！

---

## 5. OpenClaw 集成配置

### 5.1 确认 OpenClaw 已安装
```bash
openclaw --version
```

### 5.2 OpenClaw 调用 Claude Code
Auth Key 登录后，OpenClaw 自动能用 Claude Code（同一台电脑共享登录状态）。

测试：
```bash
# 在 OpenClaw 对话中，AI 可以执行：
claude -p "你好"
```

### 5.3 OpenClaw 操控 Claude Code 做开发
```bash
# 简单任务（print模式，执行完输出结果）
claude -p "写一个Python hello world脚本" 

# 全自动模式（跳过所有权限确认）
claude -p "创建一个REST API" --dangerously-skip-permissions

# 在指定目录工作
cd ~/my-project && claude -p "修复这个bug"

# 交互模式（适合复杂任务）
cd ~/my-project && claude
```

### 5.4 配合 SpecKit 规格驱动开发
```bash
# 安装 SpecKit
uv tool install specify-cli --from git+https://github.com/github/spec-kit.git

# 初始化项目
specify init my-project --ai claude

# 进入项目
cd my-project

# 启动 Claude Code
claude

# 在 Claude Code 中使用以下命令：
# /speckit.constitution  → 定义项目原则
# /speckit.specify       → 描述需求
# /speckit.plan          → 技术规划
# /speckit.tasks         → 生成任务
# /speckit.implement     → 执行开发
```

---

## 6. Auth Key 过期处理

### ⚠️ Auth Key 会过期！

### 6.1 如何知道过期了
```bash
claude auth status
```
如果显示：
```json
{
  "loggedIn": false,
  "authMethod": "none"
}
```
→ **Auth Key 已过期，需要重新生成**

### 6.2 重新生成（3步搞定）
```bash
# 1. 先登出旧的
claude auth logout

# 2. 重新登录
claude auth login

# 3. 浏览器授权后验证
claude auth status
```

### 6.3 自动检查脚本
把这个脚本保存为 `check-auth.sh`，定期运行：

```bash
#!/bin/bash
# 检查 Claude Auth Key 是否有效
STATUS=$(claude auth status 2>&1)
LOGGED_IN=$(echo "$STATUS" | grep -o '"loggedIn": true')

if [ -z "$LOGGED_IN" ]; then
    echo "⚠️ Claude Auth Key 已过期！"
    echo "请运行: claude auth login"
    echo ""
    echo "完整状态:"
    echo "$STATUS"
    exit 1
else
    echo "✅ Claude Auth Key 有效"
    EMAIL=$(echo "$STATUS" | grep -o '"email": "[^"]*"')
    SUB=$(echo "$STATUS" | grep -o '"subscriptionType": "[^"]*"')
    echo "  $EMAIL"
    echo "  $SUB"
    exit 0
fi
```

使用方法：
```bash
chmod +x check-auth.sh
./check-auth.sh
```

### 6.4 设置定期提醒（OpenClaw cron）
在 OpenClaw 中配置每周检查一次：
```bash
openclaw cron add --name "auth-check-weekly" \
  --expr "0 9 * * 1" \
  --task "运行 claude auth status 检查登录状态，如果 loggedIn=false，立即通知宝 Auth Key 过期需要重新生成"
```

---

## 7. 故障排除

### 问题：`claude: command not found`
```bash
# 重新安装
npm install -g @anthropic-ai/claude-code

# 如果还是找不到，检查 PATH
echo $PATH
# 确保包含 npm 全局目录，通常是：
# /usr/local/bin 或 ~/.npm-global/bin
```

### 问题：`Not logged in · Please run /login`
```bash
claude auth login
# 按步骤3操作
```

### 问题：浏览器授权后终端还是显示未登录
1. 确保 `claude auth login` 进程还在运行
2. 不要在浏览器授权前关闭终端
3. 重新运行 `claude auth login`

### 问题：OAuth 链接打不开
- 链接有效期约5分钟，过期就重新 `claude auth login`
- 确保完整复制链接（很长，不要漏）

### 问题：显示 "rate limited" 或 "quota exceeded"
- 这不是 Auth Key 问题
- 是 Claude Max/Pro 配额用完了
- 等配额重置（通常几小时后）

### 问题：换了电脑怎么办
- 在新电脑重复步骤 1-4
- 每台电脑需要单独登录
- 同一个 Claude 账号可以在多台电脑登录

---

## 8. 技术参考

### OAuth 流程图
```
用户                    Claude CLI              claude.ai            Keychain
  |                        |                       |                    |
  |-- claude auth login -->|                       |                    |
  |                        |-- 生成 PKCE code -->  |                    |
  |                        |-- 打开浏览器 -------->|                    |
  |                        |                       |-- 显示登录页 ----->|
  |-- 输入账号密码 ------->|                       |                    |
  |                        |                       |<-- 授权 ----------|
  |                        |<-- auth code ---------|                    |
  |                        |-- 交换 token -------->|                    |
  |                        |<-- access token ------|                    |
  |                        |-- 存储 token -------->|                    |
  |                        |                       |                    |-- 保存到Keychain
  |<-- Login successful ---|                       |                    |
```

### Token 存储位置
| 系统 | 位置 |
|------|------|
| macOS | macOS Keychain（系统钥匙串） |
| Linux | libsecret / gnome-keyring |
| Windows | Windows Credential Manager |

### Claude Code CLI 完整参数
```bash
claude -p "prompt"                    # 非交互模式（执行完退出）
claude                                # 交互模式
claude -c                             # 继续上次对话
claude --dangerously-skip-permissions # 跳过权限确认
claude --allowedTools "Bash Edit"     # 限制可用工具
claude --effort high                  # 高质量模式
claude auth login                     # 登录
claude auth logout                    # 登出
claude auth status                    # 查看状态
```

### 相关链接
- Claude Code: https://www.anthropic.com/claude-code
- Claude 订阅: https://claude.ai/pricing
- SpecKit: https://github.com/github/spec-kit
- OpenClaw: https://github.com/openclaw/openclaw

---

## 📅 维护记录

| 日期 | 操作 | 备注 |
|------|------|------|
| 2026-02-24 | 首次创建 | Claude Code v2.1.50, Max plan |
| | | 下次检查：每周一自动检查 |

**创建者**: Oskris AI Team
**最后更新**: 2026-02-24
