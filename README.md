---
name: claude-auth-key
description: "Generate and manage Claude OAuth auth keys via Claude Code CLI. Use when user says 'auth key', 'OAuth', 'Claude登录', 'Claude Code login', 'generate key', '拿key', or needs to authenticate Claude Code CLI or refresh expired auth tokens."
---

# Claude Auth Key — OAuth授权管理

## 概述
通过 Claude Code CLI 生成 OAuth 授权，获取 Claude API 访问权限。适用于 Claude Max/Pro 订阅用户。

## 前提条件
- Claude Code CLI 已安装（`npm install -g @anthropic-ai/claude-code`）
- Claude Max 或 Pro 订阅
- 浏览器可访问 claude.ai

## 核心命令

### 检查登录状态
```bash
claude auth status
```

输出示例：
```json
{
  "loggedIn": true,
  "authMethod": "claude.ai",
  "apiProvider": "firstParty",
  "email": "user@example.com",
  "orgId": "xxx",
  "subscriptionType": "max"
}
```

### 生成新的Auth Key（OAuth授权）
```bash
claude auth login
```

流程：
1. CLI生成OAuth授权链接（含 code_challenge + state）
2. 浏览器自动打开（或手动复制链接打开）
3. 在 claude.ai 页面授权
4. 回调完成，CLI获得token
5. Token存入 macOS Keychain

### 指定邮箱登录
```bash
claude auth login --email user@example.com
```

### SSO登录
```bash
claude auth login --sso
```

### 登出
```bash
claude auth logout
```

## OAuth链接结构

```
https://claude.ai/oauth/authorize?
  code=true
  &client_id=9d1c250a-e61b-44d9-88ed-5944d1962f5e    # Claude Code固定client_id
  &response_type=code
  &redirect_uri=https://platform.claude.com/oauth/code/callback
  &scope=org:create_api_key+user:profile+user:inference+user:sessions:claude_code+user:mcp_servers
  &code_challenge=<PKCE_CHALLENGE>                       # 每次不同
  &code_challenge_method=S256
  &state=<RANDOM_STATE>                                  # 每次不同
```

### 授权范围（Scopes）
| Scope | 说明 |
|-------|------|
| `org:create_api_key` | 创建组织API Key |
| `user:profile` | 读取用户资料 |
| `user:inference` | 调用AI推理 |
| `user:sessions:claude_code` | Claude Code会话 |
| `user:mcp_servers` | MCP服务器访问 |

## 重要注意事项

### OAuth链接是一次性的
- 每次 `claude auth login` 生成新的 code_challenge 和 state
- 链接绑定生成它的CLI进程
- **进程结束 = 链接失效**
- 有效期约5分钟

### Token存储
- macOS: 存在 Keychain 中
- Linux: 存在系统密钥环
- 同一台电脑所有终端共享登录状态

### 不能做的事
- ❌ OAuth token不能用于claude.ai网页登录（CLI和Web是分开的session）
- ❌ 不能保存OAuth链接以后用（一次性+绑定进程）
- ❌ 不能从CLI token导出API Key（需要在console.anthropic.com操作）

## OpenClaw集成

### OpenClaw操控Claude Code
登录后，OpenClaw可以通过exec工具调用Claude Code：

```bash
# 一次性任务
exec pty:true workdir:~/project command:"claude -p '你的任务描述'"

# 全自动模式（跳过权限确认）
exec pty:true workdir:~/project command:"claude -p '任务' --dangerously-skip-permissions"

# 后台长任务
exec pty:true background:true workdir:~/project command:"claude '开发一个完整APP'"
```

### 配合SpecKit规格驱动开发
```bash
# 初始化项目
specify init my-project --ai claude

# 然后在Claude Code中使用
/speckit.specify    # 定义需求
/speckit.plan       # 技术规划
/speckit.tasks      # 生成任务
/speckit.implement  # 执行开发
```

## 故障排除

### "Not logged in"
```bash
claude auth logout  # 先登出
claude auth login   # 重新登录
```

### 授权后CLI没反应
- 确保 `claude auth login` 进程还在运行
- 不要在授权前kill进程
- 如果默认浏览器没打开，手动复制链接到任何浏览器

### 多次授权失败
- 清除浏览器cookie后重试
- 或换一个浏览器打开链接
- 确保claude.ai账号有有效订阅

## 实测记录
- **日期**: 2026-02-24
- **环境**: macOS, Claude Code v2.1.50
- **账号**: oskrismy@gmail.com (Max plan)
- **结果**: 登录成功，token存入Keychain，所有终端共享
