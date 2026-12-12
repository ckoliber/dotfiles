#Requires AutoHotkey v2.0
#SingleInstance Force

#HotIf !WinActive("ahk_exe alacritty.exe")
^1:: {
  if !WinExist("ahk_exe alacritty.exe") {
    Run "alacritty.exe", EnvGet("USERPROFILE")
    WinWait "ahk_exe alacritty.exe"
  }
  WinRestore
  WinActivate
  MonitorGetWorkArea MonitorGetPrimary(), &left, &top, &right, &bottom
  WinMove left, top, right - left, (bottom - top) // 2
}
