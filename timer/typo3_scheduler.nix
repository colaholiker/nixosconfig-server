{
  lib,
  pkgs,
  nix,
  ...
}:
{

  # Führt jede Minute den TYPO3-Scheduler (scheduler:run) für www.svbalingen.de aus.
  systemd.services.typo3_scheduler = {
    description = "Automatically typo3scheduler";
    # TYPO3 braucht die Datenbank
    requires = [ "mysql.service" ];
    after = [ "mysql.service" ];

    serviceConfig = {
      Type = "oneshot";
      User = "www.svbalingen.de";
      UMask = "0007";
      CPUSchedulingPolicy = "idle";
      IOSchedulingClass = "idle";
      ExecStart = "${pkgs.php}/bin/php /var/www/www.svbalingen.de/vendor/typo3/cms-cli/typo3 scheduler:run";
    };
  };

  systemd.timers.typo3_scheduler = {
    description = "Automatically typo3scheduler";

    wantedBy = [ "timers.target" ];
    timerConfig = {

      OnBootSec = "5m";
      OnUnitActiveSec = "1m";
      Unit = "typo3_scheduler.service";
      Persistent = true;

    };
  };

}
