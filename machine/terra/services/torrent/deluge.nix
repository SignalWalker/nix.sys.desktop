{
  config,
  pkgs,
  lib,
  ...
}:
let
  qbit = config.services.qbittorrent;
  deluge = config.services.deluge;
in
{
  options = { };
  disabledModules = [ ];
  config = lib.mkIf deluge.enable {
    services.deluge = {
      inherit (qbit) user group;
      # authFile = null; # todo
      declarative = false; # todo
      openFirewall = false;
      config = {
        download_location = "/elysium/torrent/downloads";
        daemon_port = 58846;
        listen_ports = [ 18699 ];
      };
      web = {
        enable = false; # todo
        openFirewall = false;
        port = 8112;
      };
    };

    terra.network.tunnel.users = [
      deluge.user
    ];

    networking.firewall = {
      allowedUDPPorts = deluge.config.listen_ports;
      allowedTCPPorts = deluge.config.listen_ports;
    };
  };
  meta = { };
}
