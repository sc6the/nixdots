# Laptop (HP)
{ ... }:

{
	imports = [ ./hardware-configuration.nix ../limine.nix ];

	networking.hostName = "nixos";

	# Hibernation: resume from the disk swap partition
	boot.resumeDevice = "/dev/disk/by-uuid/9202d639-eecc-46a9-9f2f-2ec655708daf";
}
