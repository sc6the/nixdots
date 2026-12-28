# One place for colours, fonts and cursor (Stylix). Change them here, then `rebuild`.
#
# Stylix's own app themes are off, they would replace the hand-made ones. Instead the
# palette is filled into the files in dotfiles/ that use @red@, @grey@, ... :
#   foot, mako, GTK, waybar, fuzzel -> /etc/stylix/..., loaded by the app's own config in dotfiles/
#   btop, LibreWolf, swaylock -> /etc/stylix/..., the files in dotfiles/ are links to it
#   yazi, LibreWolf theme -> read directly in configuration.nix
{ config, lib, pkgs, ... }:

let
  c = config.lib.stylix.colors;

  palette = {
    black  = c.base00;
    darker = c.base01;
    dark   = c.base02;
    grey   = c.base03;
    light  = c.base05;
    white  = c.base07;

    red     = c.base08;  bright-red     = c.base12;
    green   = c.base0B;  bright-green   = c.base14;
    yellow  = c.base0A;  bright-yellow  = c.base13;
    blue    = c.base0D;  bright-blue    = c.base16;
    magenta = c.base0E;  bright-magenta = c.base17;
    cyan    = c.base0C;  bright-cyan    = c.base15;
  };

  fill = file: lib.replaceStrings
    (map (name: "@${name}@") (lib.attrNames palette))
    (lib.attrValues palette)
    (builtins.readFile file);

  nerdFont = name: { package = pkgs.nerd-fonts.jetbrains-mono; inherit name; };
in
{
  # Lets configuration.nix use the same function for yazi
  _module.args.fillPalette = fill;

  stylix = {
    enable = true;
    autoEnable = false;
    polarity = "dark";

    # Mono base with muted accents (base24: base12-17 are the bright colours)
    base16Scheme = {
      system = "base24";
      name = "Mono";
      author = "simon";
      variant = "dark";
      palette = {
        base00 = "000000";  # background
        base01 = "111111";
        base02 = "222222";
        base03 = "555555";  # grey
        base04 = "888888";
        base05 = "bbbbbb";  # light grey
        base06 = "dddddd";
        base07 = "ffffff";  # text
        base08 = "b56c6c";  # red
        base09 = "b58a6c";  # orange
        base0A = "b8a978";  # yellow
        base0B = "7f9f7f";  # green
        base0C = "7aa3a3";  # cyan
        base0D = "7c8fa6";  # blue
        base0E = "9c86a8";  # magenta
        base0F = "8f7a66";  # brown
        base10 = "000000";
        base11 = "000000";
        base12 = "d18a8a";  # bright red
        base13 = "d4c79a";  # bright yellow
        base14 = "a3bfa3";  # bright green
        base15 = "9cc2c2";  # bright cyan
        base16 = "9fb0c4";  # bright blue
        base17 = "bba7c6";  # bright magenta
      };
    };

    fonts = {
      # Nerd Font for every category (emoji still fall back to Noto Color Emoji)
      sansSerif = nerdFont "JetBrainsMono Nerd Font";
      serif     = nerdFont "JetBrainsMono Nerd Font";
      monospace = nerdFont "JetBrainsMono Nerd Font Mono";
      sizes.applications = 11;
    };

    # niri also sets the cursor, see config.kdl
    cursor = {
      package = pkgs.bibata-cursors;   # black with white outline, the older sharp-edged shape
      name = "Bibata-Original-Classic";
      size = 24;
    };

    targets.fontconfig.enable = true;
    targets.font-packages.enable = true;
  };

  # TTY + ly. Not Stylix's console target: that one has no separate bright colours.
  console.colors = with palette; [
    black red green yellow blue magenta cyan light
    grey bright-red bright-green bright-yellow bright-blue bright-magenta bright-cyan white
  ];

  environment.etc = lib.mapAttrs' (name: file: lib.nameValuePair "stylix/${name}" { text = fill file; }) {
    "foot.ini"   = ./dotfiles/foot/colors.ini;
    "mono.theme" = ./dotfiles/btop/mono.theme.in;
    "mako"       = ./dotfiles/mako/colors.in;
    "gtk3.css"   = ./dotfiles/gtk-3.0/colors.css.in;
    "gtk4.css"   = ./dotfiles/gtk-4.0/colors.css.in;
    "waybar.css" = ./dotfiles/waybar/colors.css.in;
    "fuzzel.ini" = ./dotfiles/fuzzel/colors.ini.in;
    "swaylock"   = ./dotfiles/swaylock/config.in;
    "librewolf/userContent.css" = ./dotfiles/librewolf/chrome/userContent.css.in;
    "librewolf/user.js"         = ./dotfiles/librewolf/user.js.in;
    "librewolf/darkreader.json" = ./dotfiles/librewolf/darkreader.json.in;
  };
}
