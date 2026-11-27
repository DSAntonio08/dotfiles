# dotfiles

my niri setup. got tired of the whole macos-clone thing (dock, glass, rounded
corners everywhere...) so this is kinda the opposite: flat, square, beige. done.

![desktop](screenshots/desktop.png)

| nvim | lavat, bar in plain beige |
|---|---|
| ![nvim](screenshots/nvim.png) | ![lavat](screenshots/lavat.png) |

## what's in here

- **niri**: the wm. gaps, borders, startup stuff, all the keybinds
- **quickshell**: bar on the left, app launcher, clipboard history,
  notifications, lock screen, wallpaper. all hand-written, no framework
- **ghostty**: solarized light, but with warm ink-black text bc the blue was meh

nvim has its own repo: [nvim_config](https://github.com/DSAntonio08/nvim_config)

## install

```sh
git clone https://github.com/DSAntonio08/dotfiles.git ~/.config/dotfiles
~/.config/dotfiles/install.sh
```

it checks if you've got everything, then symlinks `niri/`, `quickshell/` and
`ghostty/` into `~/.config`. whatever was there before gets moved to
`~/.config/dotfiles-replaced/`, nothing's deleted. running it twice is fine.

then log out and back into niri, that starts everything.

```sh
./install.sh --check      # only check deps
./install.sh --uninstall  # remove the links, put your old stuff back
```

### deps

| what               | gentoo package               | why                          |
|--------------------|------------------------------|------------------------------|
| niri               | `gui-wm/niri` (guru)         | the wm                       |
| quickshell         | `gui-apps/quickshell` (guru) | bar, launcher, lock, etc.    |
| ghostty            | `x11-terms/ghostty`          | terminal                     |
| wl-clipboard       | `gui-apps/wl-clipboard`      | clipboard history            |
| cliphist           | `app-misc/cliphist` (guru)   | clipboard history            |
| JetBrains Mono     | `media-fonts/jetbrains-mono` | the font, everywhere         |
| swaylock           | `gui-apps/swaylock`          | only for its pam file, the lock screen logs in through `/etc/pam.d/swaylock` |

on another distro the names are pretty much the same. one gentoo-only thing:
niri starts pipewire with `gentoo-pipewire-launcher` (openrc has no systemd
user units). on systemd distros just delete that line in `niri/config.kdl`.

## layout

```
~/.config/dotfiles/
├── install.sh            links everything, checks deps
├── niri/
│   └── config.kdl        look, startup, keybinds
├── quickshell/
│   ├── shell.qml         entry point, just loads the rest
│   ├── Theme.qml         every color, font and size + the wallpaper
│   ├── Bar.qml           the bar on the left
│   ├── Picker.qml        dmenu-ish list, used by the two below
│   ├── Launcher.qml        app launcher (Mod+A)
│   ├── Clipboard.qml       clipboard history (Mod+X)
│   ├── Notifications.qml popups, top right
│   ├── Lock.qml          lock screen (Mod+Shift+L)
│   ├── Wallpaper.qml     wallpaper + its picker (Mod+Shift+W)
│   ├── Wall.qml          current wallpaper + bar colours taken from it
│   ├── Niri.qml          workspaces + windows from `niri msg -j event-stream`
│   ├── Sys.qml           cpu + mem from /proc
│   └── MonoText.qml      text in the theme font
├── ghostty/
│   ├── config.ghostty
│   └── shaders/          cursor trail
├── wallpaper/            put images here
└── screenshots/
```

## the bar

top to bottom: workspaces (little square = has windows, violet = the one
you're on), the focused window's title (sideways), tray, cpu, mem, volume,
clock. scroll on vol to change it, click to mute. click a workspace to go there.

the bar takes the average colour of the current wallpaper, text flips between
cream and ink black so it stays readable. no wallpaper = plain beige.
`Mod+Shift+B` flips between that and plain beige (remembered).

quickshell has no niri module (at least in 0.3.1), so `Niri.qml` just reads
niri's event stream. works fine.

## keys

the ones that matter, `Mod+Shift+C` shows all of them.

| key                   | does                                         |
|-----------------------|----------------------------------------------|
| `Mod+T`               | terminal                                     |
| `Mod+A`               | launcher. no match + enter runs it as a command |
| `Mod+X`               | clipboard history                            |
| `Mod+Shift+L`         | lock                                         |
| `Mod+Shift+W`         | wallpaper picker (lists `wallpaper/` + `none` for plain beige, remembers the pick) |
| `Mod+Shift+B`         | bar colour: from the wallpaper, or plain beige |
| `Mod+Q`               | close window                                 |
| `Mod+H` / `Mod+L`     | focus column left / right                    |
| `Mod+J` / `Mod+K`     | workspace down / up                          |
| `Mod+1`..`9`          | go to workspace                              |
| `Mod+Ctrl+H/L/J/K`    | move column around / to another workspace    |
| `Mod+,` / `Mod+.`     | stack window into the next column, or pop it back out (also `Mod+[` / `Mod+]`) |
| `Mod+R`               | column width 1/3, 1/2, 2/3                   |
| `Mod+W`               | column as tabs                               |
| `Mod+Shift+F`         | full width                                   |
| `Mod+V`               | float / unfloat                              |
| `Mod+O`               | overview                                     |
| `Mod+Shift+S`         | screenshot                                   |

in the launcher and clipboard: type to filter, up/down (or tab, ctrl+j/k),
enter to pick, esc to close.

## changing stuff

niri and quickshell reload by themselves when you save. ghostty: `ctrl+shift+,`.

- **colors / font / sizes**: `quickshell/Theme.qml`, and the matching bits in
  `niri/config.kdl` (`layout {}`) and `ghostty/config.ghostty`
- **gaps**: `gaps` in `niri/config.kdl` + `gap` in `Theme.qml`
- **wallpaper**: drop images into `wallpaper/` and pick with `Mod+Shift+W`. the fallback (before you ever picked one) is `wallpaper` in `Theme.qml`:
  `readonly property string wallpaper: "~/.config/dotfiles/wallpaper/whatever.png"`.
  leave it out (or `""`) for plain beige
- **bar width**: `barWidth` in `Theme.qml`

### palette

| what               | color     |
|--------------------|-----------|
| desktop / bar      | `#e9ddb3` |
| windows / popups   | `#fdf6e3` |
| text               | `#2b2420` |
| text, strong       | `#16110e` |
| text, dim          | `#9c8b74` |
| accent             | `#6c71c4` |

the rest is plain solarized. font is JetBrains Mono **Medium** everywhere, regular looked too thin and grey on the light bg.

## if something breaks

- bar gone? `setsid -f qs`
- what's quickshell complaining about: `qs log`
- niri config broken? `niri validate` tells you where

## credits

- cursor trail shader: [sahaj-b/cursor-shaders](https://github.com/sahaj-b/cursor-shaders),
  MIT, license is in `ghostty/shaders/`
- colors: [solarized](https://ethanschoonover.com/solarized/), mostly
- wallpapers: from [dharmx/walls](https://github.com/dharmx/walls)

## license

[MIT](LICENSE). (the shader has its own MIT license, see above)
