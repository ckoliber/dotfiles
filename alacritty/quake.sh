#!/usr/bin/env bash
set -euo pipefail

self=$(realpath "$0") desktop=${XDG_CURRENT_DESKTOP:-}

if [ "${1:-}" = toggle ]; then
  pgrep -f '^alacritty --class quake' >/dev/null || exec alacritty --class quake
  if [[ $desktop == *KDE* ]]; then
    js=${XDG_RUNTIME_DIR:-/tmp}/quake.js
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
  ! gsettings writable org.gnome.shell.extensions.dash-to-dock app-hotkey-1 >/dev/null 2>&1 ||
    gsettings set org.gnome.shell.extensions.dash-to-dock app-hotkey-1 "['<Control>1']"
  ;;
*KDE*)
  mkdir -p ~/.local/share/applications
  printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=Quake' "Exec=\"$self\" toggle" 'NoDisplay=true' >~/.local/share/applications/quake.desktop
  kwriteconfig6 --file kglobalshortcutsrc --group services --group quake.desktop --key _launch Ctrl+1
  ;;
*XFCE*)
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Primary>1' -n -t string -s "\"$self\" toggle"
  ;;
*LXQt*)
  lxqt=~/.config/lxqt/globalkeyshortcuts.conf
  mkdir -p ~/.config/lxqt
  [ -e "$lxqt" ] || cp /etc/xdg/lxqt/globalkeyshortcuts.conf "$lxqt" 2>/dev/null || touch "$lxqt"
  sed -i '/^\[Control%2B1\.999\]$/,/^Exec=/d' "$lxqt"
  printf '%s\n' '[Control%2B1.999]' 'Comment=Quake' 'Enabled=true' "Exec=$self, toggle" >>"$lxqt"
  ;;
*) echo "Bind Ctrl+1 to \"$self\" toggle" >&2 ;;
esac
