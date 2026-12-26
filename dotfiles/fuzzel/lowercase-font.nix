# JetBrainsMono Nerd Font that draws capitals as lowercase letters. fuzzel has no
# lowercase option, so it uses this font (fuzzel.ini): that covers the launcher, the
# bar menus and password prompts. waybar, mako and swaylock use it too. Only the look changes,
# not the text itself.
{ runCommand, python3, nerd-fonts }:

runCommand "jetbrainsmono-lowercase" {
	nativeBuildInputs = [ (python3.withPackages (p: [ p.fonttools ])) ];
} ''
	mkdir -p $out/share/fonts/truetype
	python3 ${./lowercase-font.py} \
		${nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFont-Regular.ttf \
		$out/share/fonts/truetype/JetBrainsMonoLowercase-Regular.ttf
''
