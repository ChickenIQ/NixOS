{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isx86_64 {
        epic-games-launcher = pkgs.appimageTools.wrapType2 rec {
          profile = "export EGL_DISABLE_SELF_UPDATE=1";
          pname = "epic-games-launcher";
          version = "0.126.0+gcd2ec5e";
          dieWithParent = false;
          extraPkgs = pkgs: [
            pkgs.python3
            pkgs.gnutls
          ];

          src = pkgs.fetchurl {
            url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/${lib.escapeURL version}/Linux/EpicGamesLauncher-x86_64.AppImage";
            hash = "sha256-ttsuZSn6iutQbRs+Ft7i7ieyjxl4edQMJc7bl06XSnk=";
          };

          extraInstallCommands =
            let
              contents = pkgs.appimageTools.extract { inherit pname version src; };
            in
            ''
              install -m 444 -D ${contents}/${pname}.desktop -t $out/share/applications
              substituteInPlace $out/share/applications/${pname}.desktop \
                --replace-fail 'Exec=EpicGamesLauncher' 'Exec=${pname}'
              cp -r ${contents}/usr/share/icons $out/share
            '';
        };
      };
    };
}
