{
  config,
  pkgs,
  lib,
  ...
}:
{
  options =
    let
      inherit (lib) mkOption mkEnableOption types;
    in
    {
      services.simpleMachinesForum = {
        enable = mkEnableOption "simple machines forum";
        user = mkOption {
          type = types.str;
          default = "smforum";
        };
        group = mkOption {
          type = types.str;
          default = "smforum";
        };
        hostName = mkOption {
          type = types.str;
        };
        poolName = mkOption {
          type = types.str;
          default = "smforum";
        };
        database = {
          name = mkOption {
            type = types.str;
            default = "smforum";
          };
        };
        uploads = {
          maxSize = mkOption {
            type = types.str;
            default = "2M";
          };
        };
      };
    };
  config =
    let
      smf = config.services.simpleMachinesForum;
      nginx = config.services.nginx;
      php = config.services.phpfpm;
      pool = php.pools.${smf.poolName};
    in
    lib.mkIf smf.enable {
      users.users.${smf.user} = {
        inherit (smf) group;
        isSystemUser = true;
      };
      users.groups.${smf.group} = { };
      services.postgresql = {
        ensureDatabases = [ smf.database.name ];
        ensureUsers = [
          {
            name = smf.user;
            ensureDBOwnership = true;
            ensureClauses.login = true;
          }
        ];
      };
      services.phpfpm.pools.${smf.poolName} = {
        inherit (smf) user group;
        phpPackage = pkgs.php.withExtensions (
          { all, ... }: [
            all.mbstring
            all.pdo_pgsql
            all.pgsql
            all.fileinfo
            all.gd
            all.session
            all.filter
            all.openssl

            all.imagick
            # the following are just guesses
            all.zlib
            all.zip
            all.bz2
            all.simplexml
            all.xml
            all.xmlreader
            all.xmlwriter
            all.xsl
            # okay i'm just gonna add everything that says "upstream"
            # all.bcmath
            # all.calendar
            # all.ctype
            # all.curl
            # all.dba
            # all.dom
            # all.enchant
            # all.exif
            # all.ffi
            # all.gettext
            # all.gmp
            # all.iconv
            # all.intl
            # all.ldap
            # all.pcntl
            # all.pdo
            # all.posix
            # all.readline
            # all.shmop
            # all.snmp
            # all.soap
            # all.sockets
            # all.sodium
            # all.sysvmsg
            # all.sysvsem
            # all.sysvshm
            # all.tidy
            # all.tokenizer
            # all.zend_test
          ]
        );
        phpOptions = {
          "session.save_path" = "/var/www/smf_private/sessions";
          "memory_limit" = "1024M";
          "upload_max_filesize" = smf.uploads.maxSize;
          "post_max_size" = smf.uploads.maxSize;
          "max_execution_time" = 300;
        };
        settings = {
          "listen.owner" = nginx.user;
          "listen.group" = nginx.group;
          "pm" = "dynamic";
          "pm.max_children" = 16;
          "pm.min_spare_servers" = 2;
          "pm.start_servers" = 3;
          "pm.max_spare_servers" = 4;
          "pm.max_requests" = 500;
          # "php_admin_value[memory_limit]" = "512M";
        };
      };

      services.nginx.virtualHosts.${smf.hostName} = {
        root = "/var/www/smf";

        extraConfig = ''
          index index.php index.html index.htm;

          client_max_body_size ${smf.uploads.maxSize};
        '';

        locations = {
          "/" = {
            tryFiles = "$uri $uri/ /index.php$is_args$args";
          };
          "~ \\.php$" = {
            fastcgiParams = {
            };
            extraConfig = ''
              fastcgi_split_path_info ^(.+?\.php)(\\/.*)$;
              fastcgi_index index.php;
              fastcgi_pass unix:${pool.socket};
            '';
          };
        };
      };
    };
}
