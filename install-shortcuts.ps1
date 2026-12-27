param(
    [Parameter(Mandatory = $true)][ValidateSet("Start", "Stop", "Status")][string]$Action
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Desktop = [Environment]::GetFolderPath("Desktop")
$StartMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"

$shell = New-Object -ComObject WScript.Shell

function New-Shortcut {
    param($Path, $Target, $Icon, $Desc, $WorkDir)
    $sc = $shell.CreateShortcut($Path)
    $sc.TargetPath = $Target
    $sc.WorkingDirectory = $WorkDir
    $sc.Description = $Desc
    $sc.IconLocation = $Icon
    $sc.WindowStyle = 1
    $sc.Save()
    Write-Output "created: $Path"
}

$icons = @{
    Start  = "$Root\Stanzact Agent - Start.cmd,0"
    Stop   = "$Root\Stanzact Agent - Stop.cmd,0"
    Status = "$Root\Stanzact Agent - Status.cmd,0"
}

$targets = @{
    Start  = "$Root\Stanzact Agent - Start.cmd"
    Stop   = "$Root\Stanzact Agent - Stop.cmd"
    Status = "$Root\Stanzact Agent - Status.cmd"
}

$descs = @{
    Start  = "Start Claude PC Agent (MCP server + Tailscale Funnel, permanent URL). Copies the MCP URL to the clipboard."
    Stop   = "Stop Claude PC Agent (MCP server + watchdog + tunnel)."
    Status = "Check Claude PC Agent status and health."
}

New-Shortcut -Path (Join-Path $Desktop "Stanzact Agent - $Action.lnk") `
             -Target $targets[$Action] -Icon $icons[$Action] -Desc $descs[$Action] -WorkDir $Root

New-Shortcut -Path (Join-Path $StartMenu "Stanzact Agent - $Action.lnk") `
             -Target $targets[$Action] -Icon $icons[$Action] -Desc $descs[$Action] -WorkDir $Root

Write-Output "===SUMMARY==="
Write-Output "Desktop: $Desktop"
Write-Output "StartMenu: $StartMenu"
Write-Output "Created: Stanzact Agent - $Action.lnk (Desktop + Start Menu)"
Write-Output "============="
