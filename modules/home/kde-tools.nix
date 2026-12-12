{
  flake.homeModules.kde-tools =
    { pkgs, ... }:
    {
      home.packages = with pkgs.kdePackages; [
        kimageformats
        pkgs.qview
        kate
      ];

      xdg = {
        mimeApps = {
          defaultApplicationPackages = [ pkgs.qview ];
          defaultApplications."text/plain" = [ "org.kde.kate.desktop" ];
        };

        desktopEntries."org.kde.kwrite" = {
          noDisplay = true;
          name = "KWrite";
        };
      };
    };
}
