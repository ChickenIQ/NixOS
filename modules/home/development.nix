{
  flake.homeModules.development =
    { config, pkgs, ... }:
    {
      programs = {
        git = {
          enable = true;
          settings = {
            user = {
              name = "ChickenIQ";
              email = "emibenzar@gmail.com";
            };
            pull.rebase = true;
            init.defaultBranch = "main";
            url."git@github.com:".pushInsteadOf = "https://github.com/";
          };
        };

        go = {
          enable = true;
          package = pkgs.unstable.go;
          env.GOPATH = "${config.xdg.dataHome}/go";
        };
      };

      home.packages = with pkgs.unstable; [
        # General
        gh
        gcc
        sops
        gnumake

        # Nix
        nixd
        nixfmt

        # Go
        gopls
        delve

        # Rust
        rustup

        # Python
        python3
      ];
    };
}
