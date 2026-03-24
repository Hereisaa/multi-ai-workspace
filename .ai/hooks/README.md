# Hooks 目錄說明

此目錄存放 **Hook 腳本**，在 AI 代理生命週期的特定事件自動執行。

透過 Junction，本目錄同步至各工具設定：
- `.claude/hooks/` → Claude Code 讀取
- `.gemini/hooks/` → Gemini CLI 讀取

Hook 腳本需在各工具的 `settings.json` 中註冊才會生效。

---

## 生命週期事件

### Claude Code（4 個事件）

| 事件 | 觸發時機 |
|---|---|
| `PreToolUse` | AI 呼叫工具**之前** |
| `PostToolUse` | AI 呼叫工具**之後** |
| `Stop` | AI **完成回應、停止輸出**時 |
| `Notification` | AI 發出通知時 |

### Gemini CLI（11 個事件，v0.26.0+）

| 事件 | 觸發時機 |
|---|---|
| `SessionStart` | 工作階段初始化時 |
| `SessionEnd` | 工作階段結束時 |
| `BeforeAgent` | 使用者輸入後、規劃前 |
| `AfterAgent` | Agent loop 完成後（對應 Claude 的 `Stop`） |
| `BeforeModel` | 送給 LLM 之前 |
| `AfterModel` | LLM 回應後 |
| `BeforeToolSelection` | 選擇工具之前 |
| `BeforeTool` | 工具執行之前（對應 Claude 的 `PreToolUse`） |
| `AfterTool` | 工具執行完成後（對應 Claude 的 `PostToolUse`） |
| `Notification` | 系統通知時 |
| `PreCompress` | 歷史壓縮前 |

> ⚠️ **命名不相容**：事件名稱在兩個工具中不同，`settings.json` 無法共用，需各自設定。

---

## settings.json 設定格式

### Claude Code（`.claude/settings.json`）

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -File .claude/hooks/notify-done.ps1"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -File .claude/hooks/post-edit.ps1"
          }
        ]
      }
    ]
  }
}
```

### Gemini CLI（`.gemini/settings.json`）

```json
{
  "hooks": {
    "AfterAgent": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -File .gemini/hooks/notify-done.ps1"
          }
        ]
      }
    ],
    "BeforeTool": [
      {
        "matcher": "write_file|replace",
        "sequential": false,
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -File .gemini/hooks/pre-tool.ps1",
            "timeout": 60000
          }
        ]
      }
    ]
  }
}
```

**Gemini CLI 獨有欄位：**
- **`sequential`**：是否依序執行（`false` 表示並行）
- **`timeout`**：腳本執行逾時限制（毫秒）

---

## Hook 腳本接收的資訊（stdin JSON）

### Claude Code

```json
{
  "tool_name": "Edit",
  "tool_input": { "file_path": "/path/to/file.ts" },
  "tool_response": { ... }
}
```

### Gemini CLI

```json
{
  "session_id": "abc123",
  "transcript_path": "/path/to/transcript",
  "cwd": "/workspace",
  "hook_event_name": "BeforeTool",
  "timestamp": "2026-01-01T00:00:00Z",
  "tool_name": "write_file",
  "tool_input": { ... }
}
```

腳本可用 `$input | ConvertFrom-Json`（PowerShell）讀取。

---

## Exit Code 規則

### Claude Code

| Exit Code | 意義 |
|---|---|
| `0` | 成功，AI 繼續正常執行 |
| 非 `0` | 失敗，錯誤訊息顯示給使用者（`PreToolUse` 可阻擋工具執行） |

### Gemini CLI

| Exit Code | 意義 |
|---|---|
| `0` | 成功，解析 stdout 為 JSON |
| `2` | 緊急封鎖，以 stderr 內容作為原因 |
| 其他 | 警告，繼續執行但標記異常 |

Gemini CLI 的腳本可透過 stdout 輸出 JSON 控制後續行為：

```json
{
  "decision": "allow | deny | block",
  "reason": "說明文字",
  "systemMessage": "顯示給使用者的訊息"
}
```

---

## 現有腳本

| 腳本 | Claude Code 事件 | Gemini CLI 事件 | 說明 |
|---|---|---|---|
| `notify-done.ps1` | `Stop` | `AfterAgent` | AI 完成時跳出 Windows 桌面通知 |
