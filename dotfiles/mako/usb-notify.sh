# Notify when a USB device is plugged in or unplugged (user service in configuration.nix).
# Reads the events from `udevadm monitor`: one line per property, a blank line ends each event.

# Is a partition of the USB device at this /sys path mounted within 10 seconds?
wait_mounted() {
	local i dev
	for ((i = 0; i < 20; i++)); do
		sleep 0.5
		while IFS= read -r dev; do
			if grep -qF " $(cat "$dev" 2>/dev/null || echo none) " /proc/self/mountinfo; then return 0; fi
		done < <(find "$1" -path '*/block/*' -name dev 2>/dev/null)
	done
	return 1
}

show() {
	[ "${p[DEVTYPE]:-}" = usb_device ] || return 0
	case "${p[TYPE]:-}" in 9/*) return 0 ;; esac   # hubs

	local title vendor model name
	case "${p[ACTION]:-}" in
		add)    title="USB connected" ;;
		remove) title="USB disconnected" ;;
		*)      return 0 ;;
	esac

	vendor=${p[ID_VENDOR]:-} model=${p[ID_MODEL]:-}
	vendor=${vendor//_/ } model=${model//_/ }
	# Many devices repeat the vendor in the model name
	case "${model,,}" in "${vendor,,}"*) name=$model ;; *) name="$vendor $model" ;; esac
	[ -n "${name// /}" ] || name="Unknown device"
	# mako reads markup in the text
	name=${name//&/\&amp;} name=${name//</\&lt;} name=${name//>/\&gt;}

	# Drives get their own, clickable notification once mounted (mount-notify.sh),
	# so only say something here if that doesn't happen within 10 seconds
	if [ "${p[ACTION]}" = add ] && [[ "${p[ID_USB_INTERFACES]:-}" == *:08* ]]; then
		(wait_mounted "/sys${p[DEVPATH]:-}" || notify-send --app-name=usb -- "$title" "$name" || true) &
		return 0
	fi

	notify-send --app-name=usb -- "$title" "$name" || true
}

declare -A p=()
while IFS= read -r line; do
	case "$line" in
		"")  show; p=() ;;
		*=*) p[${line%%=*}]=${line#*=} ;;
	esac
done < <(stdbuf -oL udevadm monitor --udev --property --subsystem-match=usb/usb_device)

# Only reached if udevadm stops: let systemd restart the service
exit 1
