# AzuraCast "Now Playing" desktop widget for Windows (themeable, defaults to Swarm Radio)
# Server and station are chosen with right-click > Change stream (saved in settings.json)
$RefreshSecs = 15

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ShowInTaskbar="False" ResizeMode="NoResize" SizeToContent="WidthAndHeight"
        Left="40" Top="40" FontFamily="Montserrat">
  <StackPanel>
  <Grid x:Name="Ropes" Height="0" Visibility="Collapsed">
    <Grid.Resources>
      <LinearGradientBrush x:Key="RopeBrush" StartPoint="0,0" EndPoint="0,1">
        <GradientStop Color="#FFB98CFF" Offset="0"/>
        <GradientStop Color="#FFFF9EC7" Offset="1"/>
      </LinearGradientBrush>
    </Grid.Resources>
    <Rectangle Width="3" HorizontalAlignment="Left" Margin="56,0,0,0" Fill="{StaticResource RopeBrush}" RadiusX="1.5" RadiusY="1.5"/>
    <Rectangle Width="3" HorizontalAlignment="Right" Margin="0,0,56,0" Fill="{StaticResource RopeBrush}" RadiusX="1.5" RadiusY="1.5"/>
    <Ellipse Width="9" Height="9" HorizontalAlignment="Left" VerticalAlignment="Bottom" Margin="53,0,0,-4" Fill="#FFFF9EC7"/>
    <Ellipse Width="9" Height="9" HorizontalAlignment="Right" VerticalAlignment="Bottom" Margin="0,0,53,-4" Fill="#FFFF9EC7"/>
  </Grid>
  <Border x:Name="Card" CornerRadius="18" Padding="16" Width="360" BorderThickness="2">
    <Border.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
        <GradientStop Color="#A62B1A2F" Offset="0"/>
        <GradientStop Color="#A63D1F3A" Offset="1"/>
      </LinearGradientBrush>
    </Border.Background>
    <Border.BorderBrush>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
        <GradientStop Color="#FFFF9EC7" Offset="0"/>
        <GradientStop Color="#FFB98CFF" Offset="1"/>
      </LinearGradientBrush>
    </Border.BorderBrush>
    <StackPanel>
      <DockPanel Margin="0,0,0,12">
        <TextBlock x:Name="Station" Text="SWARM RADIO" Foreground="#FFFF9EC7" FontSize="12" FontWeight="ExtraBold"/>
        <TextBlock x:Name="Status" HorizontalAlignment="Right" Foreground="#FFB98CFF" FontSize="10" FontWeight="SemiBold"/>
      </DockPanel>
      <DockPanel>
        <Border x:Name="Art" Width="76" Height="76" CornerRadius="12" Margin="0,0,14,0"
                Background="#FF4A2C48" BorderBrush="#88FF9EC7" BorderThickness="1" DockPanel.Dock="Left"/>
        <StackPanel VerticalAlignment="Center">
          <TextBlock x:Name="Title" Foreground="#FFFFF0F6" FontSize="16" FontWeight="Bold" TextTrimming="CharacterEllipsis"/>
          <TextBlock x:Name="Artist" Foreground="#FFE8C3D8" FontSize="13" FontWeight="Medium" TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
          <TextBlock x:Name="Info" Foreground="#FFB98CFF" FontSize="10" FontWeight="SemiBold" Margin="0,6,0,0"/>
        </StackPanel>
      </DockPanel>
      <Grid Margin="0,14,0,0" Height="5">
        <Border CornerRadius="3" Background="#33FF9EC7"/>
        <Border x:Name="Bar" CornerRadius="3" RenderTransformOrigin="0,0.5"><Border.RenderTransform><ScaleTransform x:Name="BarScale" ScaleX="0"/></Border.RenderTransform>
          <Border.Background>
            <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
              <GradientStop Color="#FFFF9EC7" Offset="0"/>
              <GradientStop Color="#FFB98CFF" Offset="1"/>
            </LinearGradientBrush>
          </Border.Background>
        </Border>
      </Grid>
      <DockPanel Margin="0,4,0,0">
        <TextBlock x:Name="Elapsed" Foreground="#FFE8C3D8" FontSize="10"/>
        <TextBlock x:Name="Duration" HorizontalAlignment="Right" Foreground="#FFE8C3D8" FontSize="10"/>
      </DockPanel>
      <DockPanel Margin="0,10,0,0">
        <Button x:Name="PlayBtn" DockPanel.Dock="Left" Width="34" Height="34" Cursor="Hand" Foreground="#FF2B1A2F" FontSize="14" FontWeight="Bold" BorderThickness="0">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border CornerRadius="17" Background="#FFFF9EC7"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
            </ControlTemplate>
          </Button.Template>
        </Button>
        <Button x:Name="ReqBtn" DockPanel.Dock="Right" Content="REQUEST" Height="26" Cursor="Hand" Foreground="#FFFF9EC7" FontSize="10" FontWeight="ExtraBold">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border CornerRadius="13" BorderBrush="#FFB98CFF" BorderThickness="1.5" Padding="12,0" Background="#22B98CFF"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
            </ControlTemplate>
          </Button.Template>
        </Button>
        <Button x:Name="FavBtn" DockPanel.Dock="Right" Width="26" Height="26" Margin="0,0,8,0" Cursor="Hand" Foreground="#FFFF9EC7" FontSize="13" ToolTip="Add to favorites">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border CornerRadius="13" BorderBrush="#FFB98CFF" BorderThickness="1.5" Background="#22B98CFF"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
            </ControlTemplate>
          </Button.Template>
        </Button>
        <TextBlock Text="VOL" DockPanel.Dock="Left" Foreground="#FFB98CFF" FontSize="9" FontWeight="Bold" VerticalAlignment="Center" Margin="12,0,6,0"/>
        <Slider x:Name="Vol" Minimum="0" Maximum="1" VerticalAlignment="Center" Margin="0,0,12,0" Foreground="#FFFF9EC7"/>
      </DockPanel>
      <StackPanel x:Name="Hist" Visibility="Collapsed" Margin="0,12,0,0">
        <Border Height="1" Background="#44FF9EC7" Margin="0,0,0,10"/>
        <TextBlock x:Name="NextHdr" Text="UP NEXT" Foreground="#FFFF9EC7" FontSize="11" FontWeight="ExtraBold" Margin="0,0,0,4"/>
        <TextBlock x:Name="NextSong" Foreground="#FFFFF0F6" FontSize="11" FontWeight="SemiBold" TextTrimming="CharacterEllipsis" Margin="0,0,0,10"/>
        <TextBlock x:Name="HistHdr" Text="RECENTLY PLAYED" Foreground="#FFFF9EC7" FontSize="11" FontWeight="ExtraBold" Margin="0,0,0,4"/>
        <StackPanel x:Name="HistList"/>
      </StackPanel>
      <StackPanel x:Name="Sched" Visibility="Collapsed" Margin="0,12,0,0">
        <Border Height="1" Background="#44FF9EC7" Margin="0,0,0,10"/>
        <TextBlock Text="SCHEDULE" Foreground="#FFFF9EC7" FontSize="11" FontWeight="ExtraBold" Margin="0,0,0,6"/>
        <StackPanel x:Name="SchedList"/>
      </StackPanel>
    </StackPanel>
  </Border>
  </StackPanel>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}; foreach ($n in "Station","Status","Art","Title","Artist","Info","Bar","Elapsed","Duration") { $ui[$n] = $win.FindName($n) }; $ui.BarScale = $ui.Bar.RenderTransform

$ropes = $win.FindName("Ropes")
$script:sign = $false
function Set-Sign($on) {
    $topEdge = [Windows.SystemParameters]::WorkArea.Top
    if ($on) {
        $cardY = $win.Top + $ropes.Height
        $ropes.Height = [math]::Max(0, $cardY - $topEdge); $ropes.Visibility = "Visible"; $win.Top = $topEdge
    } else {
        $win.Top = $win.Top + $ropes.Height; $ropes.Height = 0; $ropes.Visibility = "Collapsed"
    }
    $script:sign = $on
}
$win.Add_MouseLeftButtonDown({
    $win.DragMove()
    if ($script:sign) { $script:sign = $false; $ropes.Height = 0; Set-Sign $true }  # re-hang from the top after a move
    $cfg.left = [math]::Round($win.Left); $cfg.top = [math]::Round($win.Top + $ropes.Height)   # top of the card, not the ropes
    $cfg | ConvertTo-Json | Set-Content $cfgPath
})
$menu = New-Object Windows.Controls.ContextMenu
foreach ($pair in @(@("Refresh", { Update-Widget }), @("Close", { $win.Close() }))) {
    $mi = New-Object Windows.Controls.MenuItem; $mi.Header = $pair[0]; $mi.Add_Click($pair[1]); [void]$menu.Items.Add($mi)
}
# Whole-widget opacity, remembered in settings.json next to this script
$cfgPath = Join-Path $PSScriptRoot "settings.json"
$cfg = if (Test-Path $cfgPath) { Get-Content $cfgPath -Raw | ConvertFrom-Json } else { [pscustomobject]@{ opacity = 1.0 } }
if (-not $cfg.PSObject.Properties["server"])  { $cfg | Add-Member server "https://stream.zyphonic.co.uk" }
if (-not $cfg.PSObject.Properties["station"]) { $cfg | Add-Member station "swarm" }
function Set-StationUrls {
    $script:Base      = $cfg.server.TrimEnd("/")
    $script:Api       = "$script:Base/api/station/$($cfg.station)/nowplaying"
    $script:SchedApi  = "$script:Base/api/station/$($cfg.station)/schedule"
    $script:ReqApi    = "$script:Base/api/station/$($cfg.station)/requests"
    $script:StreamUrl = "$script:Base/listen/$($cfg.station)/stream"   # replaced by the station's real URLs on first refresh
    $script:HlsUrl    = $null
}
Set-StationUrls
$win.Opacity = [double]$cfg.opacity
$opMenu = New-Object Windows.Controls.MenuItem; $opMenu.Header = "Opacity"
foreach ($pct in 100, 90, 80, 70, 60, 50, 40, 30) {
    $mi = New-Object Windows.Controls.MenuItem; $mi.Header = "$pct%"; $mi.Tag = $pct / 100
    $mi.IsChecked = [math]::Abs($win.Opacity - $mi.Tag) -lt 0.01
    $mi.Add_Click({
        param($s)
        $win.Opacity = $s.Tag
        foreach ($o in $opMenu.Items) { $o.IsChecked = ($o -eq $s) }
        $cfg.opacity = $s.Tag; $cfg | ConvertTo-Json | Set-Content $cfgPath
    })
    [void]$opMenu.Items.Add($mi)
}
$menu.Items.Insert(1, $opMenu)

# Whole-widget size, also saved
if (-not $cfg.PSObject.Properties["size"]) { $cfg | Add-Member size 1.0 }
$root = $win.FindName("Card")
$root.LayoutTransform = New-Object Windows.Media.ScaleTransform ([double]$cfg.size), ([double]$cfg.size)
$szMenu = New-Object Windows.Controls.MenuItem; $szMenu.Header = "Size"
foreach ($pct in 60, 75, 90, 100, 115, 130, 150, 175, 200) {
    $mi = New-Object Windows.Controls.MenuItem; $mi.Header = "$pct%"; $mi.Tag = $pct / 100
    $mi.IsChecked = [math]::Abs([double]$cfg.size - $mi.Tag) -lt 0.01
    $mi.Add_Click({
        param($s)
        $root.LayoutTransform = New-Object Windows.Media.ScaleTransform $s.Tag, $s.Tag
        foreach ($o in $szMenu.Items) { $o.IsChecked = ($o -eq $s) }
        $cfg.size = $s.Tag; $cfg | ConvertTo-Json | Set-Content $cfgPath
    })
    [void]$szMenu.Items.Add($mi)
}
$menu.Items.Insert(2, $szMenu)

# Hanging-sign mode: ropes from the top of the desktop down to the card, also saved
if (-not $cfg.PSObject.Properties["sign"]) { $cfg | Add-Member sign $false }
$signItem = New-Object Windows.Controls.MenuItem; $signItem.Header = "Hanging sign"; $signItem.IsCheckable = $true
$signItem.IsChecked = [bool]$cfg.sign
$signItem.Add_Click({ Set-Sign $signItem.IsChecked; $cfg.sign = $signItem.IsChecked; $cfg | ConvertTo-Json | Set-Content $cfgPath })
$menu.Items.Insert(3, $signItem)

# Schedule panel, also saved

$sched = $win.FindName("Sched"); $schedList = $win.FindName("SchedList")
function Update-Schedule {
    if ($sched.Visibility -ne "Visible") { return }
    try {
        $items = @(Get-Json $SchedApi) | Where-Object { $_.end_timestamp -gt [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() } | Select-Object -First 5
        $schedList.Children.Clear()
        if (-not $items) { [void]$schedList.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = "Nothing scheduled"; FontSize = 11; Foreground = [Windows.Media.Brushes]::Plum })) }
        foreach ($it in $items) {
            $st = [DateTimeOffset]::FromUnixTimeSeconds($it.start_timestamp).LocalDateTime
            $en = [DateTimeOffset]::FromUnixTimeSeconds($it.end_timestamp).LocalDateTime
            $day = if ($st.Date -eq (Get-Date).Date) { "" } else { $st.ToString("ddd ") }
            $row = New-Object Windows.Controls.DockPanel; $row.Margin = "0,2,0,2"
            $time = New-Object Windows.Controls.TextBlock
            $time.Text = "$day$($st.ToString('HH:mm'))–$($en.ToString('HH:mm'))"; $time.Width = 118; $time.FontSize = 11; $time.FontWeight = "SemiBold"
            $name = New-Object Windows.Controls.TextBlock
            $name.Text = $it.title; $name.FontSize = 11; $name.TextTrimming = "CharacterEllipsis"
            $bc = [Windows.Media.BrushConverter]::new()
            if ($it.is_now) {
                $time.Foreground = $bc.ConvertFrom("#FFFF9EC7"); $name.Foreground = $bc.ConvertFrom("#FFFFF0F6"); $name.FontWeight = "Bold"; $name.Text = "♥ " + $name.Text
            } else {
                $time.Foreground = $bc.ConvertFrom("#FFB98CFF"); $name.Foreground = $bc.ConvertFrom("#FFE8C3D8")
            }
            [void]$row.Children.Add($time); [void]$row.Children.Add($name); [void]$schedList.Children.Add($row)
        }
    } catch {}
}
if (-not $cfg.PSObject.Properties["schedule"]) { $cfg | Add-Member schedule $false }
$schedItem = New-Object Windows.Controls.MenuItem; $schedItem.Header = "Show schedule"; $schedItem.IsCheckable = $true
$schedItem.IsChecked = [bool]$cfg.schedule
$sched.Visibility = if ($cfg.schedule) { "Visible" } else { "Collapsed" }
$schedItem.Add_Click({
    $sched.Visibility = if ($schedItem.IsChecked) { "Visible" } else { "Collapsed" }
    Update-Schedule
    $cfg.schedule = $schedItem.IsChecked; $cfg | ConvertTo-Json | Set-Content $cfgPath
})
$menu.Items.Insert(4, $schedItem)
$schedTimer = New-Object Windows.Threading.DispatcherTimer
$schedTimer.Interval = [TimeSpan]::FromMinutes(1)
$schedTimer.Add_Tick({ Update-Schedule })
$win.Add_Loaded({ Update-Schedule; $schedTimer.Start() })
$win.Add_ContentRendered({ if ($cfg.sign) { Set-Sign $true } })
$win.ContextMenu = $menu

$script:start = 0; $script:duration = 0; $script:lastArt = $null
function Format-Time($s) { "{0}:{1:00}" -f [math]::Floor($s / 60), [math]::Floor($s % 60) }
function Show-Progress {
    if ($script:duration -le 0) { $ui.BarScale.ScaleX = 0; $ui.Elapsed.Text = ""; $ui.Duration.Text = ""; return }
    $el = [math]::Max(0, [math]::Min($script:duration, [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - $script:start))
    $ui.BarScale.ScaleX = $el / $script:duration
    $ui.Elapsed.Text  = Format-Time $el
    $ui.Duration.Text = Format-Time $script:duration
}

# Windows PowerShell 5.1 decodes JSON without a charset header as Latin-1 ("BublÃ©"), so force UTF-8
function Get-Json($url, $timeout = 10) {
    $r = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec $timeout
    $o = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) | ConvertFrom-Json
    $o   # returning the variable unrolls JSON arrays (PS 5.1 ConvertFrom-Json emits them as one object)
}
function Update-Widget {
    try {
        $d  = Get-Json $Api
        $np = $d.now_playing
        if ($d.station.listen_url) { $script:StreamUrl = $d.station.listen_url }
        $script:HlsUrl = if ($d.station.hls_enabled -and $d.station.hls_url) { $d.station.hls_url } else { $null }
        $reqBtn = $win.FindName("ReqBtn"); $reqBtn.Visibility = if ($d.station.requests_enabled) { "Visible" } else { "Collapsed" }
        $ui.Station.Text = $d.station.name.ToUpper()
        $songChanged = ($script:lastSongId -ne $np.song.id); $script:lastSongId = $np.song.id
        $ui.Title.Text   = $np.song.title
        $ui.Artist.Text  = $np.song.artist
        $live = if ($d.live.is_live) { "LIVE: $($d.live.streamer_name)  ·  " } else { "" }
        $ui.Info.Text    = "$live$($d.listeners.current) listening"
        if ($np.song.art -and $np.song.art -ne $script:lastArt) {
            try {
                $brush = New-Object Windows.Media.ImageBrush ([Windows.Media.Imaging.BitmapImage]::new([Uri]$np.song.art))
                $brush.Stretch = "UniformToFill"; $ui.Art.Background = $brush; $script:lastArt = $np.song.art
            } catch {}
        }
        $script:duration = [double]$np.duration; $script:start = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - [double]$np.elapsed
        Show-Progress; $script:lastData = $d; if (Get-Command Update-Extras -EA 0) { Update-Extras $d }
        if ($songChanged -and (Get-Command Update-MediaInfo -EA 0)) { Update-MediaInfo }
        if (Get-Command Update-FavButton -EA 0) { Update-FavButton }
        $ui.Status.Text = "♥ ON AIR"
    } catch {
        $ui.Status.Text = "OFFLINE"
    }
}

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds($RefreshSecs)
$timer.Add_Tick({ Update-Widget })
$tick = New-Object Windows.Threading.DispatcherTimer
$tick.Interval = [TimeSpan]::FromSeconds(1)
$tick.Add_Tick({ Show-Progress; if ($script:duration -gt 0 -and $ui.BarScale.ScaleX -ge 1) { $script:duration = 0; Update-Widget } })

# Pin to the desktop: owned by the desktop window (survives Win+D), bottom of z-order, no taskbar button
Add-Type -Namespace W -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern IntPtr FindWindow(string c, string n);
[DllImport("user32.dll")] public static extern IntPtr SetWindowLongPtr(IntPtr h, int i, IntPtr v);
[DllImport("user32.dll")] public static extern IntPtr GetWindowLongPtr(IntPtr h, int i);
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
'@
function Send-ToBottom { [void][W.U]::SetWindowPos($script:hwnd, [IntPtr]1, 0, 0, 0, 0, 0x0013) }
$win.Add_SourceInitialized({
    $script:hwnd = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
    [void][W.U]::SetWindowLongPtr($script:hwnd, -8, [W.U]::FindWindow("Progman", $null))
    $ex = [W.U]::GetWindowLongPtr($script:hwnd, -20).ToInt64()
    [void][W.U]::SetWindowLongPtr($script:hwnd, -20, [IntPtr](($ex -bor 0x80) -band -bnot 0x40000))
    Send-ToBottom
})
$win.Add_Activated({ Send-ToBottom })
$win.Add_Deactivated({ Send-ToBottom })
$win.Add_Loaded({ Update-Widget; $timer.Start(); $tick.Start() })
# ---------- Listening: play/pause + volume ----------


# Windows' own (WinRT) media player: works without the optional Windows Media Player feature
$null = [Windows.Media.Playback.MediaPlayer, Windows.Media.Playback, ContentType = WindowsRuntime]
$null = [Windows.Media.Core.MediaSource, Windows.Media.Core, ContentType = WindowsRuntime]
$player = New-Object Windows.Media.Playback.MediaPlayer
$player.CommandManager.IsEnabled = $true    # media keys + the Windows volume/media overlay control the player
$null = [Windows.Media.Playback.MediaPlaybackItem, Windows.Media.Playback, ContentType = WindowsRuntime]
$null = [Windows.Storage.Streams.RandomAccessStreamReference, Windows.Storage.Streams, ContentType = WindowsRuntime]
$script:mpItem = $null
function Update-MediaInfo {
    if (-not $script:mpItem -or -not $script:lastData) { return }
    try {
        $song = $script:lastData.now_playing.song
        $props = $script:mpItem.GetDisplayProperties()
        $props.Type = [Windows.Media.MediaPlaybackType]::Music
        $props.MusicProperties.Title = "$($song.title)"
        $props.MusicProperties.Artist = "$($song.artist)"
        $props.MusicProperties.AlbumTitle = "$($script:lastData.station.name)"
        if ($song.art) { $props.Thumbnail = [Windows.Storage.Streams.RandomAccessStreamReference]::CreateFromUri([Uri]$song.art) }
        $script:mpItem.ApplyDisplayProperties($props)
    } catch {}
}
# HLS (segmented) plays smoothly from the start; the plain Icecast streams stutter for ~30s while the buffer fills

$null = [Windows.Media.Streaming.Adaptive.AdaptiveMediaSource, Windows.Media.Streaming.Adaptive, ContentType = WindowsRuntime]
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0].MakeGenericMethod([Windows.Media.Streaming.Adaptive.AdaptiveMediaSourceCreationResult])
function New-StreamSource {
    try {
        if (-not $script:HlsUrl) { throw "no hls" }
        $t = $asTask.Invoke($null, @([Windows.Media.Streaming.Adaptive.AdaptiveMediaSource]::CreateFromUriAsync([Uri]$HlsUrl)))
        if ($t.Wait(8000) -and "$($t.Result.Status)" -eq "Success") { return [Windows.Media.Core.MediaSource]::CreateFromAdaptiveMediaSource($t.Result.MediaSource) }
    } catch {}
    [Windows.Media.Core.MediaSource]::CreateFromUri([Uri]"$StreamUrl`?t=$([DateTime]::Now.Ticks)")   # fallback
}
$playBtn = $win.FindName("PlayBtn"); $vol = $win.FindName("Vol")
$script:playing = $false
$playBtn.Content = [string][char]0x25B6
if (-not $cfg.PSObject.Properties["volume"]) { $cfg | Add-Member volume 0.6 }
$vol.Value = [double]$cfg.volume; $player.Volume = $vol.Value
$vol.Add_ValueChanged({ $player.Volume = $vol.Value; $cfg.volume = [math]::Round($vol.Value, 2) })
$vol.Add_PreviewMouseLeftButtonUp({ $cfg | ConvertTo-Json | Set-Content $cfgPath })
function Start-Playback {
    # open a fresh source each time so you hear the live point, not a stale buffer
    $script:mpItem = New-Object Windows.Media.Playback.MediaPlaybackItem (New-StreamSource)
    Update-MediaInfo
    $player.Source = $script:mpItem; $player.Volume = $vol.Value; $player.Play()
    $playBtn.Content = [string][char]0x275A + [char]0x275A; $script:playing = $true
}
function Stop-Playback {
    $player.Pause(); $playBtn.Content = [string][char]0x25B6; $script:playing = $false
}
$playBtn.Add_Click({ if ($script:playing) { Stop-Playback } else { Start-Playback } })
# follow media keys / the Windows overlay: a paused-by-key stream is resumed at the live point
$mediaSync = New-Object Windows.Threading.DispatcherTimer; $mediaSync.Interval = [TimeSpan]::FromMilliseconds(500)
$mediaSync.Add_Tick({
    if (-not $player.Source) { return }
    $st = "$($player.PlaybackSession.PlaybackState)"
    if ($script:playing -and $st -eq "Paused") { $playBtn.Content = [string][char]0x25B6; $script:playing = $false }
    elseif (-not $script:playing -and $st -eq "Playing") { Start-Playback }
})
$mediaSync.Start()
$win.Add_Closed({ $player.Dispose() })

# ---------- Up next + recently played ----------
$hist = $win.FindName("Hist"); $histList = $win.FindName("HistList"); $nextSong = $win.FindName("NextSong")
function Update-Extras($d) {
    if ($hist.Visibility -ne "Visible" -or -not $d) { return }
    $nx = $d.playing_next.song
    $nextSong.Text = if ($nx) { "$($nx.artist) – $($nx.title)" } else { "—" }
    $histList.Children.Clear()
    $bc = [Windows.Media.BrushConverter]::new()
    foreach ($h in @($d.song_history) | Select-Object -First 5) {
        $row = New-Object Windows.Controls.DockPanel; $row.Margin = "0,1,0,1"
        $t = New-Object Windows.Controls.TextBlock; $t.Width = 44; $t.FontSize = 11; $t.FontWeight = "SemiBold"; $t.Foreground = $bc.ConvertFrom("#FFB98CFF")
        $t.Text = [DateTimeOffset]::FromUnixTimeSeconds($h.played_at).LocalDateTime.ToString("HH:mm")
        $n = New-Object Windows.Controls.TextBlock; $n.FontSize = 11; $n.TextTrimming = "CharacterEllipsis"; $n.Foreground = $bc.ConvertFrom("#FFE8C3D8")
        $n.Text = "$($h.song.artist) – $($h.song.title)"
        [void]$row.Children.Add($t); [void]$row.Children.Add($n); [void]$histList.Children.Add($row)
    }
}
# Which extras to show: off / next / history / both (saved)
$nextHdr = $win.FindName("NextHdr"); $histHdr = $win.FindName("HistHdr")
if (-not $cfg.PSObject.Properties["extras"]) { $cfg | Add-Member extras $(if ($cfg.PSObject.Properties["history"] -and $cfg.history) { "both" } else { "off" }) }
function Set-Extras($mode) {
    $showNext = $mode -in "next", "both"; $showHist = $mode -in "history", "both"
    $hist.Visibility = if ($mode -eq "off") { "Collapsed" } else { "Visible" }
    $nextHdr.Visibility = $nextSong.Visibility = $(if ($showNext) { "Visible" } else { "Collapsed" })
    $histHdr.Visibility = $histList.Visibility = $(if ($showHist) { "Visible" } else { "Collapsed" })
    $nextSong.Margin = if ($showHist) { "0,0,0,10" } else { "0" }
    Update-Extras $script:lastData
}
$exMenu = New-Object Windows.Controls.MenuItem; $exMenu.Header = "Up next & history"
foreach ($opt in @(@("Off","off"), @("Up next only","next"), @("Recently played only","history"), @("Both","both"))) {
    $mi = New-Object Windows.Controls.MenuItem; $mi.Header = $opt[0]; $mi.Tag = $opt[1]; $mi.IsChecked = ($cfg.extras -eq $opt[1])
    $mi.Add_Click({
        param($s)
        foreach ($o in $exMenu.Items) { $o.IsChecked = ($o -eq $s) }
        Set-Extras $s.Tag
        $cfg.extras = $s.Tag; $cfg | ConvertTo-Json | Set-Content $cfgPath
    })
    [void]$exMenu.Items.Add($mi)
}
$menu.Items.Insert(4, $exMenu)
Set-Extras $cfg.extras

# ---------- Song requests window ----------
$script:reqSongs = $null; $script:reqWin = $null
function Show-Requests {
    if ($script:reqWin) { $script:reqWin.Activate(); return }
    [xml]$rx = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Request a song" Width="460" Height="560" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Topmost="True" WindowStartupLocation="CenterScreen" FontFamily="Montserrat">
  <Border CornerRadius="18" Padding="16" BorderThickness="2" Background="#F22B1A2F">
    <Border.BorderBrush>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFFF9EC7" Offset="0"/><GradientStop Color="#FFB98CFF" Offset="1"/></LinearGradientBrush>
    </Border.BorderBrush>
    <DockPanel>
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
        <Button x:Name="CloseBtn" DockPanel.Dock="Right" Content="✕" Cursor="Hand" Foreground="#FFFF9EC7" FontSize="14" Background="Transparent" BorderThickness="0"/>
        <TextBlock Text="REQUEST A SONG" Foreground="#FFFF9EC7" FontSize="14" FontWeight="ExtraBold"/>
      </DockPanel>
      <Border DockPanel.Dock="Top" CornerRadius="10" Background="#33FF9EC7" Padding="10,6" Margin="0,0,0,8">
        <TextBox x:Name="Search" Background="Transparent" BorderThickness="0" Foreground="#FFFFF0F6" CaretBrush="#FFFF9EC7" FontSize="13"/>
      </Border>
      <TextBlock x:Name="Msg" DockPanel.Dock="Bottom" Foreground="#FFB98CFF" FontSize="11" FontWeight="SemiBold" Margin="0,8,0,0" TextWrapping="Wrap"/>
      <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="Results"/></ScrollViewer>
    </DockPanel>
  </Border>
</Window>
"@
    $w = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $rx))
    $script:reqWin = $w
    $script:rq = @{ search = $w.FindName("Search"); results = $w.FindName("Results"); msg = $w.FindName("Msg") }
    $w.FindName("CloseBtn").Add_Click({ $script:reqWin.Close() })
    $w.Add_Closed({ $script:reqWin = $null })
    $w.Add_MouseLeftButtonDown({ $script:reqWin.DragMove() })
    $script:render = {
        $results = $script:rq.results; $search = $script:rq.search; $msg = $script:rq.msg; $bc = [Windows.Media.BrushConverter]::new()
        $results.Children.Clear()
        $q = $search.Text.Trim()
        $list = if ($q) { $script:reqSongs | Where-Object { $_.song.text -like "*$q*" } } else { $script:reqSongs }
        $list = @($list) | Select-Object -First 60
        if (-not $list) { $msg.Text = "No songs found."; return }
        $msg.Text = if ($q) { "$(@($list).Count) shown — type to narrow it down" } else { "$($script:reqSongs.Count) songs — type to search" }
        foreach ($s in $list) {
            $row = New-Object Windows.Controls.DockPanel; $row.Margin = "0,3,0,3"
            $btn = New-Object Windows.Controls.Button
            $btn.Content = "REQUEST"; $btn.FontSize = 10; $btn.FontWeight = "ExtraBold"; $btn.Padding = "10,4"; $btn.Cursor = "Hand"
            $btn.Background = $bc.ConvertFrom("#FFFF9EC7"); $btn.Foreground = $bc.ConvertFrom("#FF2B1A2F"); $btn.BorderThickness = 0
            $btn.Tag = $s.request_url; $btn.VerticalAlignment = "Center"
            $btn.Add_Click({
                param($b)
                try {
                    $r = Invoke-RestMethod -Method Post -Uri "$Base$($b.Tag)" -TimeoutSec 15
                    $msg = $script:rq.msg; $msg.Text = if ($r.message) { $r.message } else { "Requested!" }
                    $b.Content = "✓"; $b.IsEnabled = $false
                } catch {
                    $msg = $script:rq.msg
                    $m = try { ($_.ErrorDetails.Message | ConvertFrom-Json).message } catch { $null }
                    $msg.Text = if ($m) { $m } else { "Request failed: $($_.Exception.Message)" }
                }
            })
            [Windows.Controls.DockPanel]::SetDock($btn, "Right"); [void]$row.Children.Add($btn)
            $txt = New-Object Windows.Controls.StackPanel
            $a = New-Object Windows.Controls.TextBlock; $a.Text = $s.song.title; $a.FontSize = 12; $a.FontWeight = "Bold"; $a.Foreground = $bc.ConvertFrom("#FFFFF0F6"); $a.TextTrimming = "CharacterEllipsis"
            $b2 = New-Object Windows.Controls.TextBlock; $b2.Text = $s.song.artist; $b2.FontSize = 11; $b2.Foreground = $bc.ConvertFrom("#FFE8C3D8"); $b2.TextTrimming = "CharacterEllipsis"
            [void]$txt.Children.Add($a); [void]$txt.Children.Add($b2); [void]$row.Children.Add($txt)
            [void]$results.Children.Add($row)
        }
    }

    $script:rq.search.Add_TextChanged({ & $script:render; Update-Theme })
    $w.Show(); [void]$script:rq.search.Focus()
    if (-not $script:reqSongs) {
        $script:rq.msg.Text = "Loading songs…"; $w.Dispatcher.Invoke([action]{}, "Background")
        try { $script:reqSongs = @(Get-Json $script:ReqApi 20) | Sort-Object { $_.song.artist }, { $_.song.title } }
        catch { $script:rq.msg.Text = "Couldn't load the request list."; return }
    }
    & $script:render; Update-Theme
}
$win.FindName("ReqBtn").Add_Click({ Show-Requests })

# ---------- Change stream: pick a server, then a station ----------
function Switch-Station($server, $shortcode) {
    if ($script:playing) { Stop-Playback }; $player.Source = $null; $script:mpItem = $null
    if ($script:reqWin) { $script:reqWin.Close() }
    $cfg.server = $server; $cfg.station = $shortcode; $cfg | ConvertTo-Json | Set-Content $cfgPath
    Set-StationUrls
    $script:reqSongs = $null; $script:lastArt = $null; $script:lastData = $null; $ui.Art.Background = [Windows.Media.Brushes]::Transparent
    Update-Widget; Update-Schedule
}
$script:pickWin = $null
function Show-StationPicker {
    if ($script:pickWin) { $script:pickWin.Activate(); return }
    [xml]$px = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Change stream" Width="480" Height="580" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Topmost="True" WindowStartupLocation="CenterScreen" FontFamily="Montserrat">
  <Border CornerRadius="18" Padding="16" BorderThickness="2" Background="#F22B1A2F">
    <Border.BorderBrush>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFFF9EC7" Offset="0"/><GradientStop Color="#FFB98CFF" Offset="1"/></LinearGradientBrush>
    </Border.BorderBrush>
    <DockPanel>
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
        <Button x:Name="CloseBtn" DockPanel.Dock="Right" Content="&#x2715;" Cursor="Hand" Foreground="#FFFF9EC7" FontSize="14" Background="Transparent" BorderThickness="0"/>
        <TextBlock Text="CHANGE STREAM" Foreground="#FFFF9EC7" FontSize="14" FontWeight="ExtraBold"/>
      </DockPanel>
      <TextBlock DockPanel.Dock="Top" Text="AZURACAST SERVER" Foreground="#FFB98CFF" FontSize="10" FontWeight="Bold" Margin="0,0,0,4"/>
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
        <Button x:Name="LoadBtn" DockPanel.Dock="Right" Content="LOAD" Margin="8,0,0,0" Padding="14,0" Cursor="Hand" FontSize="10" FontWeight="ExtraBold" Foreground="#FF2B1A2F" Background="#FFFF9EC7" BorderThickness="0"/>
        <Border CornerRadius="10" Background="#33FF9EC7" Padding="10,6">
          <TextBox x:Name="Server" Background="Transparent" BorderThickness="0" Foreground="#FFFFF0F6" CaretBrush="#FFFF9EC7" FontSize="13"/>
        </Border>
      </DockPanel>
      <TextBlock x:Name="Msg" DockPanel.Dock="Bottom" Foreground="#FFB98CFF" FontSize="11" FontWeight="SemiBold" Margin="0,8,0,0" TextWrapping="Wrap"/>
      <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="Stations"/></ScrollViewer>
    </DockPanel>
  </Border>
</Window>
"@
    $w = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $px))
    $script:pickWin = $w
    $script:pk = @{ server = $w.FindName("Server"); list = $w.FindName("Stations"); msg = $w.FindName("Msg") }
    $script:pk.server.Text = $cfg.server
    $w.FindName("CloseBtn").Add_Click({ $script:pickWin.Close() })
    $w.Add_Closed({ $script:pickWin = $null })
    $w.Add_MouseLeftButtonDown({ $script:pickWin.DragMove() })

    $script:loadStations = {
        $list = $script:pk.list; $msg = $script:pk.msg; $bc = [Windows.Media.BrushConverter]::new()
        $srv = $script:pk.server.Text.Trim().TrimEnd("/")
        if ($srv -and $srv -notmatch '^https?://') { $srv = "https://$srv"; $script:pk.server.Text = $srv }
        $list.Children.Clear(); $msg.Text = "Loading stations…"
        $script:pickWin.Dispatcher.Invoke([action]{}, "Background")
        try { $all = @(Get-Json "$srv/api/nowplaying" 15) }
        catch { $msg.Text = "Couldn't reach an AzuraCast server at $srv"; return }
        $all = @($all | Where-Object { $_.station })
        if (-not $all) { $msg.Text = "No public stations found on this server."; return }
        $msg.Text = "$($all.Count) stations — click one to show it on the widget"
        foreach ($s in $all) {
            $card = New-Object Windows.Controls.Border
            $card.CornerRadius = 12; $card.Padding = "10"; $card.Margin = "0,0,0,6"; $card.Cursor = "Hand"; $card.BorderThickness = 1.5
            $isCur = ($srv -eq $cfg.server.TrimEnd("/") -and $s.station.shortcode -eq $cfg.station)
            $card.Background = $bc.ConvertFrom($(if ($isCur) { "#44FF9EC7" } else { "#22B98CFF" }))
            $card.BorderBrush = $bc.ConvertFrom($(if ($isCur) { "#FFFF9EC7" } else { "#00000000" }))
            $card.Tag = @{ server = $srv; code = $s.station.shortcode }
            $row = New-Object Windows.Controls.DockPanel
            $img = New-Object Windows.Controls.Border; $img.Width = 46; $img.Height = 46; $img.CornerRadius = 8; $img.Margin = "0,0,10,0"; $img.Background = $bc.ConvertFrom("#FF4A2C48")
            if ($s.now_playing.song.art) { try { $ib = New-Object Windows.Media.ImageBrush ([Windows.Media.Imaging.BitmapImage]::new([Uri]$s.now_playing.song.art)); $ib.Stretch = "UniformToFill"; $img.Background = $ib } catch {} }
            [Windows.Controls.DockPanel]::SetDock($img, "Left"); [void]$row.Children.Add($img)
            $txt = New-Object Windows.Controls.StackPanel; $txt.VerticalAlignment = "Center"
            $n = New-Object Windows.Controls.TextBlock; $n.Text = $s.station.name + $(if ($isCur) { "  ♥ current" } else { "" }); $n.FontSize = 13; $n.FontWeight = "Bold"; $n.Foreground = $bc.ConvertFrom("#FFFFF0F6"); $n.TextTrimming = "CharacterEllipsis"
            $np = New-Object Windows.Controls.TextBlock; $np.Text = "$($s.now_playing.song.artist) – $($s.now_playing.song.title)"; $np.FontSize = 11; $np.Foreground = $bc.ConvertFrom("#FFE8C3D8"); $np.TextTrimming = "CharacterEllipsis"
            $li = New-Object Windows.Controls.TextBlock; $li.Text = "$($s.listeners.current) listening" + $(if ($s.live.is_live) { "  ·  LIVE" } else { "" }); $li.FontSize = 10; $li.FontWeight = "SemiBold"; $li.Foreground = $bc.ConvertFrom("#FFB98CFF")
            [void]$txt.Children.Add($n); [void]$txt.Children.Add($np); [void]$txt.Children.Add($li); [void]$row.Children.Add($txt)
            $card.Child = $row
            $card.Add_MouseLeftButtonUp({ param($sender) Switch-Station $sender.Tag.server $sender.Tag.code; $script:pickWin.Close() })
            $card.Add_MouseLeftButtonDown({ param($sender, $e) $e.Handled = $true })   # don't start a window drag
            [void]$list.Children.Add($card)
        }
    }
    $w.FindName("LoadBtn").Add_Click({ & $script:loadStations; Update-Theme })
    $script:pk.server.Add_KeyDown({ param($sender, $e) if ($e.Key -eq "Return") { & $script:loadStations; Update-Theme } })
    $w.Show()
    & $script:loadStations; Update-Theme
}
$chItem = New-Object Windows.Controls.MenuItem; $chItem.Header = "Change stream…"
$chItem.Add_Click({ Show-StationPicker })
$menu.Items.Insert(1, $chItem)

# ---------- Favorites ----------
$favPath = Join-Path $PSScriptRoot "favorites.json"
$script:favs = New-Object System.Collections.ArrayList
if (Test-Path $favPath) { try { $fj = [IO.File]::ReadAllText($favPath, [Text.Encoding]::UTF8) | ConvertFrom-Json; foreach ($x in @($fj)) { foreach ($y in @($x)) { [void]$script:favs.Add($y) } } } catch {} }
function Save-Favs { [IO.File]::WriteAllText($favPath, (ConvertTo-Json @($script:favs) -Depth 3), [Text.Encoding]::UTF8) }
function Get-FavKey($artist, $title) { "$artist`n$title".ToLowerInvariant() }
$favBtn = $win.FindName("FavBtn")
function Update-FavButton {
    $s = $script:lastData.now_playing.song
    $on = $s -and ($script:favs | Where-Object { (Get-FavKey $_.artist $_.title) -eq (Get-FavKey $s.artist $s.title) })
    $favBtn.Content = if ($on) { [string][char]0x2665 } else { [string][char]0x2661 }
    $favBtn.ToolTip = if ($on) { "Remove from favorites" } else { "Add to favorites" }
}
$favBtn.Add_Click({
    $s = $script:lastData.now_playing.song; if (-not $s) { return }
    $k = Get-FavKey $s.artist $s.title
    $hit = @($script:favs | Where-Object { (Get-FavKey $_.artist $_.title) -eq $k })
    if ($hit) { foreach ($h in $hit) { $script:favs.Remove($h) } }
    else { [void]$script:favs.Insert(0, [pscustomobject]@{ artist = "$($s.artist)"; title = "$($s.title)"; art = "$($s.art)"; station = "$($script:lastData.station.name)"; added = (Get-Date).ToString("yyyy-MM-dd HH:mm") }) }
    Save-Favs; Update-FavButton; if ($script:favWin) { & $script:renderFavs; Update-Theme }
})
Update-FavButton

$script:favWin = $null
function Show-Favorites {
    if ($script:favWin) { $script:favWin.Activate(); return }
    [xml]$fx = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Favorites" Width="460" Height="560" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Topmost="True" WindowStartupLocation="CenterScreen" FontFamily="Montserrat">
  <Border CornerRadius="18" Padding="16" BorderThickness="2" Background="#F22B1A2F">
    <Border.BorderBrush>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFFF9EC7" Offset="0"/><GradientStop Color="#FFB98CFF" Offset="1"/></LinearGradientBrush>
    </Border.BorderBrush>
    <DockPanel>
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
        <Button x:Name="CloseBtn" DockPanel.Dock="Right" Content="&#x2715;" Cursor="Hand" Foreground="#FFFF9EC7" FontSize="14" Background="Transparent" BorderThickness="0"/>
        <TextBlock Text="&#x2665; FAVORITES" Foreground="#FFFF9EC7" FontSize="14" FontWeight="ExtraBold"/>
      </DockPanel>
      <TextBlock x:Name="Msg" DockPanel.Dock="Bottom" Foreground="#FFB98CFF" FontSize="11" FontWeight="SemiBold" Margin="0,8,0,0" TextWrapping="Wrap"/>
      <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="List"/></ScrollViewer>
    </DockPanel>
  </Border>
</Window>
"@
    $w = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $fx))
    $script:favWin = $w
    $script:fv = @{ list = $w.FindName("List"); msg = $w.FindName("Msg") }
    $w.FindName("CloseBtn").Add_Click({ $script:favWin.Close() })
    $w.Add_Closed({ $script:favWin = $null })
    $w.Add_MouseLeftButtonDown({ $script:favWin.DragMove() })
    $script:renderFavs = {
        $list = $script:fv.list; $bc = [Windows.Media.BrushConverter]::new(); $list.Children.Clear()
        $script:fv.msg.Text = if ($script:favs.Count) { "$($script:favs.Count) songs  ·  click a song to search it on YouTube" } else { "No favorites yet. Press the heart on the widget while a song you like is playing." }
        foreach ($f in @($script:favs)) {
            $row = New-Object Windows.Controls.DockPanel; $row.Margin = "0,0,0,8"
            $del = New-Object Windows.Controls.Button; $del.Content = [string][char]0x2715; $del.Tag = $f; $del.Cursor = "Hand"; $del.FontSize = 12; $del.Width = 26
            $del.Background = [Windows.Media.Brushes]::Transparent; $del.BorderThickness = 0; $del.Foreground = $bc.ConvertFrom("#FFB98CFF"); $del.ToolTip = "Remove"
            $del.Add_Click({ param($b) $script:favs.Remove($b.Tag); Save-Favs; Update-FavButton; & $script:renderFavs; Update-Theme })
            [Windows.Controls.DockPanel]::SetDock($del, "Right"); [void]$row.Children.Add($del)
            $img = New-Object Windows.Controls.Border; $img.Width = 42; $img.Height = 42; $img.CornerRadius = 8; $img.Margin = "0,0,10,0"; $img.Background = $bc.ConvertFrom("#FF4A2C48")
            if ($f.art) { try { $ib = New-Object Windows.Media.ImageBrush ([Windows.Media.Imaging.BitmapImage]::new([Uri]$f.art)); $ib.Stretch = "UniformToFill"; $img.Background = $ib } catch {} }
            [Windows.Controls.DockPanel]::SetDock($img, "Left"); [void]$row.Children.Add($img)
            $txt = New-Object Windows.Controls.StackPanel; $txt.VerticalAlignment = "Center"; $txt.Cursor = "Hand"; $txt.Background = [Windows.Media.Brushes]::Transparent; $txt.Tag = $f
            $txt.ToolTip = "Search on YouTube"
            $txt.Add_MouseLeftButtonUp({ param($sd) Start-Process ("https://www.youtube.com/results?search_query=" + [Uri]::EscapeDataString("$($sd.Tag.artist) $($sd.Tag.title)")) })
            $txt.Add_MouseLeftButtonDown({ param($sd, $e) $e.Handled = $true })
            $a = New-Object Windows.Controls.TextBlock; $a.Text = $f.title; $a.FontSize = 12; $a.FontWeight = "Bold"; $a.Foreground = $bc.ConvertFrom("#FFFFF0F6"); $a.TextTrimming = "CharacterEllipsis"
            $b2 = New-Object Windows.Controls.TextBlock; $b2.Text = $f.artist; $b2.FontSize = 11; $b2.Foreground = $bc.ConvertFrom("#FFE8C3D8"); $b2.TextTrimming = "CharacterEllipsis"
            $c3 = New-Object Windows.Controls.TextBlock; $c3.Text = "$($f.station)  ·  $($f.added)"; $c3.FontSize = 9; $c3.FontWeight = "SemiBold"; $c3.Foreground = $bc.ConvertFrom("#FFB98CFF")
            [void]$txt.Children.Add($a); [void]$txt.Children.Add($b2); [void]$txt.Children.Add($c3); [void]$row.Children.Add($txt)
            [void]$list.Children.Add($row)
        }
    }
    $w.Show(); & $script:renderFavs; Update-Theme
}
$favItem = New-Object Windows.Controls.MenuItem; $favItem.Header = "Favorites…"; $favItem.Add_Click({ Show-Favorites })
$menu.Items.Insert(1, $favItem)

# ---------- Themes ----------
# Every colour in the widget is one of 7 roles. Elements are built with Neuro-sama colours; Update-Theme
# walks the open windows and swaps each role's colour for the active palette (keeping its transparency).
$Themes = [ordered]@{
    "Neuro-sama" = @{ accent="FF9EC7"; accent2="B98CFF"; text="FFF0F6"; sub="E8C3D8"; bg1="2B1A2F"; bg2="3D1F3A"; art="4A2C48" }
    "Evil Neuro" = @{ accent="FF4D6D"; accent2="C77DFF"; text="FFF1F3"; sub="E6B8C2"; bg1="1A0E12"; bg2="2E0F18"; art="3A1620" }
    "Turtle"     = @{ accent="5EEAD4"; accent2="4ADE80"; text="F0FDF9"; sub="B9E5D8"; bg1="0F2420"; bg2="133A30"; art="1E4A3F" }
    "Ocean"      = @{ accent="7DD3FC"; accent2="818CF8"; text="F0F9FF"; sub="BFDBFE"; bg1="0B1B2E"; bg2="13294A"; art="1E3A5F" }
    "Sunset"     = @{ accent="FDBA74"; accent2="F472B6"; text="FFF7ED"; sub="FED7AA"; bg1="2A140E"; bg2="3B1A22"; art="4A2A24" }
    "Mono"       = @{ accent="E5E5E5"; accent2="A3A3A3"; text="FAFAFA"; sub="D4D4D4"; bg1="141414"; bg2="262626"; art="333333" }
}
$NightScale = @{ accent=0.78; accent2=0.78; text=0.86; sub=0.78; bg1=0.5; bg2=0.5; art=0.6 }
function Get-Palette($name, $night) {
    $t = $Themes[$name]; if (-not $t) { $t = $Themes["Neuro-sama"] }
    if (-not $night) { return $t }
    $n = @{}
    foreach ($k in $t.Keys) {
        $v = [Convert]::ToInt32($t[$k], 16); $f = $NightScale[$k]
        $n[$k] = "{0:X2}{1:X2}{2:X2}" -f [int](($v -shr 16 -band 255) * $f), [int](($v -shr 8 -band 255) * $f), [int](($v -band 255) * $f)
    }
    $n
}
# reverse lookup: any colour from any theme (day or night) -> its role
$script:roleOf = @{}
foreach ($tn in $Themes.Keys) { foreach ($nt in $false, $true) { $pl = Get-Palette $tn $nt; foreach ($k in $pl.Keys) { $script:roleOf[$pl[$k]] = $k } } }

function Convert-ThemeBrush($b, $pal) {
    if ($b -is [Windows.Media.SolidColorBrush]) {
        $col = $b.Color; $hex = "{0:X2}{1:X2}{2:X2}" -f $col.R, $col.G, $col.B
        $role = $script:roleOf[$hex]; if (-not $role -or $pal[$role] -eq $hex) { return $null }
        $v = [Convert]::ToInt32($pal[$role], 16)
        return New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromArgb($col.A, ($v -shr 16 -band 255), ($v -shr 8 -band 255), ($v -band 255)))
    }
    if ($b -is [Windows.Media.GradientBrush]) {
        $nb = $b.Clone(); $changed = $false
        foreach ($st in $nb.GradientStops) {
            $col = $st.Color; $hex = "{0:X2}{1:X2}{2:X2}" -f $col.R, $col.G, $col.B
            $role = $script:roleOf[$hex]
            if ($role -and $pal[$role] -ne $hex) { $v = [Convert]::ToInt32($pal[$role], 16); $st.Color = [Windows.Media.Color]::FromArgb($col.A, ($v -shr 16 -band 255), ($v -shr 8 -band 255), ($v -band 255)); $changed = $true }
        }
        if ($changed) { return $nb }
    }
    $null
}
$BrushProps = "Background", "Foreground", "BorderBrush", "Fill", "CaretBrush"
function Update-ThemeTree($root, $pal) {
    $stack = New-Object System.Collections.Stack; $stack.Push($root)
    while ($stack.Count) {
        $el = $stack.Pop()
        foreach ($pn in $BrushProps) {
            $pp = $el.PSObject.Properties[$pn]
            if ($pp -and $pp.Value) { $nb = Convert-ThemeBrush $pp.Value $pal; if ($nb) { $el.$pn = $nb } }
        }
        if ($el -is [Windows.Media.Visual]) {
            $cnt = [Windows.Media.VisualTreeHelper]::GetChildrenCount($el)
            for ($i = 0; $i -lt $cnt; $i++) { $stack.Push([Windows.Media.VisualTreeHelper]::GetChild($el, $i)) }
        }
    }
}
if (-not $cfg.PSObject.Properties["theme"])    { $cfg | Add-Member theme "Neuro-sama" }
if (-not $cfg.PSObject.Properties["autoDark"]) { $cfg | Add-Member autoDark $false }
function Test-Night { $h = (Get-Date).Hour; [bool]$cfg.autoDark -and ($h -ge 19 -or $h -lt 7) }
function Update-Theme {
    $pal = Get-Palette $cfg.theme (Test-Night)
    foreach ($w in $win, $script:reqWin, $script:pickWin, $script:favWin) { if ($w) { Update-ThemeTree $w $pal } }
}
$thMenu = New-Object Windows.Controls.MenuItem; $thMenu.Header = "Theme"
foreach ($tn in $Themes.Keys) {
    $mi = New-Object Windows.Controls.MenuItem; $mi.Header = $tn; $mi.Tag = $tn; $mi.IsChecked = ($cfg.theme -eq $tn)
    $mi.Add_Click({
        param($s)
        foreach ($o in $thMenu.Items) { if ($o -is [Windows.Controls.MenuItem] -and $o.Tag) { $o.IsChecked = ($o -eq $s) } }
        $cfg.theme = $s.Tag; $cfg | ConvertTo-Json | Set-Content $cfgPath; Update-Theme
    })
    [void]$thMenu.Items.Add($mi)
}
[void]$thMenu.Items.Add((New-Object Windows.Controls.Separator))
$adItem = New-Object Windows.Controls.MenuItem; $adItem.Header = "Auto dark at night (19:00–07:00)"; $adItem.IsCheckable = $true; $adItem.IsChecked = [bool]$cfg.autoDark
$adItem.Add_Click({ $cfg.autoDark = $adItem.IsChecked; $cfg | ConvertTo-Json | Set-Content $cfgPath; Update-Theme })
[void]$thMenu.Items.Add($adItem)
$menu.Items.Insert(2, $thMenu)

# re-apply every 2s: catches newly built rows (history, schedule, art) and the 07:00 / 19:00 switch
$themeTimer = New-Object Windows.Threading.DispatcherTimer; $themeTimer.Interval = [TimeSpan]::FromSeconds(2)
$themeTimer.Add_Tick({ Update-Theme }); $themeTimer.Start()
$win.Add_ContentRendered({ Update-Theme })
# ---------- Tray icon: hide/show the widget ----------
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$bmp = New-Object Drawing.Bitmap 32, 32
$g = [Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAliasGridFit"
$g.FillEllipse((New-Object Drawing.Drawing2D.LinearGradientBrush ([Drawing.Point]::new(0,0)), ([Drawing.Point]::new(32,32)), ([Drawing.Color]::FromArgb(255,255,158,199)), ([Drawing.Color]::FromArgb(255,185,140,255))), 1, 1, 30, 30)
$g.DrawString([string][char]0x266A, (New-Object Drawing.Font "Segoe UI Symbol", 15, ([Drawing.FontStyle]::Bold)), [Drawing.Brushes]::White, 5, 1)
$g.Dispose()
$tray = New-Object Windows.Forms.NotifyIcon
$tray.Icon = [Drawing.Icon]::FromHandle($bmp.GetHicon()); $tray.Text = "Radio widget"; $tray.Visible = $true

function Set-WidgetVisible($show) {
    if ($show) { $win.Show(); Send-ToBottom } else { $win.Hide() }
    $trayToggle.Text = if ($show) { "Hide widget" } else { "Show widget" }
    $cfg.hidden = -not $show; $cfg | ConvertTo-Json | Set-Content $cfgPath
}
$trayMenu = New-Object Windows.Forms.ContextMenuStrip
$trayToggle = $trayMenu.Items.Add("Hide widget")
$trayToggle.Add_Click({ Set-WidgetVisible (-not $win.IsVisible) })
$trayReq = $trayMenu.Items.Add("Request a song…"); $trayReq.Add_Click({ Show-Requests })
$trayFav = $trayMenu.Items.Add("Favorites…"); $trayFav.Add_Click({ Show-Favorites })
[void]$trayMenu.Items.Add((New-Object Windows.Forms.ToolStripSeparator))
$trayExit = $trayMenu.Items.Add("Exit"); $trayExit.Add_Click({ $win.Close() })
$tray.ContextMenuStrip = $trayMenu
$tray.Add_MouseClick({ param($s, $e) if ($e.Button -eq "Left") { Set-WidgetVisible (-not $win.IsVisible) } })

$hideItem = New-Object Windows.Controls.MenuItem; $hideItem.Header = "Hide (show again from tray)"
$hideItem.Add_Click({ Set-WidgetVisible $false })
$menu.Items.Insert($menu.Items.Count - 1, $hideItem)
$win.Add_Closed({ $tray.Visible = $false; $tray.Dispose() })

# Exit only when the widget is closed (not when hidden); keep tray state across restarts
if (-not $cfg.PSObject.Properties["hidden"]) { $cfg | Add-Member hidden $false }
$app = New-Object Windows.Application
$app.ShutdownMode = "OnExplicitShutdown"
$win.Add_Closed({ $app.Shutdown() })
$win.Add_ContentRendered({ if ($cfg.hidden) { Set-WidgetVisible $false } })
# restore the saved position (kept on-screen in case a monitor was unplugged)
if ($cfg.PSObject.Properties["left"]) {
    $vl = [Windows.SystemParameters]::VirtualScreenLeft; $vt = [Windows.SystemParameters]::VirtualScreenTop
    $win.Left = [math]::Min([math]::Max([double]$cfg.left, $vl), $vl + [Windows.SystemParameters]::VirtualScreenWidth - 100)
    $win.Top  = [math]::Min([math]::Max([double]$cfg.top,  $vt), $vt + [Windows.SystemParameters]::VirtualScreenHeight - 100)
} else { $cfg | Add-Member left 40; $cfg | Add-Member top 40 }
$win.Show()
[void]$app.Run()
