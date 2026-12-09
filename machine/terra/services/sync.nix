{
  config,
  pkgs,
  lib,
  ...
}:
let
  syncthing = config.services.syncthing;
in
{
  options =
    let
      inherit (lib) mkOption types;
    in
    {
      services.syncthing = {
        gui = {
          port = mkOption {
            type = types.port;
            readOnly = true;
            default = 8384;
          };
          hostName = mkOption {
            type = types.str;
            default = "sync.terra.ashwalker.net";
          };
        };
      };
    };
  disabledModules = [ ];

  config = {
    services.nginx.virtualHosts."${syncthing.gui.hostName}" = {
      addSSL = true;
      sslCertificate = config.services.nginx.terraCert;
      sslCertificateKey = config.services.nginx.terraCertKey;
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString syncthing.gui.port}/";
        recommendedProxySettings = false;
        extraConfig = ''
          proxy_set_header Host 127.0.0.1:${toString syncthing.gui.port};

          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;

          proxy_read_timeout 600s;
          proxy_send_timeout 600s;
        '';
      };
    };
  };
  meta = { };
}
