$ErrorActionPreference='Stop'
$shellObject=New-Object -ComObject WScript.Shell
$link=$shellObject.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'JEDI Launcher.lnk'))
$link.TargetPath="$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$link.Arguments='-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+(Join-Path $PSScriptRoot 'JEDI.ps1')+'"'
$link.WorkingDirectory=$PSScriptRoot
$link.IconLocation=(Join-Path $PSScriptRoot 'JEDI.ico')+',0'
$link.Description='JEDI Launcher - Your game library'
$link.WindowStyle=7
$link.Save()
Write-Host 'JEDI Launcher shortcut created on your desktop.'
