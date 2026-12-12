{
  flake.nixosModules.boot-cachy =
    {
      inputs,
      pkgs,
      lib,
      ...
    }:
    {
      imports = with inputs.nix-cachyos-kernel.nixosModules; [
        cachyos-eac
        epic-eac
      ];

      nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
      systemd.package = lib.mkForce pkgs.systemd;
      services.epic-eac.enable = true;
      cachyos-eac.enable = true;

      boot.loader = {
        timeout = 1;
        efi.canTouchEfiVariables = true;
        systemd-boot.extraFiles =
          let
            signed = "${pkgs.cachyosKernels.systemd-boot-cachyos-signed}/systemd-bootx64.efi";
          in
          {
            "EFI/systemd/systemd-bootx64.efi" = signed;
            "EFI/BOOT/BOOTX64.EFI" = signed;
          };
      };

      environment.systemPackages = with pkgs; [
        sbctl
        (writeShellApplication {
          runtimeInputs = [ sbctl ];
          name = "eac-enroll";
          text = ''
            install -Dm644 ${cachyosKernels.cachyos-eac-signing-key}/cachyos-eac-ca.der /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
            sbctl enroll-keys --append --partial db --custom --ignore-immutable
          '';
        })
      ];

      persistence.directories = [ "/var/lib/sbctl" ];
    };
}
