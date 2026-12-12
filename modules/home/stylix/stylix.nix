{
  flake.homeModules.stylix =
    { inputs, pkgs, ... }:
    {
      imports = [ inputs.stylix.homeModules.stylix ];

      stylix = {
        enable = true;

        base16Scheme = "${pkgs.base16-schemes}/share/themes/oxocarbon-dark.yaml";
        fonts.sizes.applications = 10;
        overlays.enable = false;
        image = ./wallpaper.png;
        polarity = "dark";

        icons = {
          enable = true;
          package = pkgs.kdePackages.breeze-icons;
          dark = "breeze-dark";
          light = "breeze";
        };

        cursor = {
          package = pkgs.kdePackages.breeze;
          name = "breeze_cursors";
          size = 24;
        };

        targets = {
          xresources.enable = false;
          sxiv.enable = false;
          gtk.flatpakSupport.enable = false;
        };
      };

      home = {
        pointerCursor.dotIcons.enable = false;
        packages = with pkgs; [
          nerd-fonts.jetbrains-mono
          nerd-fonts.hack
        ];
      };
    };
}
