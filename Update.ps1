param([int]$LauncherPid=0,[switch]$ValidateOnly,[string]$Package,[string]$ExpectedHash,[string]$InstallRoot=$PSScriptRoot)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,System.IO.Compression.FileSystem
$allowed=@('JEDI.ps1','Library.ps1','JEDI.ico','JEDI-transparent.ico','JEDI Launcher.cmd','CreateShortcut.ps1','Create Desktop Shortcut.cmd','READ ME.txt','Update.ps1','version.txt')
function Test-Package([string]$Path,[string]$Hash){
 if($Hash -notmatch '^[a-fA-F0-9]{64}$' -or (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Hash){throw 'The update checksum does not match. No files were changed.'}
 $zip=[IO.Compression.ZipFile]::OpenRead($Path)
 try{
  $names=@();$total=0L
  foreach($entry in $zip.Entries){
   if($entry.FullName -notin $allowed -or $entry.FullName -in $names){throw 'The update contains unexpected files. No files were changed.'}
   $names+=$entry.FullName;$total+=$entry.Length
  }
  if($total -gt 20MB){throw 'Update package is too large.'}
  foreach($required in 'JEDI.ps1','Library.ps1','Update.ps1','version.txt'){if($required -notin $names){throw "Update is missing $required"}}
 }finally{$zip.Dispose()}
 return $names
}
if($ValidateOnly){Test-Package $Package $ExpectedHash;exit}
$staging=$null
try{
 [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
 $current=[version]([IO.File]::ReadAllText((Join-Path $InstallRoot 'version.txt')).Trim())
 $manifest=Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/fivecurve13-pixel/JEDI-Launcher/main/update.json' -TimeoutSec 20 -Headers @{'User-Agent'='JEDI-Launcher';'Cache-Control'='no-cache'}
 $latest=[version]$manifest.version
 if($latest -le $current){[Windows.MessageBox]::Show("You have the latest JEDI Launcher ($current).",'JEDI Launcher updates') | Out-Null;exit}
 $url=[Uri]$manifest.url
 if($url.Scheme -ne 'https' -or $url.Host -ne 'github.com' -or -not $url.AbsolutePath.StartsWith('/fivecurve13-pixel/JEDI-Launcher/releases/download/',[StringComparison]::Ordinal)){throw 'The update download address is not trusted.'}
 if([Windows.MessageBox]::Show("JEDI Launcher $latest is available. Install it now?`n`nThe launcher will close and reopen. Your games, library, favorites, and artwork will be kept.",'JEDI Launcher updates','YesNo','Information') -ne 'Yes'){exit}
 $staging=Join-Path $env:TEMP ('JEDI-Update-'+[Guid]::NewGuid().ToString('N'));[IO.Directory]::CreateDirectory($staging) | Out-Null
 $archive=Join-Path $staging 'update.zip'
 Invoke-WebRequest -UseBasicParsing -Uri $url.AbsoluteUri -OutFile $archive -TimeoutSec 60
 $names=@(Test-Package $archive $manifest.sha256)
 $unpacked=Join-Path $staging 'files';[IO.Compression.ZipFile]::ExtractToDirectory($archive,$unpacked)
 $packageVersion=[version]([IO.File]::ReadAllText((Join-Path $unpacked 'version.txt')).Trim())
 if($packageVersion -ne $latest){throw 'The package version does not match the update listing.'}
 foreach($name in $names | Where-Object {$_ -like '*.ps1'}){
  $tokens=$null;$errors=$null;[void][Management.Automation.Language.Parser]::ParseFile((Join-Path $unpacked $name),[ref]$tokens,[ref]$errors)
  if($errors.Count){throw "Update script failed validation: $name"}
 }
 if($LauncherPid){$launcher=Get-Process -Id $LauncherPid -ErrorAction SilentlyContinue;if($launcher){if(-not $launcher.CloseMainWindow()){throw 'Close JEDI Launcher and try again.'};if(-not $launcher.WaitForExit(15000)){throw 'The launcher is still open. Close it and try again.'}}}
 $backup=Join-Path $InstallRoot ('update-backups/'+[DateTime]::Now.ToString('yyyyMMdd-HHmmss'));[IO.Directory]::CreateDirectory($backup) | Out-Null
 $changed=New-Object 'Collections.Generic.List[string]'
 try{
  foreach($name in $names | Sort-Object {$_ -eq 'version.txt'}){
   $target=Join-Path $InstallRoot $name
   if(Test-Path -LiteralPath $target){Copy-Item -LiteralPath $target -Destination (Join-Path $backup $name)}
   $changed.Add($name);Copy-Item -LiteralPath (Join-Path $unpacked $name) -Destination $target -Force
  }
 }catch{
  foreach($name in $changed){$old=Join-Path $backup $name;$target=Join-Path $InstallRoot $name;if(Test-Path -LiteralPath $old){Copy-Item -LiteralPath $old -Destination $target -Force}else{Remove-Item -LiteralPath $target -ErrorAction SilentlyContinue}}
  throw
 }
 Start-Process powershell.exe -ArgumentList ('-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+(Join-Path $InstallRoot 'JEDI.ps1')+'"') -WorkingDirectory $InstallRoot -WindowStyle Hidden
 [Windows.MessageBox]::Show("Updated to JEDI Launcher $latest.",'JEDI Launcher updates') | Out-Null
}catch{[Windows.MessageBox]::Show("Could not finish the update.`n`n"+$_.Exception.Message,'JEDI Launcher updates') | Out-Null;exit 1}
