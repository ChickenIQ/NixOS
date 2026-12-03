{
  perSystem =
    { pkgs, ... }:
    let
      fetchCachy =
        name: hash:
        pkgs.fetchurl {
          urls = [
            "https://mirror.cachyos.org/repo/x86_64/cachyos/${name}"
            "https://archive.cachyos.org/archive/cachyos/${name}"
          ];
          inherit hash;
        };

      unpack =
        name: src: script:
        pkgs.runCommand name
          {
            nativeBuildInputs = with pkgs; [
              zstd
              kmod
            ];
          }
          ''
            mkdir pkg && tar -I zstd -xf ${src} -C pkg
            ${script}
          '';

      systemd-boot =
        unpack "systemd-boot-cachyos-signed"
          (fetchCachy "systemd-boot-cachyos-signed-262.2_1-1-x86_64.pkg.tar.zst" "sha256-VVOov5qZydkkFEFOmRT7A1YIrr8AnDea8NNnJXqt/KY=")
          "install -Dm444 pkg/usr/lib/systemd/boot/efi/systemd-bootx64.efi.signed $out";

      ca =
        unpack "cachyos-eac-ca.der"
          (fetchCachy "cachyos-eac-signing-key-1-2-any.pkg.tar.zst" "sha256-qnr47+0KwggYoPxCMiFQckI3arqzJJusQVJN3ztLxI0=")
          "install -Dm444 pkg/usr/share/cachyos-eac/cachyos-eac-ca.der $out";

      config =
        let
          values = {
            MODULES = "y";
            IP_NF_MATCH_RPFILTER = "m";
          };
        in
        {
          isSet = attr: values ? ${attr};
          isYes = attr: values.${attr} or null == "y";
          isEnabled = attr: values ? ${attr};
        };

      configfile = pkgs.writeText "linux-cachyos-eac-config" ''
        CONFIG_ARCH_MMAP_RND_BITS_MAX=32
        CONFIG_ARCH_MMAP_RND_COMPAT_BITS_MAX=16
      '';
    in
    {
      packages.linux-cachyos-eac = pkgs.lib.makeOverridable (
        _:
        pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
          pname = "linux-cachyos-eac";
          version = "7.3.5";
          pkgrel = "2";
          modDirVersion = "${finalAttrs.version}-${finalAttrs.pkgrel}-cachyos-eac";

          src = fetchCachy "linux-cachyos-eac-${finalAttrs.version}-${finalAttrs.pkgrel}-x86_64.pkg.tar.zst" "sha256-i5PoJSXsbmdX1rHY+yLGG0cJ+7YjmuqZEX6d+ZIHi/k=";

          nativeBuildInputs = with pkgs; [
            zstd
            kmod
          ];
          dontFixup = true;

          unpackPhase = "tar -I zstd -xf $src";
          installPhase = ''
            m=usr/lib/modules/${finalAttrs.modDirVersion}
            install -Dm444 $m/vmlinuz $out/bzImage
            rm $m/vmlinuz $m/pkgbase
            mkdir -p $out/lib/modules
            cp -a $m $out/lib/modules/
            depmod -b $out ${finalAttrs.modDirVersion}
          '';

          passthru = {
            inherit
              systemd-boot
              configfile
              config
              ca
              ;
            inherit (finalAttrs) modDirVersion;
            target = "bzImage";
            buildDTBs = false;
            kernelOlder = pkgs.lib.versionOlder finalAttrs.version;
            kernelAtLeast = pkgs.lib.versionAtLeast finalAttrs.version;
            features.ia32Emulation = true;
          };
        })
      ) { };
    };
}
