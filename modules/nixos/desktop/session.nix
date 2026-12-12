{
  flake.nixosModules.session =
    { config, inputs', ... }:
    {
      xdg.portal.extraPortals = [ inputs'.luciole.packages.default ];
      environment.variables.NIXOS_OZONE_WL = 1;
      time.timeZone = config.vars.timeZone;

      services = {
        displayManager.noctalia-greeter.enable = true;
        gnome.gnome-keyring.enable = true;
        speechd.enable = false;
        gvfs.enable = true;
        scx-loader = {
          enable = true;
          config.default_sched = "scx_lavd";
        };
      };

      programs = {
        noctalia.enable = true;
        umbriel.enable = true;
      };
    };
}
