{ lib, pkgs, ... }: {


        systemd.timers."mirror_ergebnisse.svw.info" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                        OnCalendar = "Mon *-*-* 08:00:00";
                        Unit = "mirror_ergebnisse.svw.info";
                        Persistent = true;
                };
        };

        systemd.services."mirror_ergebnisse.svw.info" = {
                script = ''
                        env
                        cd /home/colaholiker/www/svw.svbalingen.de/htdocs
                        ${pkgs.httrack}/bin/httrack https://ergebnisse.svw.info/ --path "/home/colaholiker/www/svw.svbalingen.de/htdocs" --mirror --update --disable-security-limits --sockets=99 -v
                        ${pkgs.git}/bin/git status
                        ${pkgs.git}/bin/git add -A
                        ${pkgs.git}/bin/git commit -m "cron"
                        ${pkgs.git}/bin/git push
                        '';
                serviceConfig = {
                        Type = "oneshot";
                        User = "colaholiker";
                };
                path = [pkgs.openssh];
        };



}
