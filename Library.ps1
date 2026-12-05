param([switch]$Preview)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$root=$PSScriptRoot;$file=Join-Path $root 'library.json';$prefs=Join-Path $root 'preferences.json'
$hiddenFile=Join-Path $root 'hidden-games.json'
$script:hiddenGames=@()
if(Test-Path $hiddenFile){$loadedHidden=Get-Content $hiddenFile -Raw | ConvertFrom-Json;$script:hiddenGames=@($loadedHidden | Where-Object {$_})}
$script:games=@(
 [pscustomobject]@{name='inFAMOUS 2';path=(Join-Path (Split-Path $root) 'inFAMOUS2-PC/tools/play.ps1');builtin=$true;artwork=(Join-Path (Split-Path $root) 'inFAMOUS2-PC/game/disc/PS3_GAME/PIC1.PNG');favorite=$false;lastPlayed=''},
 [pscustomobject]@{name='Festival of Blood';path=(Join-Path (Split-Path $root) 'Festival-of-Blood-PC/tools/play_festival.ps1');builtin=$true;artwork=(Join-Path (Split-Path $root) 'Festival-of-Blood-PC/game/disc/PS3_GAME/PIC1.PNG');favorite=$false;lastPlayed=''}
)
$script:games=@($script:games | Where-Object {$_.path -notin $script:hiddenGames})
$script:games=@($script:games | Where-Object {Test-Path -LiteralPath $_.path})
if(Test-Path $file){$loadedLibrary=Get-Content $file -Raw | ConvertFrom-Json;foreach($g in @($loadedLibrary)){if($g.path -and $g.name -and -not $g.builtin){$script:games+=$g}}}
foreach($g in $script:games){foreach($key in 'favorite','lastPlayed','artwork'){if(-not $g.PSObject.Properties[$key]){$g | Add-Member $key $(if($key -eq 'favorite'){$false}else{''})}}}
if(Test-Path $prefs){$loadedPreferences=Get-Content $prefs -Raw | ConvertFrom-Json;foreach($s in @($loadedPreferences)){foreach($g in $script:games){if($g.path -eq $s.path){$g.favorite=$s.favorite;$g.lastPlayed=$s.lastPlayed;if($s.artwork){$g.artwork=$s.artwork}}}}}
function Save-Library {
 $custom=@($script:games | Where-Object {-not $_.builtin});[IO.File]::WriteAllText("$file.tmp",(ConvertTo-Json -InputObject $custom -Depth 5));Move-Item "$file.tmp" $file -Force
 $data=@($script:games | Select-Object path,favorite,lastPlayed,artwork);[IO.File]::WriteAllText("$prefs.tmp",(ConvertTo-Json -InputObject $data -Depth 5));Move-Item "$prefs.tmp" $prefs -Force
}
[xml]$xaml=@'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="JEDI Launcher" Width="1280" Height="820" MinWidth="1100" MinHeight="650" WindowStartupLocation="CenterScreen" Background="#0E1017" Foreground="#F5F5FA" FontFamily="Segoe UI" UseLayoutRounding="True">
 <Window.Resources>
 <Style TargetType="Button"><Setter Property="Foreground" Value="#F5F5FA"/><Setter Property="Background" Value="Transparent"/><Setter Property="Padding" Value="16,10"/><Setter Property="FontSize" Value="14"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Face" Background="{TemplateBinding Background}" CornerRadius="10" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Face" Property="Opacity" Value="0.75"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Face" Property="BorderBrush" Value="#C6AEFF"/><Setter TargetName="Face" Property="BorderThickness" Value="2"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
 <Style TargetType="TextBlock"><Setter Property="Foreground" Value="#F5F5FA"/></Style>
 </Window.Resources>
 <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
 <Border Background="#14151F" BorderBrush="#292C39" BorderThickness="0,0,1,0"><Grid Margin="12,26,12,22"><Grid.RowDefinitions><RowDefinition Height="75"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
 <StackPanel Orientation="Horizontal" Margin="9,0,0,0"><TextBlock Text="◆" FontSize="32" Foreground="#996BFF"/><StackPanel Margin="12,4,0,0"><TextBlock Text="JEDI" FontSize="22" FontWeight="Bold"/><TextBlock Text="L A U N C H E R" FontSize="9" Foreground="#A7A6BC" Margin="1,2,0,0"/></StackPanel></StackPanel>
 <Button x:Name="LibraryNav" Grid.Row="1" Content="▦    Library" FontSize="16" Background="#39275E" Margin="0,10,0,6"/>
 <Button x:Name="FavoritesNav" Grid.Row="2" Content="♡    Favorites" FontSize="16"/>
 <StackPanel Grid.Row="4"><Button x:Name="UpdateButton" Content="↻    Check for Updates" HorizontalAlignment="Left" FontSize="13" Margin="0,0,0,8"/><Button x:Name="Settings" Content="⚙    Settings" HorizontalAlignment="Left"/></StackPanel>
 </Grid></Border>
 <Grid Grid.Column="1" Margin="30,28,30,20"><Grid.RowDefinitions><RowDefinition Height="86"/><RowDefinition Height="57"/><RowDefinition Height="*"/><RowDefinition Height="28"/></Grid.RowDefinitions>
 <Grid><StackPanel><TextBlock x:Name="Heading" Text="My Library" FontSize="32" FontWeight="Bold"/><TextBlock Text="All your games, one place." FontSize="16" Foreground="#B2B1C6" Margin="0,5,0,0"/></StackPanel><StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,5,0,0">
 <Border BorderBrush="#393B4C" BorderThickness="1" CornerRadius="10" Background="#171821" Width="215" Height="43" Margin="0,0,14,0"><Grid Margin="12,0"><TextBlock Text="⌕" FontSize="26" Foreground="#B2B1C6" VerticalAlignment="Center"/><TextBox x:Name="Search" Margin="30,10,0,7" Background="Transparent" BorderThickness="0" Foreground="White" CaretBrush="White" FontSize="14" ToolTip="Search games"/><TextBlock x:Name="SearchHint" Text="Search games" Margin="33,0,0,0" Foreground="#87869D" VerticalAlignment="Center" IsHitTestVisible="False"/></Grid></Border>
 <Button x:Name="AddGame" Content="＋  Add Game" Background="#8146F5" Height="43" FontWeight="SemiBold"/>
 </StackPanel></Grid>
 <Border Grid.Row="1" BorderBrush="#303241" BorderThickness="0,0,0,1" Margin="0,0,0,15"><StackPanel Orientation="Horizontal" VerticalAlignment="Top"><Button x:Name="AllTab" Content="All Games" Background="#613BB1" Padding="18,8"/><Button x:Name="InstalledTab" Content="Installed" Margin="8,0,0,0" Padding="18,8"/><Button x:Name="RecentTab" Content="Recently Played" Margin="8,0,0,0" Padding="18,8"/></StackPanel></Border>
 <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"><WrapPanel x:Name="Cards"/></ScrollViewer>
 <TextBlock Grid.Row="3" x:Name="Status" Text="Ready when you are." Foreground="#8D8BA3" FontSize="12" VerticalAlignment="Bottom"/>
 </Grid></Grid>
</Window>
'@
$window=[Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
foreach($n in 'LibraryNav','FavoritesNav','Settings','Heading','Search','SearchHint','AddGame','AllTab','InstalledTab','RecentTab','Cards','Status','UpdateButton'){Set-Variable $n $window.FindName($n)}
if(Test-Path (Join-Path $root 'JEDI-transparent.ico')){$window.Icon=New-Object Windows.Media.Imaging.BitmapImage([Uri](Join-Path $root 'JEDI-transparent.ico'))}
$script:section='Library';$script:filter='All'
function Text($value,$size=14,$color='#F5F5FA'){$t=New-Object Windows.Controls.TextBlock;$t.Text=$value;$t.FontSize=$size;$t.Foreground=$color;return $t}
function Start-Game($g){
 try{
 if(-not(Test-Path -LiteralPath $g.path -PathType Leaf)){throw 'Game file not found. Restore it or add the game again.'}
 if($g.builtin){$gr=Split-Path (Split-Path $g.path);$running=Get-Process Infamous2Recomp -ErrorAction SilentlyContinue | Where-Object {$_.Path -and $_.Path.StartsWith($gr,[StringComparison]::OrdinalIgnoreCase)};if($running){$Status.Text="$($g.name) is already running. Press Alt+Tab to return to it.";return}}
 if([IO.Path]::GetExtension($g.path) -eq '.ps1'){Start-Process powershell.exe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+$g.path+'"') -WorkingDirectory (Split-Path $g.path) -WindowStyle Hidden}else{Start-Process -FilePath $g.path -WorkingDirectory (Split-Path $g.path)}
 $g.lastPlayed=[DateTime]::UtcNow.ToString('o');Save-Library;Render-Library;$Status.Text="Starting $($g.name)..."
 }catch{[Windows.MessageBox]::Show($window,$_.Exception.Message,'JEDI Launcher') | Out-Null}
}
function Choose-Art($g){
 $d=New-Object Microsoft.Win32.OpenFileDialog;$d.Title='Choose game artwork';$d.Filter='Pictures|*.png;*.jpg;*.jpeg;*.bmp'
 if($d.ShowDialog($window)){$folder=Join-Path $root 'artwork';[IO.Directory]::CreateDirectory($folder) | Out-Null;$dest=Join-Path $folder (([Guid]::NewGuid().ToString())+[IO.Path]::GetExtension($d.FileName));Copy-Item -LiteralPath $d.FileName -Destination $dest;$g.artwork=$dest;Save-Library;Render-Library}
}
function Find-GameArtwork([string]$launchPath) {
 $target=$launchPath
 if([IO.Path]::GetExtension($target) -eq '.lnk'){
  try{$shell=New-Object -ComObject WScript.Shell;$shortcut=$shell.CreateShortcut($target);if($shortcut.TargetPath -and (Test-Path -LiteralPath $shortcut.TargetPath)){$target=$shortcut.TargetPath}}catch{}
 }
 $directory=Split-Path $target
 $directories=New-Object 'Collections.Generic.List[string]'
 for($depth=0;$depth -lt 5 -and $directory;$depth++){
  if($directory -eq [IO.Path]::GetPathRoot($directory)){break}
  $directories.Add($directory)
  if((Split-Path $directory -Leaf) -notmatch '^(bin|binaries|win32|win64|x64|x86|release|debug|build|port|work|runtime|baseline|optimized|tools)$'){break}
  $directory=Split-Path $directory
 }
 $candidates=New-Object 'Collections.Generic.List[string]'
 foreach($dir in $directories){
  foreach($sub in '','game/disc/PS3_GAME','PS3_GAME','assets','images','artwork','media'){
   $location=if($sub){Join-Path $dir $sub}else{$dir}
   foreach($name in 'cover','boxart','poster','header','banner','PIC1','background','folder','ICON0','icon'){
    foreach($ext in '.png','.jpg','.jpeg','.bmp'){$candidate=Join-Path $location ($name+$ext);if(Test-Path -LiteralPath $candidate -PathType Leaf){$candidates.Add($candidate)}}
   }
  }
 }
 # Only inspect loose images at the executable location and inferred game root.
 foreach($dir in @($directories | Select-Object -Unique)){
  foreach($imageFile in @(Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue | Where-Object {$_.Extension -in '.png','.jpg','.jpeg','.bmp'} | Sort-Object Length -Descending | Select-Object -First 30)){$candidates.Add($imageFile.FullName)}
 }
 $artDir=Join-Path $root 'artwork'
 foreach($candidate in $candidates){
  try{
   if((Get-Item -LiteralPath $candidate).Length -gt 25MB){continue}
   $bitmap=New-Object Windows.Media.Imaging.BitmapImage;$bitmap.BeginInit();$bitmap.CacheOption='OnLoad';$bitmap.DecodePixelWidth=960;$bitmap.UriSource=New-Object Uri($candidate);$bitmap.EndInit()
   if($bitmap.PixelWidth -lt 64 -or $bitmap.PixelHeight -lt 32){continue}
   [IO.Directory]::CreateDirectory($artDir) | Out-Null
   $dest=Join-Path $artDir ([Guid]::NewGuid().ToString('N')+'.png')
   $encoder=New-Object Windows.Media.Imaging.PngBitmapEncoder;$encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
   $stream=[IO.File]::Create($dest);try{$encoder.Save($stream)}finally{$stream.Dispose()}
   return $dest
  }catch{continue}
 }
 if([IO.Path]::GetExtension($target) -eq '.exe'){
  try{
   Add-Type -AssemblyName System.Drawing
   $icon=[Drawing.Icon]::ExtractAssociatedIcon($target)
   if($icon){
    [IO.Directory]::CreateDirectory($artDir) | Out-Null
    $dest=Join-Path $artDir ([Guid]::NewGuid().ToString('N')+'.png')
    $image=$icon.ToBitmap();try{$image.Save($dest,[Drawing.Imaging.ImageFormat]::Png)}finally{$image.Dispose();$icon.Dispose()}
    return $dest
   }
  }catch{}
 }
 return ''
}
function Auto-GameArtwork($game){
 $picture=Find-GameArtwork $game.path
 if($picture){$game.artwork=$picture;Save-Library;Render-Library;$Status.Text='Game artwork added automatically.'}
 else{$Status.Text='No game picture found. Right-click the card and choose artwork.'}
}

function Add-Game {
 $d=New-Object Microsoft.Win32.OpenFileDialog;$d.Title='Add an installed game or shortcut';$d.Filter='Games and shortcuts|*.exe;*.lnk;*.url;*.cmd;*.bat'
 if(-not $d.ShowDialog($window)){return}
 if($script:games | Where-Object {$_.path -eq $d.FileName}){$Status.Text='This game is already in your library.';return}
 $dialog=New-Object Windows.Window;$dialog.Title='Add Game';$dialog.Width=410;$dialog.Height=195;$dialog.ResizeMode='NoResize';$dialog.Owner=$window;$dialog.WindowStartupLocation='CenterOwner';$dialog.Background='#181A25';$dialog.Foreground='White'
 $p=New-Object Windows.Controls.StackPanel;$p.Margin='20';$dialog.Content=$p;$p.Children.Add((Text 'Game name')) | Out-Null
 $box=New-Object Windows.Controls.TextBox;$box.Text=[IO.Path]::GetFileNameWithoutExtension($d.FileName);$box.FontSize=16;$box.Margin='0,10,0,16';$box.Padding='5';$p.Children.Add($box) | Out-Null
 $ok=New-Object Windows.Controls.Button;$ok.Content='Add to library';$ok.IsDefault=$true;$ok.Padding='8';$ok.Add_Click({if($box.Text.Trim()){$dialog.DialogResult=$true}});$p.Children.Add($ok) | Out-Null
 if($dialog.ShowDialog()){$script:games+=[pscustomobject]@{name=$box.Text.Trim();path=$d.FileName;builtin=$false;favorite=$false;lastPlayed='';artwork=(Find-GameArtwork $d.FileName)};Save-Library;Render-Library;$Status.Text='Game added. Artwork was selected automatically when available.'}
}
function Remove-Game($game,[switch]$Confirmed) {
 if(-not $Confirmed -and [Windows.MessageBox]::Show($window,"Remove $($game.name) from your library?`n`nIts game files and saves will stay on your PC.",'Remove Game','YesNo','Question') -ne 'Yes'){return}
 if($game.builtin){
  $script:hiddenGames=@($script:hiddenGames + $game.path | Select-Object -Unique)
  [IO.File]::WriteAllText("$hiddenFile.tmp",(ConvertTo-Json -InputObject $script:hiddenGames))
  Move-Item -LiteralPath "$hiddenFile.tmp" -Destination $hiddenFile -Force
 }
 $script:games=@($script:games | Where-Object {$_.path -ne $game.path})
 Save-Library;Render-Library
 $Status.Text="$($game.name) removed from library. Game files were kept."
}
function Render-Library {
 $Cards.Children.Clear();$Heading.Text=if($script:section -eq 'Favorites'){'Favorites'}else{'My Library'}
 $LibraryNav.Background=if($script:section -eq 'Library'){'#39275E'}else{'Transparent'};$FavoritesNav.Background=if($script:section -eq 'Favorites'){'#39275E'}else{'Transparent'}
 $AllTab.Background=if($script:filter -eq 'All'){'#613BB1'}else{'Transparent'};$InstalledTab.Background=if($script:filter -eq 'Installed'){'#613BB1'}else{'Transparent'};$RecentTab.Background=if($script:filter -eq 'Recent'){'#613BB1'}else{'Transparent'}
 $visible=@($script:games | Where-Object {($_.name.IndexOf($Search.Text,[StringComparison]::OrdinalIgnoreCase) -ge 0) -and ($script:section -ne 'Favorites' -or $_.favorite) -and ($script:filter -ne 'Installed' -or (Test-Path -LiteralPath $_.path)) -and ($script:filter -ne 'Recent' -or $_.lastPlayed)})
 if($script:filter -eq 'Recent'){$visible=@($visible | Sort-Object lastPlayed -Descending)}
 foreach($g in $visible){
 $card=New-Object Windows.Controls.Border;$card.Width=300;$card.Height=298;$card.Margin='0,8,16,10';$card.Background='#1D1F2B';$card.BorderBrush='#3A3C4D';$card.BorderThickness='1';$card.CornerRadius='12'
 $grid=New-Object Windows.Controls.Grid;$card.Child=$grid;$r=New-Object Windows.Controls.RowDefinition;$r.Height='190';$grid.RowDefinitions.Add($r);$grid.RowDefinitions.Add((New-Object Windows.Controls.RowDefinition))
 $art=New-Object Windows.Controls.Grid;$art.Clip=New-Object Windows.Media.RectangleGeometry((New-Object Windows.Rect(0,0,298,190)),11,11)
 $image=New-Object Windows.Controls.Image;$image.Stretch='UniformToFill'
 try{if($g.artwork -and (Test-Path -LiteralPath $g.artwork)){$bmp=New-Object Windows.Media.Imaging.BitmapImage;$bmp.BeginInit();$bmp.CacheOption='OnLoad';$bmp.UriSource=New-Object Uri($g.artwork);$bmp.EndInit();$bmp.Freeze();$image.Source=$bmp}}catch{}
 if($image.Source){$art.Children.Add($image) | Out-Null}else{$art.Background='#302349';$symbol=Text '◆' 64 '#A787EF';$symbol.HorizontalAlignment='Center';$symbol.VerticalAlignment='Center';$art.Children.Add($symbol) | Out-Null}
 $grid.Children.Add($art) | Out-Null
 $fav=New-Object Windows.Controls.Button;$fav.Content=if($g.favorite){'♥'}else{'♡'};$fav.FontSize=20;$fav.Padding='8,0';$fav.Width=36;$fav.Height=34;$fav.HorizontalAlignment='Right';$fav.VerticalAlignment='Top';$fav.Margin='0,9,9,0';$fav.Background='#C0181824';$fav.Tag=$g;$fav.ToolTip='Toggle favorite';$fav.Add_Click({$this.Tag.favorite=-not $this.Tag.favorite;Save-Library;Render-Library});$art.Children.Add($fav) | Out-Null
 $info=New-Object Windows.Controls.Grid;$info.Margin='15,10,13,44';[Windows.Controls.Grid]::SetRow($info,1);$grid.Children.Add($info) | Out-Null
 $stack=New-Object Windows.Controls.StackPanel;$stack.Margin='0,0,44,0';$info.Children.Add($stack) | Out-Null
 $title=Text $g.name 15;$title.FontWeight='SemiBold';$title.TextTrimming='CharacterEllipsis';$title.ToolTip=$g.name;$stack.Children.Add($title) | Out-Null
 $ready=Test-Path -LiteralPath $g.path;$detail=Text $(if($ready){'●  Ready to play'}else{'●  File not found'}) 12 $(if($ready){'#76DF9B'}else{'#F3AD78'});$detail.Margin='0,5,0,0';$stack.Children.Add($detail) | Out-Null
 $play=New-Object Windows.Controls.Button;$play.Content='▶';$play.Width=36;$play.Height=36;$play.Padding='0';$play.Background='#7542D8';$play.HorizontalAlignment='Right';$play.VerticalAlignment='Center';$play.ToolTip="Play $($g.name)";$play.Tag=$g;$play.Add_Click({Start-Game $this.Tag});$info.Children.Add($play) | Out-Null
  $removeButton=New-Object Windows.Controls.Button;$removeButton.Content='Remove Game';$removeButton.FontSize=11;$removeButton.Foreground='#C7A6BB';$removeButton.Padding='10,4';$removeButton.Margin='8,0,8,7';$removeButton.HorizontalAlignment='Left';$removeButton.VerticalAlignment='Bottom';$removeButton.Tag=$g;$removeButton.ToolTip='Remove from library; keep game files';[Windows.Controls.Grid]::SetRow($removeButton,1);$removeButton.Add_Click({Remove-Game $this.Tag});$grid.Children.Add($removeButton) | Out-Null
 $menu=New-Object Windows.Controls.ContextMenu
 foreach($action in 'Choose artwork','Find artwork automatically','Open game folder','Remove from library'){
 $item=New-Object Windows.Controls.MenuItem;$item.Header=$action;$item.Tag=$g
 $item.Add_Click({$game=$this.Tag;switch($this.Header){'Choose artwork'{Choose-Art $game}'Find artwork automatically'{Auto-GameArtwork $game}'Open game folder'{Start-Process explorer.exe -ArgumentList ('"'+(Split-Path $game.path)+'"')}'Remove from library'{Remove-Game $game}}});$menu.Items.Add($item) | Out-Null
 };$card.ContextMenu=$menu;$Cards.Children.Add($card) | Out-Null
 }
 $addCard=New-Object Windows.Controls.Button;$addCard.Width=300;$addCard.Height=298;$addCard.Margin='0,8,16,10';$addCard.Background='#171923';$addCard.ToolTip='Add another installed game'
 $ap=New-Object Windows.Controls.StackPanel;$plus=Text '+' 60 '#A674FF';$plus.HorizontalAlignment='Center';$ap.Children.Add($plus) | Out-Null;$at=Text 'Add a game' 18;$at.HorizontalAlignment='Center';$ap.Children.Add($at) | Out-Null;$addCard.Content=$ap;$addCard.Add_Click({Add-Game});$Cards.Children.Add($addCard) | Out-Null
 $Status.Text="$($visible.Count) games shown  ·  Right-click a card for artwork and options."
}
$UpdateButton.Add_Click({
 Start-Process powershell.exe -ArgumentList ('-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+(Join-Path $root 'Update.ps1')+'" -LauncherPid '+$PID) -WorkingDirectory $root -WindowStyle Hidden
})
$AddGame.Add_Click({Add-Game});$LibraryNav.Add_Click({$script:section='Library';Render-Library});$FavoritesNav.Add_Click({$script:section='Favorites';Render-Library})
$AllTab.Add_Click({$script:filter='All';Render-Library});$InstalledTab.Add_Click({$script:filter='Installed';Render-Library});$RecentTab.Add_Click({$script:filter='Recent';Render-Library})
$Search.Add_TextChanged({$SearchHint.Visibility=if($Search.Text){'Collapsed'}else{'Visible'};Render-Library})
$Settings.Add_Click({
 $s=New-Object Windows.Window;$s.Title='JEDI Settings';$s.Width=420;$s.Height=230;$s.Owner=$window;$s.WindowStartupLocation='CenterOwner';$s.Background='#181A25';$s.Foreground='White';$s.ResizeMode='NoResize'
 $p=New-Object Windows.Controls.StackPanel;$p.Margin='24';$s.Content=$p;$p.Children.Add((Text 'Launcher settings' 22)) | Out-Null
 $check=New-Object Windows.Controls.CheckBox;$check.Content='Keep launcher on top for this session';$check.Foreground='White';$check.IsChecked=$window.Topmost;$check.Margin='0,22,0,20';$check.Add_Click({$window.Topmost=[bool]$this.IsChecked});$p.Children.Add($check) | Out-Null
 $b=New-Object Windows.Controls.Button;$b.Content='Open library data folder';$b.Padding='10';$b.Add_Click({Start-Process explorer.exe -ArgumentList ('"'+$root+'"')});$p.Children.Add($b) | Out-Null;[void]$s.ShowDialog()
})
Render-Library
if($Preview){
 $window.Show();$window.UpdateLayout();$window.Dispatcher.Invoke([Action]{},[Windows.Threading.DispatcherPriority]::ApplicationIdle)
 $bitmap=New-Object Windows.Media.Imaging.RenderTargetBitmap([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32);$bitmap.Render($window)
 $png=New-Object Windows.Media.Imaging.PngBitmapEncoder;$png.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap));$stream=[IO.File]::Create((Join-Path $root 'preview.png'));$png.Save($stream);$stream.Dispose();$window.Close()
}else{[void]$window.ShowDialog()}
