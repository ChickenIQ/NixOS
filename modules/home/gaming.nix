{
  flake.homeModules.gaming =
    { pkgs, ... }:
    {
      home.packages = with pkgs.unstable; [
        pkgs.self.epic-games-launcher
        faugus-launcher
        umu-launcher
        moonlight-qt
      ];

      services.flatpak = {
        packages = [
          {
            inherit (pkgs.self.hytale) appId;
            bundle = "${pkgs.self.hytale}";
          }
          "org.prismlauncher.PrismLauncher"
          "org.vinegarhq.Sober"
        ];

        overrides.settings."org.vinegarhq.Sober".Context.devices = "input";
      };
    };
}
