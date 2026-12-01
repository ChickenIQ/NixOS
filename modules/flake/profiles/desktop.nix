{ self, ... }:
{
  flake.profiles.desktop = {
    home.imports = with self.homeModules; [
      development
      antigravity
      claude-code
      kde-tools
      k8s-tools
      noctalia
      programs
      flatpak
      umbriel
      luciole
      gaming
      stylix
      helium
      kitty
      shell
      nvim
      zed
    ];

    imports = with self.nixosModules; [
      self.profiles.base
      network-manager
      peripherals
      secureboot
      tailscale
      programs
      pipewire
      session
      kernel
      gaming
      gpu
    ];
  };
}
