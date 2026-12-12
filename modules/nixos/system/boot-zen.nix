{
  flake.nixosModules.boot-zen =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      boot = {
        extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
        kernelPackages = pkgs.linuxPackages_zen;
        kernelModules = [ "v4l2loopback" ];

        loader = {
          limine = {
            style.wallpapers = [ ];
            enable = true;
            secureBoot = {
              autoGenerateKeys = true;
              enable = lib.mkDefault true;
              autoEnrollKeys.enable = true;
            };
          };

          timeout = 1;
          efi.canTouchEfiVariables = true;
        };
      };

      environment.systemPackages = lib.mkIf config.boot.loader.limine.secureBoot.enable [ pkgs.sbctl ];
      persistence.directories = lib.mkIf config.boot.loader.limine.secureBoot.enable [ "/var/lib/sbctl" ];
    };
}
