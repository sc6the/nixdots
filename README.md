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

## What needs a rebuild

Run `rebuild` after changing `configuration.nix`, `dotfiles/yazi/` or the
LibreWolf theme and package. Everything else is read straight from here.

## Credits

- LibreWolf look based on [dacctal's daccfiles](https://git.symlinx.net/daccfiles)
- Cursor: Posy's Cursor by Michiel de Boer (CC BY-NC 4.0)
- Wallpapers from wallhaven: [uranus](https://wallhaven.cc/w/mlr3x1), [lain](https://wallhaven.cc/w/5yp939)
- `nix-lain.png` is a dithered black/white edit of [this NixOS wallpaper](https://wallhaven.cc/w/pkrqze) and [this Lain one](https://wallhaven.cc/w/gwp2w3)
