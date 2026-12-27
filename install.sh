#!/usr/bin/env bash
# Link the dotfiles into place. Safe to run again: existing links are refreshed,
# real files are moved to <name>.bak instead of being overwritten.
set -euo pipefail
dots=$(dirname "$(readlink -f "$0")")/dotfiles

link() {   # link <file in dotfiles/> <target>
	mkdir -p "$(dirname "$2")"
	if [ -e "$2" ] && [ ! -L "$2" ]; then
		[ ! -e "$2.bak" ] || { echo "skipped $2 ($2.bak already exists)"; return; }
		mv "$2" "$2.bak"; echo "backed up $2 to $2.bak"
	fi
	ln -sfn "$dots/$1" "$2"
}

for app in fastfetch foot fuzzel gtk-3.0 gtk-4.0 imv mako mpv nvim spotify-player swaylock waybar yazi zathura; do
	link "$app" ~/.config/"$app"
done
link niri/config.kdl ~/.config/niri/config.kdl
link btop/mono.theme ~/.config/btop/themes/mono.theme
link icons/Mono-White ~/.local/share/icons/Mono-White
link wallpapers/nix-lain.png ~/Pictures/wallpaper.jpg

# btop rewrites its own config, so only set the theme in it
btop=~/.config/btop/btop.conf
if [ -f "$btop" ]; then sed -i 's/^color_theme = .*/color_theme = "mono"/' "$btop"
else echo 'color_theme = "mono"' > "$btop"; fi

# LibreWolf's profile folder has a random name and exists after its first start
found=
for profile in ~/.config/librewolf/librewolf/*.default; do
	[ -d "$profile" ] || continue
	found=1
	link librewolf/chrome "$profile/chrome"
	link librewolf/user.js "$profile/user.js"
done
[ -n "$found" ] || echo "No LibreWolf profile yet: start it once, close it, run this again"
echo "Done"
