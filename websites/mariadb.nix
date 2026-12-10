{
  config,
  lib,
  pkgs,
  nix,
  ...
}:
let

in
{
  services.mysql = {
    enable = true;
    package = pkgs.mariadb;

    settings.mysqld = {
      join_buffer_size = "300KB";
      table_definition_cache = "1000";
      performance_schema = "ON";
    };

    settings.mysql = {
      max_allowed_packet = "64MB";
    };

    ensureDatabases = [
      "www_svbalingen_de_typo3"
      "matomo_svbalingen_de_matomo"
      "engelsystem_svbalingen_de_engelsystem"
    ];
    ensureUsers = [
      {
        name = "munin";
        ensurePermissions = {
          "*.*" = "PROCESS, SELECT, SHOW DATABASES, SUPER";
          "mysql.*" = "SELECT";
        };
      }
      {
        name = "www.svbalingen.de";
        ensurePermissions = {
          "www_svbalingen_de_typo3.*" = "ALL PRIVILEGES";
        };
      }
      {
        name = "matomo.svbalingen.de";
        ensurePermissions = {
          "matomo_svbalingen_de_matomo.*" = "ALL PRIVILEGES";
        };
      }
      {
        name = "engelsystem.svbalingen.de";
        ensurePermissions = {
          "engelsystem_svbalingen_de_engelsystem.*" = "ALL PRIVILEGES";
        };
      }
    ];
  };
}
