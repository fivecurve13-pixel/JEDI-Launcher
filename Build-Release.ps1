$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$version=[version]([IO.File]::ReadAllText((Join-Path $root 'version.txt')).Trim())
$files=@('JEDI.ps1','Library.ps1','JEDI.ico','JEDI-transparent.ico','JEDI Launcher.cmd','CreateShortcut.ps1','Create Desktop Shortcut.cmd','READ ME.txt','Update.ps1','version.txt')
$dist=Join-Path $root 'dist';[IO.Directory]::CreateDirectory($dist) | Out-Null
$name="JEDI-Launcher-$version.zip";$archive=Join-Path $dist $name
Compress-Archive -LiteralPath @($files | ForEach-Object {Join-Path $root $_}) -DestinationPath $archive -Force
$hash=(Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
@{version=$version.ToString();url="https://github.com/fivecurve13-pixel/JEDI-Launcher/releases/download/v$version/$name";sha256=$hash} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dist 'update.json')
Write-Host "Upload $archive to release v$version, then publish dist/update.json at the repository root."
