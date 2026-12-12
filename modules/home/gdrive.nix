{
  flake.homeModules.gdrive =
    { config, ... }:
    let
      secrets = "${config.xdg.configHome}/rclone/secrets";
    in
    {
      programs.rclone = {
        enable = true;

        remotes = {
          gdrive = {
            config = {
              type = "drive";
              scope = "drive";
            };
            secrets = {
              token = "${secrets}/gdrive-token";
              client_id = "${secrets}/gdrive-client-id";
              client_secret = "${secrets}/gdrive-client-secret";
            };
          };

          gcrypt = {
            config = {
              type = "crypt";
              remote = "gdrive:desktop";
              filename_encryption = "standard";
              directory_name_encryption = true;
            };
            secrets.password = "${secrets}/gcrypt-password";
            mounts."/" = {
              enable = true;
              options.drive-chunk-size = "32M";
              mountPoint = "${config.home.homeDirectory}/GDrive";
            };
          };
        };
      };
    };
}
