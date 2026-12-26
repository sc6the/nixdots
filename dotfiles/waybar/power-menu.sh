#!/usr/bin/env bash
# Power menu for the waybar power icon, shown with fuzzel.
choice=$(printf 'Lock\nSuspend\nHibernate\nLog out\nReboot\nShut down\n' | fuzzel --dmenu --anchor top-left --x-margin 8 --y-margin 6 --prompt 'power: ' --lines 6 --width 20)

case "$choice" in
  Lock)      swaylock ;;
  Suspend)   systemctl suspend ;;
  Hibernate) systemctl hibernate ;;
  "Log out") niri msg action quit --skip-confirmation ;;
  Reboot)    systemctl reboot ;;
  "Shut down") systemctl poweroff ;;
esac
