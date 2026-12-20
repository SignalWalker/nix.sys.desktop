{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
let
  pg = config.services.postgresql;
  pgbck = config.services.postgresqlBackup;
  shouldUpgrade = pg.finalPackage.psqlSchema != pkgs.postgresql.psqlSchema;
in
{
  imports = [
    inputs.sysbase.nixosModules.postgres
  ];
  config = {
    services.postgresql = {
      package = pkgs.postgresql_17;
    };
    services.postgresqlBackup = {
      enable = pg.enable;
      location = "/elysium/backup/postgres";
    };
  };
  meta = { };
}
