# AI Workspace Setup Script
# Creates directory links so all AI tools share the same .ai/ source of truth.
#
# Usage:
#   Windows  : pwsh -File setup.ps1
#   macOS    : pwsh -File setup.ps1
#   Linux    : pwsh -File setup.ps1
#
# No administrator privileges required.

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

$links = @(
    @{ Path = "$root\.gemini\agents";   Target = "$root\.ai\agents"   },
    @{ Path = "$root\.gemini\commands"; Target = "$root\.ai\commands" },
    @{ Path = "$root\.gemini\hooks"; Target = "$root\.ai\hooks" },
    @{ Path = "$root\.gemini\rules"; Target = "$root\.ai\rules" },
    @{ Path = "$root\.gemini\skills"; Target = "$root\.ai\skills" },
    @{ Path = "$root\.claude\agents";   Target = "$root\.ai\agents"   },
    @{ Path = "$root\.claude\commands"; Target = "$root\.ai\commands" },
    @{ Path = "$root\.claude\hooks"; Target = "$root\.ai\hooks" },
    @{ Path = "$root\.claude\rules"; Target = "$root\.ai\rules" },
    @{ Path = "$root\.claude\skills"; Target = "$root\.ai\skills" },
    @{ Path = "$root\.cursor\rules";    Target = "$root\.ai\rules" }
)

foreach ($link in $links) {
    # Normalize path separators for current OS
    $linkPath   = $link.Path   -replace '\\', [IO.Path]::DirectorySeparatorChar
    $targetPath = $link.Target -replace '\\', [IO.Path]::DirectorySeparatorChar

    if (Test-Path $linkPath) {
        $item = Get-Item $linkPath -Force
        if ($item.LinkType -eq "Junction" -or $item.LinkType -eq "SymbolicLink") {
            Write-Host "Skipped (already linked): $linkPath" -ForegroundColor Yellow
        } else {
            Write-Host "WARNING: Real directory blocks junction creation: $linkPath" -ForegroundColor Red
            Write-Host "         Remove it manually, then re-run this script." -ForegroundColor Red
        }
        continue
    }

    if (-not (Test-Path $targetPath)) {
        Write-Host "Target not found, skipping: $targetPath" -ForegroundColor Red
        continue
    }

    try {
        if ($IsWindows) {
            # Junction: works without admin privileges on Windows
            New-Item -ItemType Junction -Path $linkPath -Target $targetPath | Out-Null
        } else {
            # Symlink: native on macOS / Linux
            New-Item -ItemType SymbolicLink -Path $linkPath -Target $targetPath | Out-Null
        }
        Write-Host "Linked: $linkPath" -ForegroundColor Green
        Write-Host "     -> $targetPath" -ForegroundColor DarkGray
    } catch {
        Write-Host "Failed: $linkPath`n  $_" -ForegroundColor Red
    }
}

Write-Host "`nSetup complete." -ForegroundColor Cyan
