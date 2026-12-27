# LibreWolf with Sidebery (vertical tabs) and the monochrome theme built in.
# The look itself is in chrome/ and user.js, linked into the profile.
# themeManifest: theme/manifest.json with the palette filled in (see theme.nix).
{ lib, librewolf, zip, writeTextDir, themeManifest }:

let
	# LibreWolf never rereads a bundled theme whose id stays the same (all files in the
	# Nix store have the same date), so the id changes with the colours.
	themeId = "mono-${builtins.substring 0 12 (builtins.hashString "sha256" themeManifest)}@nixos.local";
	theme = writeTextDir "manifest.json"
		(lib.replaceStrings [ "mono-theme@nixos.local" ] [ themeId ] themeManifest);
in

(librewolf.override {
	# All come signed from Mozilla and can still be disabled in the browser
	extraPolicies.ExtensionSettings."addon@darkreader.org" = {
		installation_mode = "normal_installed";
		install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
	};
	extraPolicies.ExtensionSettings."FirefoxColor@mozilla.com" = {
		installation_mode = "normal_installed";
		install_url = "https://addons.mozilla.org/firefox/downloads/latest/firefox-color/latest.xpi";
	};
	extraPolicies.ExtensionSettings."{3c078156-979c-498b-8990-85f7987dd929}" = {
		installation_mode = "normal_installed";   # Sidebery
		install_url = "https://addons.mozilla.org/firefox/downloads/latest/sidebery/latest.xpi";
	};
	# Themes never switch on by themselves, so do it once per theme id: on the first
	# start and after the colours changed.
	# (Turning the sandbox off only affects this config file, not web pages.)
	extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
	extraPrefs = ''
		try {
			if (Services.prefs.getStringPref("nixos.monoThemeId", "") !== "${themeId}") {
				Services.obs.addObserver(async function apply(_s, topic) {
					Services.obs.removeObserver(apply, topic);
					const { AddonManager } = ChromeUtils.importESModule("resource://gre/modules/AddonManager.sys.mjs");
					const { setTimeout } = ChromeUtils.importESModule("resource://gre/modules/Timer.sys.mjs");
					// On the first start after an upgrade the theme registers a bit late: retry
					for (let i = 0; i < 20; i++) {
						const theme = await AddonManager.getAddonByID("${themeId}");
						if (theme) {
							await theme.enable();
							Services.prefs.setStringPref("nixos.monoThemeId", "${themeId}");
							break;
						}
						await new Promise(r => setTimeout(r, 500));
					}
				}, "browser-delayed-startup-finished");
			}
		} catch (e) { Components.utils.reportError(e); }
	'';
}).overrideAttrs (old: {
	# Unsigned add-ons are only accepted from the program folder, so the theme
	# goes there and signature checks stay on for everything else.
	buildCommand = old.buildCommand + ''
		mkdir -p "$out/lib/librewolf/browser/extensions"
		(cd ${theme} && ${lib.getExe zip} -qX - manifest.json) \
			> "$out/lib/librewolf/browser/extensions/${themeId}.xpi"
	'';
})
