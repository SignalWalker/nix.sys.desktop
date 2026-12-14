{
  config,
  pkgs,
  lib,
  ...
}:
{
  options = { };
  disabledModules = [ ];
  imports = [ ];
  config = {
    services.nginx.virtualHosts = {
      "stls-demo.home.ashwalker.net" = {
        forceSSL = true;
        useACMEHost = "home.ashwalker.net";
        root = "/var/www/stls-demo";
        listenAddresses = config.services.nginx.publicListenAddresses;
      };
    };
  };
  meta = { };
}
