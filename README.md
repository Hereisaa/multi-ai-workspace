# AI 多工具協作工作區 — 架構說明與搬遷指南

本文件說明此工作區的設計邏輯、目錄結構，以及如何在新裝置上完整重建環境。

---

## 設計核心概念

### 單一事實來源（Single Source of Truth）

所有 AI 工具共用的資源（Skills、Commands、Agents、Hooks、Rules）**只存放一份**，位於 `.ai/`。
各工具的專屬目錄（`.gemini/`、`.claude/`、`.cursor/`）透過 **Junction（Windows）或 Symlink（macOS/Linux）** 指向 `.ai/`，確保：

- 修改一次，所有工具同步生效
- 新增 AI 工具只需新增一條連結，不需複製資料
- 搬遷裝置時只需複製一份檔案，執行一次 setup 腳本

### 入口設定檔（Thin Entry Points）

根目錄的 `CLAUDE.md` 與 `GEMINI.md` 為**薄入口**，僅告知各工具去哪裡找規範。
實際的工作區規範統一維護於 **`.ai/rules/guidance.md`**，CLI 行為規範位於 **`.ai/rules/system-prompt-tw.md`**（繁中）及 **`.ai/rules/system-prompt-en.md`**（英文）。

---

## 完整目錄結構

```
ai-workspace/
│
├── .ai/                            # [核心] 共用知識庫 (SSoT)
│   ├── agents/                     # 共用 Sub-agent 定義
│   │   └── <agent-name>.md
│   ├── commands/                   # 共用自訂指令（.md = Claude, .toml = Gemini）
│   │   └── <command-name>.md / .toml
│   ├── hooks/                      # 共用 Hook 腳本
│   │   └── <hook-name>.ps1
│   ├── rules/                      # 工作區規範與 CLI 代理行為規範
│   │   ├── guidance.md             # 工作區主規範（所有 AI 工具入口）
│   │   ├── system-prompt-tw.md     # CLI 代理行為規範（繁體中文）
│   │   └── system-prompt-en.md     # CLI 代理行為規範（英文）
│   └── skills/                     # 共用 Skill 技能庫
│       └── <skill-name>/
│           └── SKILL.md
│
├── .gemini/                        # Gemini CLI 專屬設定
│   ├── agents/      ─────────────→ Junction → .ai/agents/
│   ├── commands/    ─────────────→ Junction → .ai/commands/
│   ├── hooks/       ─────────────→ Junction → .ai/hooks/
│   ├── rules/       ─────────────→ Junction → .ai/rules/
│   ├── skills/      ─────────────→ Junction → .ai/skills/
│   └── settings.json
│
├── .claude/                        # Claude Code 專屬設定
│   ├── agents/      ─────────────→ Junction → .ai/agents/
│   ├── commands/    ─────────────→ Junction → .ai/commands/
│   ├── hooks/       ─────────────→ Junction → .ai/hooks/
│   ├── rules/       ─────────────→ Junction → .ai/rules/
│   ├── skills/      ─────────────→ Junction → .ai/skills/
│   ├── settings.json
│   └── settings.local.json         # 本機設定（不進版本控制）
│
├── .cursor/                        # Cursor IDE 專屬設定
│   └── rules/       ─────────────→ Junction → .ai/rules/
│
├── .ai-selector/                   # AI Workspace Selector 工具
│   ├── ai-workspace-selector.psm1
│   ├── ai-workspace-selector.psd1
│   ├── tools.json                  # 已註冊的 AI 工具清單
│   └── workspaces.json             # 個人工作區路徑（不進版本控制）
│
├── GEMINI.md                       # Gemini CLI 薄入口（指向 .ai/rules/guidance.md）
├── CLAUDE.md                       # Claude Code 薄入口（指向 .ai/rules/guidance.md）
│
├── projects/                       # 實際開發專案
│   └── <project-name>/
│
├── docs/                           # 技術文件
│   ├── guidelines/
│   │   └── WORKSPACE_GUIDELINES.md # 本文件
│   └── projects/
│       └── <project-name>/
│           └── SUMMARY.md          # 專案總結紀錄
│
└── scripts/
    └── setup/
        └── setup.ps1               # 跨平台環境初始化腳本（建立 Junction/Symlink）
```

---

## 新裝置搬遷 SOP

### 前置需求

| 工具         | 安裝方式                                   |
| ------------ | ------------------------------------------ |
| PowerShell 7 | https://aka.ms/powershell                  |
| Git          | https://git-scm.com                        |
| Gemini CLI   | `npm install -g @google/gemini-cli`        |
| Claude Code  | `npm install -g @anthropic-ai/claude-code` |

### 步驟一：複製工作區

```bash
git clone <your-repo-url> D:\Path\To\ai-workspace
# 或直接複製整個資料夾到新裝置
```

### 步驟二：執行環境初始化腳本

```powershell
pwsh -File D:\Path\To\ai-workspace\scripts\setup\setup.ps1
```

腳本會自動偵測作業系統：

- **Windows**：建立 Junction（免管理員權限）
- **macOS / Linux**：建立 Symlink

執行完畢後，所有 AI 工具即可讀取 `.ai/` 的共用資源。

### 步驟三：載入 AI Workspace Selector（選用）

在 PowerShell Profile（`$PROFILE`）加入：

```powershell
$AiSelectorRoot = "D:\Path\To\ai-workspace\.ai-selector"
Import-Module (Join-Path $AiSelectorRoot "ai-workspace-selector.psm1") -Force
```

重新開啟終端後，使用 `ai` 指令啟動工具選擇器。

### 步驟四：設定工作區路徑

```powershell
ws add D:\Path\To\ai-workspace    # 新增主工作區
ws add .                         # 或新增當前目錄
```

---

## 新增 AI 工具 SOP

新工具加入協作時，只需三步驟：

### 1. 在 `.ai-selector/tools.json` 登記

```powershell
ws tool add "新工具名稱"
# 提示輸入啟動指令後完成
```

### 2. 在 `scripts/setup/setup.ps1` 新增連結項目

開啟 `setup.ps1`，在 `$links` 陣列加入：

```powershell
@{ Path = "$root\.<tool-folder>\agents";   Target = "$root\.ai\agents"   },
@{ Path = "$root\.<tool-folder>\commands"; Target = "$root\.ai\commands" },
@{ Path = "$root\.<tool-folder>\hooks";    Target = "$root\.ai\hooks"    },
@{ Path = "$root\.<tool-folder>\rules";    Target = "$root\.ai\rules"    },
@{ Path = "$root\.<tool-folder>\skills";   Target = "$root\.ai\skills"   },
```

### 3. 在工作區根目錄新增薄入口設定檔

參考 `GEMINI.md` 或 `CLAUDE.md` 的格式，建立 `<TOOLNAME>.md`，內容只需一行指向 `.ai/rules/guidance.md` 即可。

---

## 新增 Skill SOP

1. 在 `.ai/skills/` 下建立新資料夾，加入 `SKILL.md`
2. 所有已連結的工具（Gemini、Claude、Cursor）自動可讀取，無需任何額外操作

---

## 檔案版本控制建議

| 路徑                           | 是否納入版控        |
| ------------------------------ | ------------------- |
| `.ai/`                         | ✅ 是               |
| `GEMINI.md` / `CLAUDE.md`      | ✅ 是               |
| `scripts/`                     | ✅ 是               |
| `docs/`                        | ✅ 是               |
| `projects/`                    | 視專案而定          |
| `.ai-selector/workspaces.json` | ❌ 否（含個人路徑） |
| `.ai-selector/tools.json`      | ✅ 是               |
| `.claude/settings.local.json`  | ❌ 否（本機設定）   |
