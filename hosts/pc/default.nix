# Desktop PC (MSI B650-S, Radeon), Windows is on a second drive
{ ... }:

{
	imports = [ ./hardware-configuration.nix ../limine.nix ];

	networking.hostName = "pc";

	# Limine menu entry for the Windows drive, points at its EFI partition
	boot.loader.limine.extraEntries = ''
/Windows
protocol: efi
path: guid(118e9aba-ebcd-465b-9ff0-5577a08cce80):/EFI/Microsoft/Boot/bootmgfw.efi
	'';

	# SSH from the laptop, keys only
	services.openssh = {
		enable = true;
		settings = {
			PasswordAuthentication = false;
			KbdInteractiveAuthentication = false;
			PermitRootLogin = "no";
		};
	};
	users.users.simon.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGnvuIhddYxJIJw+9isgs0cVnH7vpGIeX0aBLnoNOyle nixos-setup" ];
}
