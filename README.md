# AzuraCast Desktop Widget

A small "Now Playing" widget for Windows that sits on your wallpaper and shows what any [AzuraCast](https://www.azuracast.com/) radio station is playing. You can listen, request songs and keep favorites without opening a browser.

![The widget hanging on the desktop](docs/screenshot.webp)

## Features

- **Now playing:** album art, title, artist, listener count, LIVE tag, and a progress bar
- **Listen in:** play/pause and volume, using the station's HLS stream so playback is smooth from the start, with a fallback to the regular stream
- **Media keys:** play/pause from your keyboard and the Windows media overlay, which shows the song and cover
- **Song requests:** search the station's library and request a song
- **Favorites:** press ♡ to save a song, then browse the list and search any of them on YouTube
- **Up next & recently played:** show either one, both, or neither
- **Schedule:** the station's upcoming shows, with the current one highlighted
- **Any AzuraCast server:** *Change stream…* lists every public station on a server, so you can click one to switch
- **leon.music support:** point *Change stream…* at a leon.music server, sign in, and play your own library, either a playlist or a shuffle of all songs. You get previous/next buttons, cover art and auto-advance.
- **Themes:** Neuro-sama, Evil Neuro, Turtle, Ocean, Sunset, Mono, plus an optional automatic night mode from 19:00 to 07:00 with moonlit colors. The right-click menu, tray menu and tray icon follow the theme too.
- **Desktop-only:** it stays behind your windows, survives *Show desktop* (Win+D), and has no taskbar button
- **Hanging sign mode:** the widget hangs from the top of the screen on two ropes
- **Adjustable:** opacity and size (60–200%), plus a tray icon to hide or show it
- **Remembers everything:** position and all settings are saved between restarts

## Requirements

- Windows 10 or 11
- Windows PowerShell 5.1, which comes with Windows, so there's nothing to install
- The [Montserrat](https://fonts.google.com/specimen/Montserrat) font. It's optional, and the widget falls back to the default font without it.

## Install

1. Download or clone this repo anywhere, e.g. `Desktop\AzuraWidget`.
2. Double-click **`Start Widget.vbs`**. It runs the widget with no console window.
3. To start it at login, press <kbd>Win</kbd>+<kbd>R</kbd>, type `shell:startup`, and put a shortcut to `Start Widget.vbs` in that folder.

## Usage

- **Drag** the widget to move it.
- **Right-click** it for these options: Refresh, Change stream…, Favorites…, Theme, Opacity, Size, Hanging sign, Up next & history, Show schedule, Hide, Close.
- **Tray icon (♪):** left-click to hide or show the widget. Right-click for Request a song, Favorites, or Exit.

The widget starts on **Swarm Radio** (`stream.zyphonic.co.uk`). Use *Change stream…* to point it at any AzuraCast server and station.

## Files

| File | Purpose |
|---|---|
| `AzuraWidget.ps1` | The widget, written in PowerShell with WPF |
| `Start Widget.vbs` | Launcher that hides the console window |
| `settings.json` | Your settings, created automatically and not tracked by git |
| `favorites.json` | Your favorite songs, created automatically and not tracked by git |
| `cache/` | Recently played leon.music songs and covers (the 15 newest), not tracked by git |
