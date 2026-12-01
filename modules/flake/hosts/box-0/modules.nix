{ self, ... }:
{
  flake.hosts."box-0" =
    { config, lib, ... }:
    {
      home.imports = [ self.homeModules.claude-code ];
      imports = with self.nixosModules; [
        self.profiles.server
        intel
      ];

      users.users = lib.genAttrs [ config.vars.user.name "root" ] (_: {
        linger = true;
      });

      vars.user.name = "box";
      security.sudo-rs.wheelNeedsPassword = false;
    };
}
