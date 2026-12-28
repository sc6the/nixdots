# Notify when a drive was mounted, clicking the notification opens it in yazi.
# Run by udiskie for every event (event_hook in configuration.nix):
#   mount-notify <event> <mount path> <label>

[ "${1:-}" = device_mounted ] || exit 0
path=${2:-}
case "$path" in /run/media/*) ;; *) exit 0 ;; esac

# mako reads markup in the text
text="${3:-Drive} on $path"
text=${text//&/\&amp;} text=${text//</\&lt;} text=${text//>/\&gt;}

# Waits until the notification is clicked or gone
clicked=$(notify-send --app-name=usb --action=default="Open in yazi" -- "Drive mounted" "$text") || exit 0
if [ "$clicked" = default ]; then
	niri msg action spawn -- foot yazi "$path"
fi
