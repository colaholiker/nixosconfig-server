{ lib, pkgs, nix, ... }: {


    # If this is run regularly via the timer,
    # 'Browser trigger archiving' can be disabled in Matomo UI > Settings > General Settings.
    systemd.services.typo3_staticfilecache = {
      description = "Automatically typo3staticfilecache";
      # the archiving can only work if the database is already up and running
      requires = [ "mysql.service" ];
      after = [ "mysql.service" ];

      # TODO: might get renamed to MATOMO_USER_PATH in future versions
      serviceConfig = {
        Type = "oneshot";
        User = "www.svbalingen.de";
        UMask = "0007";
        CPUSchedulingPolicy = "idle";
        IOSchedulingClass = "idle";
        ExecStart = "${pkgs.php}/bin/php /var/www/www.svbalingen.de/vendor/typo3/cms-cli/typo3 staticfilecache:boostQueue";
      };
    };

    systemd.timers.typo3_staticfilecache= {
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
