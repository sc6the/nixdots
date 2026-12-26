#!/usr/bin/env bash
# Wi-Fi menu (fuzzel): pick a network, disconnect, toggle Wi-Fi.

source "$(dirname "$(readlink -f "$0")")/toggle.sh"
toggle_menu wifi
# Known networks connect directly; new secured ones ask for the password.

menu() { fuzzel --dmenu --keyboard-focus=on-demand --anchor top-right --x-margin 8 --y-margin 6 --index --width 42 --prompt "$1" --lines "$2" ${3:+--mesg "$3"}; }
note() { notify-send -u low "Wi-Fi" "$1" 2>/dev/null; }

if [ "$(nmcli -t -f WIFI radio)" != enabled ]; then
  [ -n "$(printf 'Turn Wi-Fi on\n' | menu 'wifi: ' 1 'Wi-Fi is off')" ] && nmcli radio wifi on && note "Wi-Fi on"
  exit
fi

lock=$''
labels=() ssids=() secure=()
# The connected network, looked up on its own: a router often broadcasts the
# same name twice (2.4 + 5 GHz), and the in-use entry may be the duplicate.
current=$(nmcli -t -e no -f IN-USE,SSID dev wifi list --rescan no 2>/dev/null | sed -n 's/^\*://p' | head -1)
# IN-USE:SIGNAL:SECURITY:SSID  (SSID last, so colons inside it are kept)
while IFS=: read -r inuse signal security ssid; do
  [ -z "$ssid" ] && continue
  for s in "${ssids[@]}"; do [ "$s" = "$ssid" ] && continue 2; done   # skip duplicates
  mark=" "; [ "$ssid" = "$current" ] && mark="*"
  l=" "; [ -n "$security" ] && [ "$security" != "--" ] && l="$lock"
  labels+=("$(printf '%s %3s%%  %s  %s' "$mark" "$signal" "$l" "$ssid")")
  ssids+=("$ssid"); secure+=("$l")
done < <(nmcli -t -e no -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto 2>/dev/null)

n=${#labels[@]}
extra=()
[ -n "$current" ] && extra+=("Disconnect from $current")
extra+=("Rescan" "Turn Wi-Fi off")

status="Not connected"; [ -n "$current" ] && status="Connected to $current"
i=$(printf '%s\n' "${labels[@]}" "${extra[@]}" | menu 'wifi: ' $(( n + ${#extra[@]} > 12 ? 12 : n + ${#extra[@]} )) "$status") || exit
[ -z "$i" ] && exit

if [ "$i" -lt "$n" ]; then
  ssid=${ssids[$i]}
  [ "$ssid" = "$current" ] && exit
  if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
    nmcli connection up id "$ssid" >/dev/null 2>&1 && note "Connected to $ssid" || note "Could not connect to $ssid"
  elif [ "${secure[$i]}" != " " ]; then
    pw=$(fuzzel --dmenu --keyboard-focus=on-demand --anchor top-right --x-margin 8 --y-margin 6 --password --prompt-only 'password: ' --mesg "$ssid" --width 42 </dev/null) || exit
    [ -z "$pw" ] && exit
    nmcli device wifi connect "$ssid" password "$pw" >/dev/null 2>&1 && note "Connected to $ssid" || note "Wrong password or could not connect to $ssid"
  else
    nmcli device wifi connect "$ssid" >/dev/null 2>&1 && note "Connected to $ssid" || note "Could not connect to $ssid"
  fi
else
  case "${extra[$(( i - n ))]}" in
    Disconnect*)      nmcli connection down id "$current" >/dev/null 2>&1 && note "Disconnected" ;;
    Rescan)           nmcli device wifi rescan >/dev/null 2>&1; exec "$0" ;;
    "Turn Wi-Fi off") nmcli radio wifi off && note "Wi-Fi off" ;;
  esac
fi
