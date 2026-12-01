{
  flake.nixosModules.tailscale = {
    services.tailscale.enable = true;
    persistence.directories = [ "/var/lib/tailscale" ];
  };
}
