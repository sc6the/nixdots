# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, fillPalette, ... }:

{
  # Shared by all machines. Boot loader, host name and disks are in hosts/
  boot.loader.efi.canTouchEfiVariables = true;

  # Clean black screen instead of scrolling boot text. Failed services still show up,
  # and everything is in `journalctl -b`
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "systemd.show_status=auto" "rd.systemd.show_status=auto" ];
  # Login screen: no 2 s wait after a wrong password (the lock screen keeps it)
  security.pam.services.login.nodelay = true;

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "de";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."simon" = {
    isNormalUser = true;
    description = "Simon";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
programs.niri.enable = true;

# Polkit agent: password prompts for GUI apps, shown as a fuzzel password box
# (square, black/white, same look as the launcher). No GTK/Qt dialog.
systemd.user.services.polkit-fuzzel = {
	description = "Polkit agent using fuzzel";
	wantedBy = [ "graphical-session.target" ];
	partOf = [ "graphical-session.target" ];
	after = [ "graphical-session.target" ];
	serviceConfig = {
		ExecStart = let
			prompt = pkgs.writeShellScript "polkit-fuzzel-prompt" ''
				# cmd-polkit sends one JSON message per line; answer password requests
				while IFS= read -r msg; do
					action=$(${pkgs.jq}/bin/jq -r '.action // empty' <<<"$msg")
					[ "$action" = "request password" ] || continue
					message=$(${pkgs.jq}/bin/jq -r '.message // "Authentication required"' <<<"$msg")
					hint=$(${pkgs.jq}/bin/jq -r '.prompt // "Password:"' <<<"$msg")
					if pw=$(${pkgs.fuzzel}/bin/fuzzel --dmenu --password --prompt-only "> " \
						--mesg "$message" --placeholder "$hint" --width 50 </dev/null) && [ -n "$pw" ]
					then ${pkgs.jq}/bin/jq -cn --arg p "$pw" '{action: "authenticate", password: $p}'
					else echo '{"action":"cancel"}'
					fi
				done
			'';
		in "${pkgs.cmd-polkit}/bin/cmd-polkit-agent --serial --command ${prompt}";
		Restart = "on-failure";
		RestartSec = 2;
	};
};

# Idle handling: lock after 5 min, screen off after 10 min, suspend after
# 15 min when on battery. Always lock before suspend/hibernate.
systemd.user.services.swayidle = {
	description = "Idle manager (lock, screen off, suspend)";
	wantedBy = [ "graphical-session.target" ];
	partOf = [ "graphical-session.target" ];
	after = [ "graphical-session.target" ];
	serviceConfig = {
		ExecStart = let
			lock = "${pkgs.swaylock}/bin/swaylock -f";
			niri = "${pkgs.niri}/bin/niri";
			suspendOnBattery = pkgs.writeShellScript "suspend-on-battery" ''
				# ACAD/online is 0 on battery, and missing on the PC
				[ "$(${pkgs.coreutils}/bin/cat /sys/class/power_supply/ACAD/online 2>/dev/null)" != 0 ] || ${pkgs.systemd}/bin/systemctl suspend
			'';
		in lib.concatStringsSep " " [
			"${pkgs.swayidle}/bin/swayidle -w"
			"timeout 300 '${lock}'"
			"timeout 600 '${niri} msg action power-off-monitors'"
			"timeout 900 '${suspendOnBattery}'"
			"before-sleep '${lock}'"
			"lock '${lock}'"
		];
		Restart = "on-failure";
		RestartSec = 2;
	};
};

# Mount USB sticks and external drives when plugged in, under /run/media/<user>/<label>
# (`g u` in yazi). Run `udiskie-umount -a` before unplugging.
services.udisks2.enable = true;
systemd.user.services.udiskie = {
	description = "Automount external drives";
	wantedBy = [ "graphical-session.target" ];
	partOf = [ "graphical-session.target" ];
	after = [ "graphical-session.target" ];
	serviceConfig = {
		ExecStart = let
			# Notification for mounted drives, a click opens yazi there
			mountNotify = pkgs.writeShellApplication {
				name = "mount-notify";
				runtimeInputs = with pkgs; [ libnotify niri ];
				text = builtins.readFile ./dotfiles/mako/mount-notify.sh;
			};
			settings = (pkgs.formats.yaml { }).generate "udiskie.yml" {
				program_options = {
					automount = true; notify = true; tray = false;
					event_hook = "${lib.getExe mountNotify} {event} {mount_path} {id_label}";
				};
				# Replaced by mount-notify and usb-notify, udiskie only reports errors
				notifications = { device_mounted = false; device_added = false; device_removed = false; };
				# Ventoy's small boot partition, nothing to see there
				device_config = [ { id_label = "VTOYEFI"; ignore = true; } ];
			};
		in "${pkgs.udiskie}/bin/udiskie --config ${settings}";
		Restart = "on-failure";
		RestartSec = 2;
	};
};

# Notification when any USB device is plugged in or unplugged. Mounted drives get
# a clickable one from udiskie above (mount-notify).
systemd.user.services.usb-notify = {
	description = "USB device notifications";
	wantedBy = [ "graphical-session.target" ];
	partOf = [ "graphical-session.target" ];
	after = [ "graphical-session.target" ];
	serviceConfig = {
		ExecStart = lib.getExe (pkgs.writeShellApplication {
			name = "usb-notify";
			runtimeInputs = with pkgs; [ systemd coreutils findutils gnugrep libnotify ];
			text = builtins.readFile ./dotfiles/mako/usb-notify.sh;
		});
		Restart = "on-failure";
		RestartSec = 2;
	};
};

# Apps taken from nixos-unstable because they need to be newer than the release has.
# Add a name to the list to do the same for another one.
nixpkgs.overlays = [ (final: prev: {
	inherit (import inputs.nixpkgs-unstable {
		inherit (prev.stdenv.hostPlatform) system;
		config.allowUnfree = true;
	})
		claude-code
		soloist;   # builds stop working 90 days after they were made
}) ];

# comma: run any program once without installing it, e.g. `, cowsay hi`.
# Unknown commands also tell you which package has them.
programs.nix-index-database.comma.enable = true;
# The small database only knows programs, which is all that needs
programs.nix-index.package =
	inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-small-db;

# Spotify's own headless player. spotify-player only controls it: its built-in
# playback is refused by Spotify ("audio key error").
systemd.user.services.soloist = {
	description = "Spotify Soloist (playback for spotify-player)";
	wantedBy = [ "graphical-session.target" ];
	partOf = [ "graphical-session.target" ];
	after = [ "graphical-session.target" "pipewire.service" ];
	startLimitIntervalSec = 120;
	startLimitBurst = 5;
	serviceConfig = {
		ExecStart = "${pkgs.soloist}/bin/soloist --device-name nixos --initial-volume 70";
		Restart = "on-failure";
		RestartSec = 5;
		RestartPreventExitStatus = 10;   # 10 = build expired
	};
};

# Minimal one-line bash prompt:  ~/nixos/dotfiles ›
# Parent folders dark grey, current folder bold white, white arrow (muted red after a
# failed command). Over SSH user@host is shown too. "#" instead of the arrow for root.
programs.bash.promptInit = let
	# "r;g;b" of a palette colour from theme.nix
	rgb = base: lib.concatMapStringsSep ";" (x: config.lib.stylix.colors."${base}-rgb-${x}") [ "r" "g" "b" ];
in ''
	if [ "$TERM" != "dumb" ]; then
		__prompt() {
			local s=$?
			local dim='\[\e[0;38;2;${rgb "base03"}m\]' white='\[\e[1;38;2;${rgb "base07"}m\]'
			local red='\[\e[1;38;2;${rgb "base08"}m\]' reset='\[\e[0m\]' title='\[\e]0;\u@\h: \w\a\]'
			local mark=$'\u203a' host= arrow="$white" p=$PWD
			case $p in "$HOME"|"$HOME"/*) p="~''${p#"$HOME"}" ;; esac
			__dir=''${p##*/} __parent=''${p%/*}/
			[ "$p" = "~" ] && __parent=
			[ -n "$SSH_CONNECTION" ] && host='\u@\h '
			[ "$EUID" -eq 0 ] && mark='#'
			[ "$s" -ne 0 ] && arrow="$red"
			# The folder variables are expanded when shown, so odd names can't run code
			PS1="$title\n$dim$host\$__parent$white\$__dir''${__dir:+ }$arrow$mark$reset "
			[ -n "$__dir" ] || PS1="$title\n$dim$host$white/ $arrow$mark$reset "
		}
		PROMPT_COMMAND="__prompt''${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
	fi
'';

# Cursor (set in theme.nix)
environment.sessionVariables = {
	XCURSOR_THEME = config.stylix.cursor.name;
	XCURSOR_SIZE = toString config.stylix.cursor.size;
	# nmtui (newt) in black/white instead of blue/red
	NEWT_COLORS = lib.concatStringsSep ";" [
		"root=white,black" "border=white,black" "window=white,black" "shadow=black,black"
		"title=white,black" "button=black,white" "actbutton=black,white"
		"compactbutton=white,black" "checkbox=white,black" "actcheckbox=black,white"
		"entry=white,black" "disentry=gray,black" "label=white,black"
		"listbox=white,black" "actlistbox=black,white" "sellistbox=white,black"
		"actsellistbox=black,white" "textbox=white,black" "acttextbox=black,white"
		"emptyscale=,black" "fullscale=,white" "helpline=white,black" "roottext=white,black"
	];
};

# Search tool colours. Not in sessionVariables: those also go through PAM, where "#" starts a comment
environment.variables = {
	# fzf (also inside yazi) in the palette from theme.nix, square borders
	FZF_DEFAULT_OPTS = with config.lib.stylix.colors; lib.concatStringsSep " " [
		"--border=sharp --prompt='> ' --pointer='>' --marker='+'"
		"--color=fg:#${base05},bg:#${base00},hl:#${base07}:bold:underline"
		"--color=fg+:#${base07}:bold,bg+:#${base02},hl+:#${base07}:bold:underline,gutter:#${base00}"
		"--color=border:#${base03},info:#${base03},header:#${base03},separator:#${base03},scrollbar:#${base03}"
		"--color=prompt:#${base07},pointer:#${base07},marker:#${base07},spinner:#${base05},query:#${base07}"
	];
	# grep and ripgrep: bold underlined matches, grey file names and line numbers
	GREP_COLORS = "mt=1;4;97:fn=37:ln=90:bn=90:se=90";
	RIPGREP_CONFIG_PATH = pkgs.writeText "ripgreprc" ''
		--colors=match:none
		--colors=match:fg:15
		--colors=match:style:bold
		--colors=match:style:underline
		--colors=path:none
		--colors=path:fg:7
		--colors=line:none
		--colors=line:fg:8
		--colors=column:none
		--colors=column:fg:8
	'';
};

# ls colours in greyscale: bold white folders, italic links, bright executables,
# grey archives/media, struck-through broken links
programs.bash.enableLsColors = false;
programs.bash.interactiveShellInit = ''
	export LS_COLORS='rs=0:di=1;97:ln=3;37:mh=0:pi=37:so=37:do=37:bd=37:cd=37:or=9;90:mi=9;90:su=7;97:sg=7;97:ca=0:tw=1;97:ow=1;97:st=1;97:ex=1;37:*.tar=90:*.tgz=90:*.zip=90:*.gz=90:*.xz=90:*.zst=90:*.7z=90:*.rar=90:*.jpg=90:*.jpeg=90:*.png=90:*.gif=90:*.webp=90:*.svg=90:*.mp4=90:*.mkv=90:*.webm=90:*.mp3=90:*.flac=90:*.ogg=90:*.pdf=90:*.readline-colored-completion-prefix=90'
	# Tab completion uses the ls colours too, the part already typed is grey
	bind 'set colored-stats on' 2>/dev/null
	bind 'set colored-completion-prefix on' 2>/dev/null
'';

# Ctrl+R: search history with fzf (also Ctrl+T: files, Alt+C: cd)
programs.fzf.keybindings = true;
# z <part of a name>: jump to a folder you've been in, zi: pick one with fzf
programs.zoxide.enable = true;

# Shell shortcuts
environment.shellAliases = {
	rebuild  = "nixos-rebuild switch --elevate sudo --flake ~/nixos";
	reload   = "rebuild";
	update   = "nix flake update --flake ~/nixos";   # then rebuild
	ff       = "fastfetch";
	neofetch = "fastfetch";
	localsend = "jocalsend";
	c        = "clear";
	grep     = "grep --color=auto";
};
# LocalSend protocol port for jocalsend (TUI), so other devices can find and send to you
networking.firewall.allowedTCPPorts = [ 53317 ];
networking.firewall.allowedUDPPorts = [ 53317 ];
programs.neovim = {
	enable = true;
	defaultEditor = true;
	# LazyVim, set up in dotfiles/nvim. Setting `configure` here would make nvim ignore it.
};
programs.yazi = {
	enable = true;
	# The NixOS wrapper points yazi at a config dir in the Nix store, so
	# ~/.config/yazi is ignored. Feed the theme in here instead (needs a rebuild).
	settings.theme = builtins.fromTOML (fillPalette ./dotfiles/yazi/theme.toml);
	settings.keymap = builtins.fromTOML (builtins.readFile ./dotfiles/yazi/keymap.toml);
	# Square popup borders: yazi hardcodes rounded corners, so patch them out.
	# (yazi is then compiled locally instead of coming from the binary cache.)
	package = pkgs.yazi.override {
		yazi-unwrapped = pkgs.yazi-unwrapped.overrideAttrs (old: {
			postPatch = (old.postPatch or "") + ''
				grep -rl 'BorderType::Rounded' --include='*.rs' . \
					| xargs sed -i 's/BorderType::Rounded/BorderType::Plain/g'
			'';
		});
	};
};
security.pam.services.swaylock = {};

environment.systemPackages = with pkgs; [
	config.stylix.cursor.package
	foot
	fuzzel
	waybar
	mako
	swaylock
	swaybg
	xwayland-satellite
	wl-clipboard
	brightnessctl
	(callPackage ./dotfiles/librewolf/package.nix {
		themeManifest = fillPalette ./dotfiles/librewolf/theme/manifest.json;
	})   # LibreWolf + Sidebery + mono theme
	fastfetch
	libnotify   # notify-send
	udiskie   # automount (user service above), udiskie-umount
	# LocalSend in the terminal (TUI), patched so newer LocalSend versions find and accept it
	(jocalsend.overrideAttrs (old: {
		patches = (old.patches or [ ]) ++ [ ./dotfiles/jocalsend/localsend-compat.patch ];
	}))
	btop
	spotify-player   # Spotify remote in the terminal, run: spotify_player
	soloist   # plays the music for spotify-player (user service above)
	playerctl   # media keys (bound in niri)

	# yazi preview/search helpers (only run on demand)
	ffmpegthumbnailer
	poppler-utils
	fd
	ripgrep
	fzf
	zoxide
	_7zz
	jq
	resvg
	imagemagick
	mpv
	imv
	zathura
	git
	gh   # GitHub CLI, also handles git logins
	claude-code

	# neovim (LazyVim): Mason is off, so its tools come from here
	gcc           # compiles treesitter parsers
	tree-sitter
	lua-language-server
	nil           # Nix language server
	stylua
	shfmt
	lazygit
];

fonts.packages = with pkgs; [
	(callPackage ./dotfiles/fuzzel/lowercase-font.nix { })   # for fuzzel, waybar, mako, swaylock
];

# Login screen: ly (terminal greeter) with monochrome matrix rain
services.displayManager.ly = {
	enable = true;
	x11Support = false;   # Wayland only, keeps it lighter
	settings = {
		animation = "matrix";
		cmatrix_fg = "0x00808080";        # grey trails
		cmatrix_head_col = "0x01FFFFFF";  # bold white heads

		fg = "0x00FFFFFF";
		bg = "0x00000000";
		border_fg = "0x00FFFFFF";
		error_fg = "0x01FFFFFF";
		blank_box = true;     # solid black box so rain doesn't run through it
		hide_borders = false; # keep the white outline

		default_input = "password";   # cursor starts in the password field
		save_file_dir = "/var/lib/ly"; # remember last user + session
		asterisk = "0x2022";          # bullet points instead of *
		shell = false;                # hide the "shell" session entry

		# minimal corners: only the shutdown/reboot hints
		corner_top_left = "shutdown,restart";
		corner_top_right = "";
		corner_bottom_left = "";
		corner_bottom_right = "";
	};
};
services.displayManager.defaultSession = "niri";
systemd.tmpfiles.rules = [ "d /var/lib/ly 0755 root root -" ];

# GTK apps read their UI font from dconf, not fontconfig
programs.dconf.enable = true;
programs.dconf.profiles.user.databases = [{
	settings."org/gnome/desktop/interface" = with config.stylix; {
		font-name = "${fonts.sansSerif.name} ${toString fonts.sizes.applications}";
		document-font-name = "${fonts.serif.name} ${toString fonts.sizes.applications}";
		monospace-font-name = "${fonts.monospace.name} ${toString fonts.sizes.applications}";
		cursor-theme = cursor.name;
		cursor-size = lib.gvariant.mkInt32 cursor.size;
		# Dark mode for GTK4/libadwaita apps, Adwaita-dark for GTK3,
		# and LibreWolf/websites that respect prefers-color-scheme
		color-scheme = "prefer-dark";
		gtk-theme = "Adwaita-dark";
	};
}];

# Compressed swap in RAM; higher priority than disk swap, so disk swap
# is only touched under heavy pressure or for hibernation
zramSwap.enable = true;

services.fstrim.enable = true;
services.fwupd.enable = true;

# Nix housekeeping
nix.settings = {
	experimental-features = [ "nix-command" "flakes" ];
};
# Merge duplicate files in the store on a schedule, not during every build
nix.optimise = {
	automatic = true;
	dates = [ "weekly" ];
};
nix.gc = {
	automatic = true;
	dates = "weekly";
	options = "--delete-older-than 14d";
};


  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}
