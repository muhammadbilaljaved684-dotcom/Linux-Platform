# lab-view.ps1 - open all 5 lab servers at the same time in one Windows Terminal window
# Project 2 - Acme Analytics Linux platform
#
#   powershell -ExecutionPolicy Bypass -File $HOME\lab-view.ps1          # 5 tabs, one per server
#   powershell -ExecutionPolicy Bypass -File $HOME\lab-view.ps1 grid     # 4 servers side by side + gw01 tab
#
# Needs: Windows Terminal (wt) and "Host gw01" in $HOME\.ssh\config (ThinkPad -> Acer -> gw01).
# Every pane goes ThinkPad -> gw01, then gw01 -> the server with gw01's own keys (ssh -t gw01 ssh app01),
# so no new keys or user names are needed on app01, stor01, db01, svc01.

param([string]$Layout = "tabs")

if (-not (Get-Command wt -ErrorAction SilentlyContinue)) {
  Write-Host "Windows Terminal is missing - install it:  winget install Microsoft.WindowsTerminal"; exit 1
}

if ($Layout -eq "grid") {
  # 2 x 2 grid: app01 | db01 / stor01 | svc01, plus gw01 in a second tab
  wt --title app01 ssh -t gw01 ssh app01 `; `
     split-pane -V --title db01 ssh -t gw01 ssh db01 `; `
     move-focus left `; split-pane -H --title stor01 ssh -t gw01 ssh stor01 `; `
     move-focus right `; split-pane -H --title svc01 ssh -t gw01 ssh svc01 `; `
     new-tab --title gw01 ssh gw01
} else {
  # one tab per server - click a tab (or Ctrl+Tab) to switch
  wt --title gw01 ssh gw01 `; `
     new-tab --title app01  ssh -t gw01 ssh app01 `; `
     new-tab --title stor01 ssh -t gw01 ssh stor01 `; `
     new-tab --title db01   ssh -t gw01 ssh db01 `; `
     new-tab --title svc01  ssh -t gw01 ssh svc01
}
