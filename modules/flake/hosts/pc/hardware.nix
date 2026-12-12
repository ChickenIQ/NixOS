{
  flake.hosts."pc" =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.self.winreboot ];

      services.udev.extraRules = ''
        ENV{ID_FS_UUID}=="45f215a1-4fae-4d4a-9689-679cd270ebce", ENV{UDISKS_IGNORE}="1"
      '';

      swapDevices = [ { device = "/dev/disk/by-partlabel/swap"; } ];
      systemd.sleep.settings.Sleep.AllowHibernation = "no";

      boot = {
        # kernelParams = [ "amdgpu.dcdebugmask=0x20002" ];
        kernelModules = [ "nct6775" ];
        zswap.enable = true;
      };

      environment.etc."lact/config.yaml".text = ''
        version: 7

        daemon:
          log_level: info
          admin_group: wheel

        gpus:
          1002:7550-1DA2:E490-0000:03:00.0:
            voltage_offset: -50
            power_cap: 250.0

            performance_level: manual
            power_states:
              memory_clock: [5]

            pmfw_options:
              zero_rpm: true
              zero_rpm_threshold: 65

            fan_control_enabled: true
            fan_control_settings:
              temperature_key: edge
              interval_ms: 500
              mode: curve
              curve:
                65: 0.30
                70: 0.35
                75: 0.40
                80: 0.45
                85: 0.50
      '';
    };
}
