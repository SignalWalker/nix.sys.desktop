{
  inputs,
  config,
  lib,
  ...
}:
{
  imports = [
    inputs.sysbase.nixosModules.btrfsRoot
  ];
  config = {
    system.btrfsRoot = {
      device = "/dev/disk/by-id/nvme-eui.e8238fa6bf530001001b444a466e9126";
      swap = {
        size = "32G";
      };
      hibernation = {
        enable = true;
        offset = 533760;
      };
    };
  };
  meta = { };
}
