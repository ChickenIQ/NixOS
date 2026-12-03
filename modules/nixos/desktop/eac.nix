{
  flake.nixosModules.eac =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kernel = pkgs.self.linux-cachyos-eac;
      esp = config.boot.loader.efi.efiSysMountPoint;
      dir = "${esp}/EFI/cachyos-eac";
      label = "CachyOS EAC";

      install = pkgs.writeShellScript "eac-install" ''
        set -euo pipefail
        PATH=${
          lib.makeBinPath (
            with pkgs;
            [
              coreutils
              util-linux
              efibootmgr
              gnused
              gnugrep
            ]
          )
        }:$PATH
        sys=$(readlink -f "$1/specialisation/eac")

        mkdir -p ${dir}/loader/entries
        install -m644 ${kernel.systemd-boot} ${dir}/systemd-bootx64.efi.new
        mv -f ${dir}/systemd-bootx64.efi.new ${dir}/systemd-bootx64.efi
        install -m644 $sys/kernel ${dir}/vmlinuz
        install -m644 $sys/initrd ${dir}/initrd

        mkdir -p ${esp}/loader/entries
        printf 'title   NixOS (EAC)\nlinux   /EFI/cachyos-eac/vmlinuz\ninitrd  /EFI/cachyos-eac/initrd\noptions init=%s/init %s\n' \
          "$sys" "$(cat $sys/kernel-params)" > ${esp}/loader/entries/cachyos-eac.conf
        printf 'default cachyos-eac.conf\ntimeout 0\n' > ${esp}/loader/loader.conf

        if ! efibootmgr | grep '\* ${label}' >/dev/null; then
          dev=$(findmnt -no SOURCE ${esp})
          efibootmgr --quiet --create-only \
            --disk "/dev/$(lsblk -no PKNAME "$dev")" \
            --part "$(cat /sys/class/block/$(basename "$dev")/partition)" \
            --label '${label}' --loader '\EFI\cachyos-eac\systemd-bootx64.efi'
        fi
      '';
    in
    {
      specialisation.eac.configuration = {
        system.nixos.tags = [ "eac" ];
        boot.kernelPackages = lib.mkForce (pkgs.linuxPackagesFor kernel);
        boot.extraModulePackages = lib.mkForce [ ];
        boot.kernelModules = lib.mkForce [ ];
        boot.initrd.allowMissingModules = true;
        boot.kernelParams = [
          "lockdown=integrity"
          "iommu.passthrough=0"
          "intel_iommu=on"
          "module.sig_enforce=1"
          "sysctl.kernel.kexec_load_disabled=1"
        ];
        security.lsm = lib.mkForce [
          "landlock"
          "lockdown"
          "yama"
          "integrity"
          "bpf"
        ];
        
        persistence.directories =
          map
            (directory: {
              inherit directory;
              inInitrd = true;
            })
            [
              "/usr/lib/systemd/system"
              "/usr/local/bin"
              "/var/lib/easyanticheat_eos"
            ];
      };

      boot.loader.limine.extraInstallCommands = ''
        ${install} /nix/var/nix/profiles/system
      '';

      environment.systemPackages = [
        (pkgs.writeShellScriptBin "eac-enroll" ''
          set -eu
          install -Dm644 ${kernel.ca} /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
          exec ${pkgs.sbctl}/bin/sbctl enroll-keys --append --partial db --custom --ignore-immutable
        '')

        (pkgs.writeShellScriptBin "eac-reboot" ''
          set -eu
          n=$(${pkgs.efibootmgr}/bin/efibootmgr | sed -n 's/^Boot\([0-9A-F]\{4\}\)\* ${label}.*/\1/p')
          [ -n "$n" ] || { echo "no '${label}' firmware entry" >&2; exit 1; }
          ${pkgs.efibootmgr}/bin/efibootmgr --quiet --bootnext "$n" && systemctl reboot
        '')
      ];
    };
}
