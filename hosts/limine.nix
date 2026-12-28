# Limine boot menu, black and white
{ ... }:

{
	boot.loader.limine = {
		enable = true;
		maxGenerations = 10;
		style = {
			wallpapers = [ ];
			interface = {
				branding = "nixos";
				brandingColor = "FFFFFF";
				helpHidden = true;
			};
			graphicalTerminal = {
				background = "00000000";
				foreground = "AAAAAA";
				brightForeground = "FFFFFF";
			};
		};
	};
	boot.loader.timeout = 5;
}
