#!/usr/bin/env bash
# Battery menu (fuzzel): shows charge, state, time left and health.

source "$(dirname "$(readlink -f "$0")")/toggle.sh"
toggle_menu battery
# If power-profiles-daemon is installed, it also lets you switch profiles.

B=/sys/class/power_supply/BAT0
cap=$(cat $B/capacity)
state=$(cat $B/status)                       # Charging / Discharging / Full / Not charging
now=$(cat $B/energy_now)                     # µWh
full=$(cat $B/energy_full)
design=$(cat $B/energy_full_design)
power=$(cat $B/power_now 2>/dev/null); [[ $power =~ ^[0-9]+$ ]] || power=0   # µW (not always reported)
cycles=$(cat $B/cycle_count 2>/dev/null); [ "$cycles" = 0 ] && cycles=""

hm() { printf '%dh %02dm' $(( $1 / 60 )) $(( $1 % 60 )); }
eta=""
if [ "$power" -gt 0 ]; then
  case "$state" in
    Discharging) eta="  ·  $(hm $(( now * 60 / power ))) left" ;;
    Charging)    eta="  ·  $(hm $(( (full - now) * 60 / power ))) to full" ;;
  esac
fi
watts=$(awk -v p="$power" 'BEGIN{printf "%.1f", p/1000000}')
health=$(( full * 100 / design ))

lines=("$cap%  ·  $state$eta")
[ "$power" -gt 0 ] && lines+=("Power draw  ${watts} W")
lines+=("Health  ${health}%${cycles:+  ·  $cycles cycles}")
n=${#lines[@]}

profiles=()
if command -v powerprofilesctl >/dev/null; then
  cur=$(powerprofilesctl get)
  for p in $(powerprofilesctl list | sed -nE 's/^[ *]+([a-z-]+):$/\1/p'); do
    m=" "; [ "$p" = "$cur" ] && m="*"
    profiles+=("$m Profile: $p")
  done
fi

i=$(printf '%s\n' "${lines[@]}" "${profiles[@]}" \
  | fuzzel --dmenu --keyboard-focus=on-demand --anchor top-right --x-margin 8 --y-margin 6 --index --width 42 --prompt 'battery: ' --lines $(( n + ${#profiles[@]} ))) || exit
[ -z "$i" ] && exit
if [ "$i" -ge "$n" ]; then
  p=${profiles[$(( i - n ))]#* Profile: }
  powerprofilesctl set "$p" && notify-send -u low "Power profile" "$p" 2>/dev/null
fi
