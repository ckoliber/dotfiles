#!/usr/bin/env bash
# Quake mode: Ctrl+1 opens Alacritty, or closes it since tmux (see .bashrc) keeps the session for the next open.
# Wayland gives no way to read the focused window, so unlike quake.lua and quake.ahk it closes even when unfocused.
# GNOME instead focuses its first favorite app
set -euo pipefail

quake="sh -c \"pkill -f '^alacritty --class quake' || exec alacritty --class quake\"" desktop=${XDG_CURRENT_DESKTOP:-}
if [[ $desktop == *GNOME* ]]; then
  favorites=$(gsettings get org.gnome.shell favorite-apps | sed -E "s/@as //; s/'Alacritty\.desktop',? ?//; s/^\[/['Alacritty.desktop', /; s/, \]$/]/")
  gsettings set org.gnome.shell favorite-apps "$favorites"
  gsettings set org.gnome.shell.keybindings switch-to-application-1 "['<Control>1']"
  # Ubuntu's dock replaces the shell's app hotkeys with its own
  ! gsettings writable org.gnome.shell.extensions.dash-to-dock app-hotkey-1 >/dev/null 2>&1 ||
    gsettings set org.gnome.shell.extensions.dash-to-dock app-hotkey-1 "['<Control>1']"
elif [[ $desktop == *KDE* ]]; then
  # Plasma binds global shortcuts to .desktop files, the same way its own "Add Command" does; it reads them at login
  mkdir -p "$HOME/.local/share/applications"
  printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=Quake' "Exec=$quake" 'NoDisplay=true' \
    >"$HOME/.local/share/applications/quake.desktop"
  kwriteconfig6 --file kglobalshortcutsrc --group services --group quake.desktop --key _launch Ctrl+1
elif [[ $desktop == *XFCE* ]]; then
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Primary>1' -n -t string -s "$quake"
elif [[ $desktop == *LXQt* ]]; then
  # The user file replaces the system one rather than extending it, so start from the defaults; it's read at login
  lxqt=$HOME/.config/lxqt/globalkeyshortcuts.conf
  mkdir -p "$(dirname "$lxqt")"
  [ -e "$lxqt" ] || [ ! -e /etc/xdg/lxqt/globalkeyshortcuts.conf ] || cp /etc/xdg/lxqt/globalkeyshortcuts.conf "$lxqt"
  # Exec is a comma separated argument list
  grep -qF 'Comment=Quake' "$lxqt" 2>/dev/null ||
    printf '\n%s\n' '[Control%2B1.999]' 'Comment=Quake' 'Enabled=true' \
      "Exec=sh, -c, pkill -f '^alacritty --class quake' || exec alacritty --class quake" >>"$lxqt"
else
  echo "Quake mode isn't set up for this desktop, bind Ctrl+1 to $quake" >&2
fi
