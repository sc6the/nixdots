# NixOS + niri dotfiles

Black and white, square corners, JetBrainsMono Nerd Font.

- `flake.nix`, `flake.lock`: where packages come from, pinned to exact versions
- `theme.nix`: colours, fonts and cursor in one place (Stylix)
- `configuration.nix`: system, packages, services, shell prompt and aliases
- `hosts/`: what differs per machine (boot loader, host name, disks): `laptop` is `nixos`, `pc` is `pc`
- `dotfiles/`: app configs, linked into `~/.config` by `install.sh`

## Setup on a new machine

1. Clone this repo to `~/nixos` (`nix-shell -p git` if git is missing).
2. New machine only: copy `hosts/laptop` to `hosts/<name>`, put that machine's
   `/etc/nixos/hardware-configuration.nix` in it, and set the host name, boot loader and
   `boot.resumeDevice` (its swap partition, or delete the line) in `default.nix`. Add it to
   `flake.nix` and `git add` it.
3. Point NixOS at the repo:
   `sudo mv /etc/nixos /etc/nixos.bak && sudo ln -s ~/nixos /etc/nixos`
4. Build it by name the first time, after that `rebuild` is enough:
   `nixos-rebuild switch --elevate sudo --flake ~/nixos#<name>`
5. Run `./install.sh`, then log out and back in.
6. Start LibreWolf once and close it. Run `./install.sh` again, then
   `dotfiles/librewolf/apply-darkreader.sh`.

The user name `simon` is set in `configuration.nix` and `dotfiles/swaylock/config.in`.

## Spotify

`spotify_player` is only the remote. The sound comes from Soloist, Spotify's own
headless player, which runs as a user service and shows up as the device `nixos`.
Needs Spotify Premium and the Spotify app on a phone in the same network.

Once per machine, after the setup above:

1. Generate a key at <https://developer.spotify.com/dashboard/soloist>
   (keep it out of this repo), then save it and restart Soloist:
   `soloist setup-api-key && systemctl --user restart soloist`
2. Pair it. The firewall blocks this, so on a trusted network:
   `sudo systemctl stop firewall`, play a song on the phone and pick `nixos` in its
   device list, then `sudo systemctl start firewall`.
3. Run `spotify_player` and approve the logins in the browser (up to three).
   Press `D` and pick `nixos`.

`client_id` in `dotfiles/spotify-player/app.toml` is my own Spotify app. With another
account, [create one](https://developer.spotify.com/dashboard) with the Web API enabled
and the redirect URI `http://127.0.0.1:8989/login`, and put its client ID there.

Soloist builds expire after 90 days (2.1.1 around 2027-03-22). It comes from
nixos-unstable, so to get a newer one: `update && rebuild`.

If something doesn't play, check `journalctl --user -u soloist` and the logs in
`~/.cache/spotify-player`. Error 429 there means Spotify's rate limit: wait a bit.

## What needs a rebuild

Run `rebuild` after changing a `.nix` file, `dotfiles/yazi/`, `dotfiles/foot/colors.ini`, any
`.in` file, the fuzzel font or the LibreWolf theme and package. Everything else is read
straight from here. `git add` new files first, flakes ignore untracked ones.

Packages only change after `update` (then `rebuild`). To undo an update, restore
`flake.lock` from git and rebuild.

Most packages come from the 26.11 release. A few that need to be newer come from
nixos-unstable, see `nixpkgs.overlays` in `configuration.nix`.

To run something once without installing it: `, cowsay hi`.

## Neovim

LazyVim, in `dotfiles/nvim`. Plugins install themselves on first start and are pinned in
`lazy-lock.json`. Mason is off (its binaries do not run on NixOS): add language servers and
formatters to `environment.systemPackages`, and servers also to `lua/plugins/nixos.lua`.

## Colours

The palette in `theme.nix` covers foot, btop, yazi, mako, GTK, LibreWolf, waybar, fuzzel,
swaylock, the shell prompt, spotify-player (through foot) and the TTY. The app colour files
use names like `@red@` that are filled in on rebuild.

After changing the palette and running `rebuild`: `makoctl reload; pkill -USR2 waybar`,
reopen terminals, GTK apps and LibreWolf, and for Dark Reader run
`dotfiles/librewolf/apply-darkreader.sh` again.

## Credits

- LibreWolf look based on [dacctal's daccfiles](https://git.symlinx.net/daccfiles)
- Cursor: Posy's Cursor by Michiel de Boer (CC BY-NC 4.0)
- Wallpapers from wallhaven: [uranus](https://wallhaven.cc/w/mlr3x1), [lain](https://wallhaven.cc/w/5yp939)
- `nix-lain.png` is a dithered black/white edit of [this NixOS wallpaper](https://wallhaven.cc/w/pkrqze) and [this Lain one](https://wallhaven.cc/w/gwp2w3)
