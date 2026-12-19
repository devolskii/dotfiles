<div align="center">

# 🌙 dotfiles

**Arch Linux · Hyprland · Quickshell · Material You colors from every wallpaper**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland_0.57-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)](https://hyprland.org)
[![Quickshell](https://img.shields.io/badge/Quickshell-ffb694?style=for-the-badge&logo=qt&logoColor=black)](https://quickshell.org)
[![ML4W](https://img.shields.io/badge/based_on-ML4W-713718?style=for-the-badge)](https://github.com/mylinuxforwork/dotfiles)

<img src="assets/screenshot.png" alt="Desktop: waybar, kitty with fastfetch" width="100%">

</div>

---

## ✨ Highlights

- 🎨 **Colors follow the wallpaper.** [matugen](https://github.com/InioX/matugen) generates a Material You palette that kitty, waybar, rofi and the lock screen all pick up.
- 🔐 **A login screen that matches the lock screen.** greetd runs a hand-written **Quickshell** login screen (in a minimal Hyprland) with the current wallpaper, matugen colors and avatar, plus sleep / restart / shut down buttons. Logging in starts Hyprland through uwsm, via a small wrapper (`greetd-session.sh`) that logs each login to `/tmp/greetd-session-<uid>.log`.
- 🔒 **Custom lock screen.** Also Quickshell: a blurred wallpaper, a large clock, an avatar wrapped in a live **cava audio ring** and a *Now Playing* card.
- 👻 **Pac-Man progress bars in pacman.** `ILoveCandy` is drawn with real Nerd Font glyphs (`󰮯 • • •`) and keeps its chomping animation. A tiny `LD_PRELOAD` shim keeps them through pacman updates.
- 🗂️ **Backed up as a bare git repo.** Every file stays where it lives, with no symlink farm.

## 🧩 The stack

| Role | Tool |
|---|---|
| **OS** | Arch Linux (`linux` kernel) |
| **Compositor** | Hyprland, configured in Lua, launched with uwsm |
| **Login** | greetd + Quickshell login screen → uwsm |
| **Lock screen** | Quickshell (custom QML) + hypridle |
| **Bar** | Waybar |
| **Launcher** | Rofi |
| **Notifications** | SwayNC |
| **Dock** | nwg-dock-hyprland |
| **Logout menu** | wlogout |
| **Wallpaper** | awww + Quickshell wallpaper picker |
| **Colors** | matugen (Material You) |
| **Terminal** | kitty, with cursor trail |
| **Shell** | zsh + oh-my-zsh + oh-my-posh (`pills` theme) |
| **Fonts** | JetBrainsMono Nerd Font · Fira Sans |
| **Editor** | Neovim · GNOME Text Editor |
| **Files** | Nemo |
| **Browser** | Brave |
| **System monitor** | btop · fastfetch |
| **Audio visualizer** | cava |
| **Clipboard** | cliphist |
| **Input method** | fcitx5 |

## ⌨️ Keybindings

`SUPER` is the main modifier. Press **`SUPER + CTRL + K`** for the full list.

<table>
<tr><td valign="top">

| Keys | Action |
|---|---|
| `SUPER + Enter` | Terminal |
| `SUPER + CTRL + Enter` | App launcher |
| `SUPER + B` | Browser |
| `SUPER + E` | File manager |
| `SUPER + CTRL + E` | Emoji picker |
| `SUPER + CTRL + C` | Calculator |
| `SUPER + CTRL + P` | Power menu |
| `SUPER + CTRL + K` | Show keybindings |

</td><td valign="top">

| Keys | Action |
|---|---|
| `SUPER + Q` | Close window |
| `SUPER + F` | Fullscreen |
| `SUPER + M` | Maximize |
| `SUPER + T` | Toggle floating |
| `SUPER + J` | Toggle split |
| `SUPER + G` | Group windows |
| `SUPER + ←↑→↓` | Move focus |
| `SUPER + ALT + ←↑→↓` | Swap windows |

</td><td valign="top">

| Keys | Action |
|---|---|
| `SUPER + SHIFT + W` | Next wallpaper |
| `SUPER + CTRL + W` | Wallpaper picker |
| `SUPER + ALT + W` | Random wallpaper |
| `SUPER + End` | Screenshot |
| `SUPER + ALT + S` | Area screenshot |
| `SUPER + ALT + A` | Text from screen (OCR) |
| `SUPER + SHIFT + B` | Reload waybar |
| `SUPER + CTRL + R` | Reload Hyprland |

</td></tr>
</table>

## 📁 What's in here

```
~
├── .mydotfiles/com.ml4w.dotfiles/   ← most configs; ~/.config/* symlinks here
│   └── .config/
│       ├── hypr/          Hyprland (Lua), hypridle, scripts
│       ├── quickshell/    login + lock screens, wallpaper picker, overview
│       ├── waybar/  rofi/  swaync/  wlogout/  nwg-dock-hyprland/
│       ├── kitty/  fish/  ohmyposh/  fastfetch/  btop/
│       └── matugen/  ml4w/  gtk-3.0/  gtk-4.0/  qt6ct/
├── .config/               nvim · cava · fcitx5 · hyprlock · rofi · mimeapps.list
├── .local/share/          GitHub Copilot desktop entry + icon
├── .backup-extra/         system files that live outside $HOME
│   ├── pkglist.txt        explicitly installed packages
│   ├── pkglist-aur.txt    AUR packages
│   ├── pacman.conf
│   ├── pacman-candy.c     Nerd Font Pac-Man shim
│   └── pacman-wrapper     → /usr/local/bin/pacman
├── .zshrc  .zprofile  .gitconfig
└── .github/README.md      you are here
```

## 🚀 Restore on a fresh Arch install

<details>
<summary><b>1. Clone the dotfiles</b></summary>

```sh
git clone --bare https://github.com/<you>/dotfiles.git ~/.dotfiles
alias config='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
config checkout          # move aside any files it says would be overwritten, then retry
config config status.showUntrackedFiles no
```
</details>

<details>
<summary><b>2. Install packages</b></summary>

```sh
sudo pacman -S --needed - < ~/.backup-extra/pkglist.txt
paru -S --needed - < ~/.backup-extra/pkglist-aur.txt   # or yay
```

Then run the [ML4W installer](https://github.com/mylinuxforwork/dotfiles) once to recreate the `~/.config` symlinks.
</details>

<details>
<summary><b>3. Pac-Man progress bar</b></summary>

```sh
cd ~/.backup-extra
gcc -O2 -shared -fPIC -o pacman-candy.so pacman-candy.c -ldl
sudo install -Dm755 pacman-candy.so /usr/local/lib/pacman-candy.so
sudo install -Dm755 pacman-wrapper /usr/local/bin/pacman
sudo cp pacman.conf /etc/pacman.conf   # has Color + ILoveCandy
```
</details>

<details>
<summary><b>4. Login screen</b></summary>

```sh
sudo ~/.config/quickshell/greeter/install.sh
systemctl --user enable --now qs-greeter-sync.path
~/.config/quickshell/greeter/sync-assets.sh
```

The installer sets up greetd with the Quickshell login screen and turns off any other display manager. The sync unit copies the wallpaper, colors and avatar to `/var/lib/qs-greeter` whenever they change, so the login screen can read them. If logging in drops you back to the login screen, check `/tmp/greetd-session-$(id -u).log`. If the login screen itself fails, press Ctrl+Alt+F2, log in, and run `sudo ~/.config/quickshell/greeter/uninstall.sh`.
</details>

## 🔄 Everyday use

```sh
config status                                   # what changed
config add ~/.config/something                  # track something new
config add -u && config commit -m "update" && config push
```

<div align="center">

---

<sub>Built on <a href="https://github.com/mylinuxforwork/dotfiles">ML4W dotfiles</a> · made with ☕ and too many reloads of Hyprland</sub>

</div>
