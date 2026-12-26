#!/usr/bin/env bash
# Audio menu (fuzzel): pick output device, mute, quick volume, mic mute.

source "$(dirname "$(readlink -f "$0")")/toggle.sh"
toggle_menu audio

menu() { fuzzel --dmenu --keyboard-focus=on-demand --anchor top-right --x-margin 8 --y-margin 6 --index --width 42 --prompt "$1" --lines "$2" ${3:+--mesg "$3"}; }

# Sinks from `wpctl status`: lines between "Sinks:" and the next section, Audio block only
ids=() names=()
while read -r line; do
  def=" "; [[ $line == *"*"* ]] && def="*"
  id=$(sed -E 's/^[^0-9]*([0-9]+)\..*/\1/' <<<"$line")
  name=$(sed -E 's/^[^0-9]*[0-9]+\. +//; s/ +\[vol:.*//' <<<"$line")
  ids+=("$id"); names+=("$def $name")
done < <(wpctl status | sed -n '/^Audio/,/^Video/p' | sed -n '/Sinks:/,/Sources:/p' | grep -E '[0-9]+\. ')

vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)          # "Volume: 0.45" or "... [MUTED]"
pct=$(awk '{printf "%d", $2*100}' <<<"$vol")
muted=""; [[ $vol == *MUTED* ]] && muted=" (muted)"
mic=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
mic_state="Mute microphone"; [[ $mic == *MUTED* ]] && mic_state="Unmute microphone"

n=${#names[@]}
mute_label="Mute"; [ -n "$muted" ] && mute_label="Unmute"
extra=("$mute_label" "Volume 25%" "Volume 50%" "Volume 75%" "Volume 100%" "$mic_state")

i=$(printf '%s\n' "${names[@]}" "${extra[@]}" | menu 'audio: ' $(( n + ${#extra[@]} )) "Volume ${pct}%${muted}") || exit
[ -z "$i" ] && exit

if [ "$i" -lt "$n" ]; then
  wpctl set-default "${ids[$i]}"
else
  case "${extra[$(( i - n ))]}" in
    Mute|Unmute)  wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    "Volume "*)   v=${extra[$(( i - n ))]#Volume }; wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ "${v%\%}%" ;;
    *microphone)  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  esac
fi
