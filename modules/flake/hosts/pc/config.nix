{
  flake.hosts."pc" = {
    home.imports = [
      {
        programs.umbriel.settings.output = {
          "HDMI-A-2".enabled = false;
          "DP-2".vrr = "always";
        };
      }
    ];
  };
}
