{
  inputs,
  config,
  lib,
  ...
}:
{
  imports = [
    inputs.sysbase.nixosModules.impermanence
  ];
  config =
    let
      env = config.environment;
      defaultMnt = env.defaultPersistMountpoint;
    in
    {
      environment.persistence = {
        ${defaultMnt} = {
          enable = true;
          hideMounts = true;
          directories = [
            # network
            "/etc/NetworkManager/system-connections"
            "/var/lib/iwd"

            ## fwupd
            "/var/lib/fwupd"
            "/etc/fwupd"

            # hardware
            "/var/lib/upower"
            "/var/lib/bluetooth"
            "/var/lib/systemd/backlight"

            # virtualization
            "/var/lib/docker"
            "/var/lib/lxc"
            "/var/lib/libvirt"
          ];
          files = [
          ];
        };
      };
    };
  meta = { };
}
