#!/usr/bin/env bash
# Quake mode: Ctrl+1 runs `quake.sh toggle` to open Alacritty, or minimize it when focused and restore it otherwise.
# The desktop takes Ctrl+1 before Alacritty sees it, and Wayland can't read or focus other apps' windows,
# so KDE asks KWin and X11 uses xdotool; GNOME only focuses its first favorite app
set -euo pipefail

self=$(realpath "$0") desktop=${XDG_CURRENT_DESKTOP:-}

if [ "${1:-}" = toggle ]; then
  pgrep -f '^alacritty --class quake' >/dev/null || exec alacritty --class quake
  if [[ $desktop == *KDE* ]]; then
    # KWin only runs scripts from files
    js=$(mktemp --suffix=.js) && trap 'rm -f "$js"' EXIT
    echo 'const q = workspace.windowList().find((w) => w.resourceClass === "quake");
      if (workspace.activeWindow === q) q.minimized = true; else { q.minimized = false; workspace.activeWindow = q; }' >"$js"
    kwin() { dbus-send --session --print-reply=literal --dest=org.kde.KWin "$@"; }
    kwin /Scripting org.kde.kwin.Scripting.unloadScript string:quake >/dev/null
    kwin "/Scripting/Script$(kwin /Scripting org.kde.kwin.Scripting.loadScript string:"$js" string:quake | awk '{print $2}')" org.kde.kwin.Script.run >/dev/null
  elif [ -z "${WAYLAND_DISPLAY:-}" ]; then
    q=$(xdotool search --classname '^quake$' | head -n 1)
    [ "$(xdotool getactivewindow)" = "$q" ] && xdotool windowminimize "$q" || xdotool windowactivate "$q"
  fi
  exit
fi

case $desktop in
*GNOME*)
  favorites=$(gsettings get org.gnome.shell favorite-apps | sed -E "s/@as //; s/'Alacritty\.desktop',? ?//; s/^\[/['Alacritty.desktop', /; s/, \]$/]/")
  gsettings set org.gnome.shell favorite-apps "$favorites"
  gsettings set org.gnome.shell.keybindings switch-to-application-1 "['<Control>1']"
  # Ubuntu's dock replaces the shell's app hotkeys with its own
  ! gsettings writable org.gnome.shell.extensions.dash-to-dock app-hotkey-1 >/dev/null 2>&1 ||
    gsettings set org.gnome.shell.extensions.dash-to-dock app-hotkey-1 "['<Control>1']"
  ;;
*KDE*)
  # Plasma binds global shortcuts to .desktop files and reads them at login
  mkdir -p ~/.local/share/applications
  printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=Quake' "Exec=\"$self\" toggle" 'NoDisplay=true' >~/.local/share/applications/quake.desktop
  kwriteconfig6 --file kglobalshortcutsrc --group services --group quake.desktop --key _launch Ctrl+1
  ;;
*XFCE*)
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Primary>1' -n -t string -s "\"$self\" toggle"
  ;;
*LXQt*)
  # The user file replaces the system one rather than extending it, so start from the defaults; it's read at login
  lxqt=~/.config/lxqt/globalkeyshortcuts.conf
  mkdir -p ~/.config/lxqt
  [ -e "$lxqt" ] || [ ! -e /etc/xdg/lxqt/globalkeyshortcuts.conf ] || cp /etc/xdg/lxqt/globalkeyshortcuts.conf "$lxqt"
  # Replace any earlier entry; Exec is a comma separated argument list
  [ ! -e "$lxqt" ] || sed -i '/^\[Control%2B1\.999\]$/,/^Exec=/d' "$lxqt"
  printf '%s\n' '[Control%2B1.999]' 'Comment=Quake' 'Enabled=true' "Exec=$self, toggle" >>"$lxqt"
  ;;
*) echo "Quake mode isn't set up for this desktop, bind Ctrl+1 to \"$self\" toggle" >&2 ;;
esac
