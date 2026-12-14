{
  config,
  pkgs,
  lib,
  ...
}:
{
  options =
    let
      instanceModule = lib.types.deferredModule (
        {
          name,
          config,
          pkgs,
          lib,
          ...
        }:
        {
          options =
            let
              inherit (lib) mkEnableOption mkOption types;
            in
            {
            };
        }
      );
    in
    {
      services.phpbb =
        let
          inherit (lib)
            mkEnableOption
            mkPackageOption
            mkOption
            types
            ;
        in
        {
          package = mkOption {
            type = types.package;
          };

          enable = mkEnableOption "";
          user = mkOption {
            type = types.str;
            default = "phpbb";
          };
          group = mkOption {
            type = types.str;
            default = "phpbb";
          };
          poolName = mkOption {
            type = types.str;
            default = "phpbb";
          };
          hostName = mkOption {
            type = types.str;
          };
        };
    };
  disabledModules = [ ];
  imports = [ ];
  config =
    let
      phpbb = config.services.phpbb;
      nginx = config.services.nginx;
      pool = config.services.phpfpm.pools.${phpbb.poolName};
    in
    lib.mkIf phpbb.enable {
      users.users.${phpbb.user} = {
        inherit (phpbb) group;
        isSystemUser = true;
      };
      users.groups.${phpbb.group} = { };
      services.phpfpm.pools.${phpbb.poolName} = {
        # inherit (phpbb) user group;
        inherit (nginx) user group;
        phpPackage = pkgs.php.withExtensions (
          { all, ... }: [
            all.mbstring
            all.simplexml
            all.xml
            all.xmlreader
            all.xmlwriter
            all.xsl
            all.dom
            all.pdo_pgsql
            all.pgsql
            all.pdo_sqlite
            all.sqlite3
            all.filter
            # optional
            all.zlib
            all.gd
          ]
        );
        settings = {
          "listen.owner" = nginx.user;
          "listen.group" = nginx.group;
          "pm" = "static";
          "pm.max_children" = 2;
          "pm.max_requests" = 100;
          "php_admin_value[memory_limit]" = "128M";
        };
      };
      services.nginx.virtualHosts.${phpbb.hostName} = {
        # useACMEHost = "home.ashwalker.net";
        # forceSSL = true;
        # listenAddresses = nginx.publicListenAddresses;

        forceSSL = true;
        sslCertificate = config.services.nginx.terraCert;
        sslCertificateKey = config.services.nginx.terraCertKey;

        root = "/var/www/phpbb";

        extraConfig = ''
          index index.php index.html index.htm;
        '';

        blockAgents.enable = false;

        locations =
          let
            fastcgiParams = lib.mkForce {
              PATH_INFO = "$fastcgi_path_info";
              SCRIPT_FILENAME = "$realpath_root$fastcgi_script_name";
              DOCUMENT_ROOT = "$realpath_root";
            };
            splitPathInfo = "^(.+\\.php)(/.*)$";
          in
          {
            "/" = {
              tryFiles = "$uri $uri/ @rewriteapp";
            };
            "~ \\.php(/|$)" = {
              priority = 1011;
              inherit fastcgiParams;
              tryFiles = "$uri $uri/ /app.php$is_args$args";
              extraConfig = ''
                fastcgi_split_path_info ${splitPathInfo};
                fastcgi_pass unix:${pool.socket};
              '';
            };
            "~ /(config|common\\.php|composer\\.(json|lock)|cache|files|images/avatars/upload|includes|(?<!ext/)phpbb(?!\\w+)|store|vendor|vendor-ext)" =
              {
                priority = 999;
                extraConfig = ''
                  deny all;
                  internal;
                '';
              };
            "@rewriteapp" = {
              priority = 1010;
              extraConfig = ''
                rewrite ^(.*)$ /app.php/$1 last;
              '';
            };
            "/install/" = {
              tryFiles = "$uri $uri/ @rewrite_installapp =404";
            };
            "~ ^/install/.*\\.php(/|$)" = {
              priority = 1010;
              inherit fastcgiParams;
              tryFiles = "$uri $uri/ /install/app.php$is_args$args =404";
              extraConfig = ''
                fastcgi_split_path_info ${splitPathInfo};
                fastcgi_pass unix:${pool.socket};
              '';
            };
            "@rewrite_installapp" = {
              extraConfig = ''
                rewrite ^(.*)$ /install/app.php/$1 last;
              '';
            };
            "~ /\\.svn|/\\.git" = {
              priority = 999;
              extraConfig = ''
                deny all;
                internal;
              '';
            };
            "~ /\\.htaccess|/\\.htpasswd|/\\.htgroups" = {
              priority = 999;
              extraConfig = ''
                deny all;
                internal;
              '';
            };
          };
      };
    };
  meta = { };
}
