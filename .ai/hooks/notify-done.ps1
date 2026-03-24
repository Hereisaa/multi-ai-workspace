# notify-done.ps1
# Claude Code Stop Hook — AI 完成回應時，顯示 Windows 桌面通知並播放提示音

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$icon = New-Object System.Windows.Forms.NotifyIcon
$icon.Icon    = [System.Drawing.SystemIcons]::Information
$icon.Visible = $true

$icon.BalloonTipIcon  = [System.Windows.Forms.ToolTipIcon]::Info
$icon.BalloonTipTitle = "Claude Code"
$icon.BalloonTipText  = "任務已完成，請查看結果。"

$icon.ShowBalloonTip(6000)

[System.Media.SystemSounds]::Asterisk.Play()

Start-Sleep -Seconds 7
$icon.Dispose()
