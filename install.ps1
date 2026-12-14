# Installs Ebook Reader into C:\Program Files\Ebook Reader and adds a Start Menu shortcut
# (and, with -Desktop, a desktop shortcut). Asks for admin rights by itself if needed.
#
# -DataDir: where the reader keeps your library. It is a dedicated Microsoft Edge profile,
#           so clearing browsing data in your normal Edge never touches your books.
param(
  [string]$DataDir = (Join-Path $env:LOCALAPPDATA 'Ebook Reader'),
  [switch]$Desktop,
  [string]$DesktopDir    # used internally when re-launching as administrator
)
$ErrorActionPreference = 'Stop'

# Re-launch as administrator, passing along this user's data folder and desktop
# (so they don't end up in the administrator account's profile).
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-DataDir', "`"$DataDir`"")
  if ($Desktop) { $argList += @('-DesktopDir', "`"$([Environment]::GetFolderPath('Desktop'))`"") }
  $p = Start-Process (Get-Process -Id $PID).Path -Verb RunAs -Wait -PassThru -ArgumentList $argList
  exit $p.ExitCode
}

$src = $PSScriptRoot
$dest = 'C:\Program Files\Ebook Reader'
$icon = Join-Path $dest 'Ebook Reader.ico'
try {
  New-Item -ItemType Directory -Force $dest | Out-Null
  foreach ($f in 'index.html', 'icon.png') { Copy-Item -Force (Join-Path $src $f) (Join-Path $dest $f) }
  Copy-Item -Force (Join-Path $src 'icon.ico') $icon

  $edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $edge) { throw 'Microsoft Edge was not found.' }
  $url = 'file:///' + (($dest -replace '\\', '/') -replace ' ', '%20') + '/index.html'

  $links = @((Join-Path $dest 'Ebook Reader.lnk'),
             (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Ebook Reader.lnk'))
  if (-not $DesktopDir -and $Desktop) { $DesktopDir = [Environment]::GetFolderPath('Desktop') }
  if ($DesktopDir) { $links += Join-Path $DesktopDir 'Ebook Reader.lnk' }

  $shell = New-Object -ComObject WScript.Shell
  foreach ($lnkPath in $links) {
    $lnk = $shell.CreateShortcut($lnkPath)
    $lnk.TargetPath = $edge
    $lnk.Arguments = "--user-data-dir=`"$DataDir`" --no-first-run --no-default-browser-check --app=`"$url`""
    $lnk.IconLocation = "$icon,0"
    $lnk.WorkingDirectory = $dest
    $lnk.Description = 'Ebook Reader'
    $lnk.Save()
  }
  Write-Host "Installed to $dest" -ForegroundColor Green
  Write-Host 'Open "Ebook Reader" from the Start Menu.'
  Start-Sleep -Seconds 3
} catch {
  Write-Host "Install failed: $_" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
