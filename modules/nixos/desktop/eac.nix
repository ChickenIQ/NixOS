{ inputs, ... }:
{
  flake.nixosModules.eac =
    {
      extendModules,
      config,
      pkgs,
      lib,
      ...
    }:
    let
      cachy = inputs.nix-cachyos-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      eac = (extendModules { modules = [ eacModule ]; }).config;
      sys = eac.system.build.toplevel;
      label = "CachyOS EAC";

      install = pkgs.writeShellApplication {
        name = "eac-install";

        runtimeInputs = with pkgs; [
          util-linux
          efibootmgr
          coreutils
          gnugrep
        ];

        text = ''
          cd ${config.boot.loader.efi.efiSysMountPoint}
          install -Dm644 ${cachy.systemd-boot-cachyos-signed}/systemd-bootx64.efi EFI/cachyos-eac/systemd-bootx64.efi
          install -m644 ${sys}/kernel EFI/cachyos-eac/vmlinuz
          install -m644 ${sys}/initrd EFI/cachyos-eac/initrd

          install -Dm644 ${pkgs.writeText "cachyos-eac.conf" ''
            title   NixOS (EAC)
            linux   /EFI/cachyos-eac/vmlinuz
            initrd  /EFI/cachyos-eac/initrd
            options init=${sys}/init ${toString eac.boot.kernelParams}
          ''} loader/entries/cachyos-eac.conf

          install -Dm644 ${pkgs.writeText "loader.conf" ''
            default cachyos-eac.conf
            timeout 0
          ''} loader/loader.conf

          ${lib.optionalString config.boot.loader.efi.canTouchEfiVariables ''
            if ! efibootmgr | grep -qE '^Boot[0-9A-F]{4}[* ] ${label}'; then
              read -r disk part < <(lsblk -no PKNAME,PARTN "$(findmnt -no SOURCE .)")
              efibootmgr --quiet --create-only --disk "/dev/$disk" --part "$part" \
                --label '${label}' --loader '\EFI\cachyos-eac\systemd-bootx64.efi'
            fi
          ''}
        '';
      };

      eacModule = {
        eac.isEacSystem = true;

        boot = {
          kernelPackages = lib.mkForce cachy.linuxPackages-cachyos-eac;
          extraModulePackages = lib.mkForce [ ];
          kernelModules = lib.mkForce [ ];
          kernelParams = [
            "sysctl.kernel.kexec_load_disabled=1"
            "module.sig_enforce=1"
            "iommu.passthrough=0"
            "lockdown=integrity"
            "intel_iommu=on"
          ];
        };

        security.lsm = lib.mkForce [
          "integrity"
          "landlock"
          "lockdown"
          "yama"
          "bpf"
        ];

        persistence.directories = [
          "/var/lib/easyanticheat_eos"
          "/usr/local/bin"
        ];

        systemd = {
          tmpfiles.rules = [ "d /usr/lib/systemd/system/sockets.target.d 0755 root root -" ];

          sockets.easyanticheat_eos = {
            socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
            wantedBy = [ "sockets.target" ];
          };

          services.easyanticheat_eos = {
            startLimitIntervalSec = 10;
            startLimitBurst = 20;
            environment = {
              inherit (config.environment.sessionVariables) NIX_LD NIX_LD_LIBRARY_PATH;
              EAC_MODE_SERVICE = "1";
            };

            serviceConfig = {
              ExecStart = "/usr/local/bin/easyanticheat_eos";
              TimeoutStartSec = 10;
              NonBlocking = true;
              Type = "notify";
            };
          };
        };
      };
    in
    {
      options.eac.isEacSystem = lib.mkOption {
        type = lib.types.bool;
        default = false;
        internal = true;
      };

      config = {
        boot.loader.limine.extraInstallCommands = lib.mkIf (!config.eac.isEacSystem) (lib.getExe install);

        environment.systemPackages = [
          (pkgs.writeShellApplication {
            runtimeInputs = [ pkgs.sbctl ];
            name = "eac-enroll";
            text = ''
              install -Dm644 ${cachy.cachyos-eac-signing-key}/cachyos-eac-ca.der /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
              sbctl enroll-keys --append --partial db --custom --ignore-immutable
            '';
          })

          (pkgs.writeShellApplication {
            name = "eac-reboot";
            runtimeInputs = with pkgs; [
              efibootmgr
              systemd
              gawk
            ];
            text = ''
              entry="$(efibootmgr | awk '/${label}/ { print substr($1, 5, 4); exit }')"

              if [[ -z "$entry" ]]; then
                echo "${label} entry not found" >&2
                exit 1
              fi

              efibootmgr --bootnext "$entry"
              systemctl reboot
            '';
          })
        ];
      };
    };
}
