# Removes Ebook Reader from C:\Program Files and deletes its shortcuts.
# Your library (books, notes, bookmarks) is kept unless you add -RemoveLibrary.
param(
  [switch]$RemoveLibrary,
  [string]$DataDir = (Join-Path $env:LOCALAPPDATA 'Ebook Reader'),
  [string]$DesktopDir = [Environment]::GetFolderPath('Desktop')
)
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
               '-DataDir', "`"$DataDir`"", '-DesktopDir', "`"$DesktopDir`"")
  if ($RemoveLibrary) { $argList += '-RemoveLibrary' }
  $p = Start-Process (Get-Process -Id $PID).Path -Verb RunAs -Wait -PassThru -ArgumentList $argList
  exit $p.ExitCode
}

try {
  # Close the reader if it's open, so its files can be removed.
  Get-CimInstance Win32_Process -Filter "Name = 'msedge.exe'" |
    Where-Object { $_.CommandLine -like '*--app=*Ebook%20Reader*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Milliseconds 500

  Remove-Item -Force -ErrorAction SilentlyContinue `
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Ebook Reader.lnk'),
    (Join-Path $DesktopDir 'Ebook Reader.lnk')
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue 'C:\Program Files\Ebook Reader'
  if ($RemoveLibrary) { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $DataDir }

  Write-Host 'Ebook Reader was uninstalled.' -ForegroundColor Green
  if (-not $RemoveLibrary) { Write-Host "Your library is still in $DataDir (reinstalling brings it back)." }
  Start-Sleep -Seconds 3
} catch {
  Write-Host "Uninstall failed: $_" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
