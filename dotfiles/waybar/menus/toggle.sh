# Sourced by the bar menus. Closes any open fuzzel menu first:
#   - clicking the same bar item again just closes it (toggle)
#   - clicking a different bar item switches to that menu
# Usage: source toggle.sh; toggle_menu <name>

toggle_menu() {
  local state="${XDG_RUNTIME_DIR:-/tmp}/waybar-menu" prev
  if pgrep -x fuzzel >/dev/null; then
    prev=$(cat "$state" 2>/dev/null)
    pkill -x fuzzel
    for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -x fuzzel >/dev/null || break; sleep 0.05; done
    if [ "$prev" = "$1" ]; then rm -f "$state"; exit 0; fi
  fi
  echo "$1" > "$state"
}
