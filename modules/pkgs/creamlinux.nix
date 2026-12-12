{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isx86_64 {
        creamlinux = pkgs.appimageTools.wrapType2 rec {
          pname = "creamlinux";
          version = "1.8.0";

          src = pkgs.fetchurl {
            url = "https://github.com/Novattz/creamlinux-installer/releases/download/v${version}/Creamlinux_${version}_amd64.AppImage";
            hash = "sha256-Q9SV+sKaX7q4ZfH2iZZ3aPsRcReaqM6e1RhKlEZKpPE=";
          };

          extraPkgs =
            pkgs: with pkgs; [
              webkitgtk_4_1
              libsoup_3
            ];

          extraInstallCommands =
            let
              contents = pkgs.appimageTools.extract { inherit pname version src; };
            in
            ''
              install -m 444 -D ${contents}/Creamlinux.desktop -t $out/share/applications
              cp -r ${contents}/usr/share/icons $out/share
            '';

          passthru.updateScript = pkgs.nix-update-script { extraArgs = [ "--flake" ]; };
        };
      };
    };
}
