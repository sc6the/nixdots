# NixOS + niri dotfiles

Black and white, square corners, JetBrainsMono Nerd Font.

- `configuration.nix`: system, packages, services, shell prompt and aliases
- `hardware-configuration.nix`: generated for this machine, replace it on another one
- `dotfiles/`: app configs, linked into `~/.config` by `install.sh`

## Setup on a new machine

1. Clone this repo to `~/nixos`.
2. Copy that machine's own hardware config over the one here:
   `cp /etc/nixos/hardware-configuration.nix ~/nixos/`
3. In `configuration.nix`, set `boot.resumeDevice` to its swap partition.
4. Point NixOS at the repo and build:
   `sudo mv /etc/nixos /etc/nixos.bak && sudo ln -s ~/nixos /etc/nixos && sudo nixos-rebuild switch`
5. Run `./install.sh`, then log out and back in.
6. Start LibreWolf once and close it. Run `./install.sh` again, then
   `dotfiles/librewolf/apply-darkreader.sh`.

The user name `simon` is set in `configuration.nix` and `dotfiles/swaylock/config`.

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

Soloist builds expire after 90 days (the pinned 2.1.1 around 2027-03-22). To update:
`sudo nix-channel --update && rebuild`.

If something doesn't play, check `journalctl --user -u soloist` and the logs in
`~/.cache/spotify-player`. Error 429 there means Spotify's rate limit: wait a bit.

## What needs a rebuild

Run `rebuild` after changing `configuration.nix`, `dotfiles/yazi/`, the fuzzel font or the
LibreWolf theme and package. Everything else is read straight from here.

## Credits

- LibreWolf look based on [dacctal's daccfiles](https://git.symlinx.net/daccfiles)
- Cursor: Posy's Cursor by Michiel de Boer (CC BY-NC 4.0)
- Wallpapers from wallhaven: [uranus](https://wallhaven.cc/w/mlr3x1), [lain](https://wallhaven.cc/w/5yp939)
- `nix-lain.png` is a dithered black/white edit of [this NixOS wallpaper](https://wallhaven.cc/w/pkrqze) and [this Lain one](https://wallhaven.cc/w/gwp2w3)
