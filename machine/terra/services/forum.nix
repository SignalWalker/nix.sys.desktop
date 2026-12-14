{
  config,
  pkgs,
  lib,
  ...
}:
{
  config =
    let
      smf = config.services.simpleMachinesForum;
      nginx = config.services.nginx;
    in
    {
      services.simpleMachinesForum = {
        enable = true;
        hostName = "mouseworld.home.ashwalker.net";
        uploads.maxSize = "8M";
      };
      services.nginx.virtualHosts.${smf.hostName} = {
        useACMEHost = "home.ashwalker.net";
        forceSSL = true;
        listenAddresses = nginx.publicListenAddresses;
      };
    };
}
