{
  flake.homeModules.gaming =
    { pkgs, ... }:
    {
      home.packages = with pkgs.unstable; [
        faugus-launcher
        umu-launcher
        moonlight-qt
        pkgs.self.epic-games-launcher
      ];

      services.flatpak = {
        packages = [
          {
            inherit (pkgs.self.hytale) appId;
            bundle = "${pkgs.self.hytale}";
          }
          "org.prismlauncher.PrismLauncher"
          "com.heroicgameslauncher.hgl"
          "org.vinegarhq.Sober"
        ];

        overrides.settings."org.vinegarhq.Sober".Context.devices = "input";
      };
    };
}
