{
  flake.hosts."box-0" =
    { lib, ... }:
    {
      systemd.services.cliproxyapi.serviceConfig.Restart = lib.mkForce "always";
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 8317 ];
      systemd.services.cliproxyapi.preStart = lib.mkForce "";
      persistence.directories = [ "/var/lib/cliproxyapi" ];
      services.cliproxyapi.enable = true;
    };
}
