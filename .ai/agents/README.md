# Agents 目錄說明

此目錄存放 **Sub-agent 定義檔**，讓主 AI 代理可以將任務委派給專用子代理。

透過 Junction，本目錄同步至各工具設定：

- `.claude/agents/` → Claude Code 讀取
- `.gemini/agents/` → Gemini CLI 讀取

---

## 檔案格式

每個 `.md` 檔定義一個 sub-agent，需包含 YAML frontmatter：

```markdown
---
name: agent-name
description: 何時應召喚此 agent（供主代理判斷路由用）
---

此 agent 的 system prompt 內容...
```

> `description` 是關鍵：主代理靠它決定要不要將任務路由給此 sub-agent，應寫清楚觸發條件。

---

## Skills vs Agents

|          | Skills                     | Agents                        |
| -------- | -------------------------- | ----------------------------- |
| 本質     | 給主代理讀的「技巧說明書」 | 有獨立 system prompt 的子代理 |
| 執行者   | 主代理本身                 | 獨立的子代理實例              |
| 適用情境 | 擴充主代理的能力           | 需要隔離、專注的子任務        |

---

## 常見 Agent 類型

| 用途       | 建議檔名            |
| ---------- | ------------------- |
| 程式碼審查 | `code-reviewer.md`  |
| 文件撰寫   | `doc-writer.md`     |
| 測試生成   | `test-generator.md` |
| 架構分析   | `architect.md`      |
| 除錯專家   | `debugger.md`       |
