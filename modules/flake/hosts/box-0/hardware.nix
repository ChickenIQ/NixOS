{
  flake.hosts."box-0" =
    { pkgs, lib, ... }:
    {
      networking.wireless.iwd = {
        enable = true;
        settings = {
          DriverQuirks.PowerSaveDisable = "*";
          General.EnableNetworkConfiguration = false;
        };
      };

      persistence.directories = [ "/var/lib/iwd" ];

      zramSwap.enable = true;

      hardware = {
        graphics = {
          enable = true;
          enable32Bit = true;
        };

        fancontrol = {
          enable = true;
          config = ''
            DEVPATH=hwmon1=devices/platform/PNP0C14:05/wmi_bus/wmi_bus-PNP0C14:05/F1DDEE52-063C-4784-A11E-8A06684B9B01-19 hwmon4=devices/platform/coretemp.0
            DEVNAME=hwmon1=dell_smm hwmon4=coretemp
            FCTEMPS=hwmon1/pwm1=hwmon4/temp1_input
            MINSTART=hwmon1/pwm1=128
            MINSTOP=hwmon1/pwm1=0
            MINTEMP=hwmon1/pwm1=84
            MAXTEMP=hwmon1/pwm1=85
            INTERVAL=2
          '';
        };
      };

      boot.kernelModules = [ "dell-smm-hwmon" ];
      systemd.services.fancontrol.serviceConfig = {
        ExecStartPre = "${lib.getExe pkgs.dell-bios-fan-control} 0";
        ExecStopPost = "${lib.getExe pkgs.dell-bios-fan-control} 1";
      };
    };
}
