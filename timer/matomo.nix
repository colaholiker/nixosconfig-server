{ lib, pkgs, nix, ... }: {


    # If this is run regularly via the timer,
    # 'Browser trigger archiving' can be disabled in Matomo UI > Settings > General Settings.
    systemd.services.matomo-archive-processing = {
      description = "Archive Matomo reports";
      # the archiving can only work if the database is already up and running
      requires = [ "mysql.service" ];
      after = [ "mysql.service" ];

      # TODO: might get renamed to MATOMO_USER_PATH in future versions
      serviceConfig = {
        Type = "oneshot";
        User = "matomo.svbalingen.de";
        UMask = "0007";
        CPUSchedulingPolicy = "idle";
        IOSchedulingClass = "idle";
        ExecStart = "${pkgs.php}/bin/php /var/www/matomo.svbalingen.de/htdocs/console core:archive --url=https://matomo.svbalingen.de/";
      };
    };

    systemd.timers.matomo-archive-processing = {
      description = "Automatically archive Matomo reports every hour";

      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        Persistent = "yes";
        AccuracySec = "10m";
      };
    };



}
