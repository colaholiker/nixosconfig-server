{
  lib,
  pkgs,
  nix,
  ...
}:
{

  # Führt jede Minute die StaticFileCache-Boost-Queue (staticfilecache:boostQueue) für www.svbalingen.de aus.
  systemd.services.typo3_staticfilecache = {
    description = "Automatically typo3staticfilecache";
    # TYPO3 braucht die Datenbank
    requires = [ "mysql.service" ];
    after = [ "mysql.service" ];

    serviceConfig = {
      Type = "oneshot";
      User = "www.svbalingen.de";
      UMask = "0007";
      CPUSchedulingPolicy = "idle";
      IOSchedulingClass = "idle";
      ExecStart = "${pkgs.php}/bin/php /var/www/www.svbalingen.de/vendor/typo3/cms-cli/typo3 staticfilecache:boostQueue";
    };
  };

  systemd.timers.typo3_staticfilecache = {
    description = "Automatically typo3staticfilecache";

    wantedBy = [ "timers.target" ];
    timerConfig = {

      OnBootSec = "5m";
      OnUnitActiveSec = "1m";
      Unit = "typo3_staticfilecache.service";
      Persistent = true;

    };
  };

}
