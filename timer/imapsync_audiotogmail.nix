{ lib, pkgs, ... }: {


        systemd.timers."imapsync_audiotogmail" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                        OnBootSec = "5m";
                        OnUnitActiveSec = "15m";
                        Unit = "imapsync_audiotogmail.service";
                        Persistent = true;
                };
        };


        systemd.services."imapsync_audiotogmail" = {
                script = ''
                        set -eu
                        ${pkgs.imapsync}/bin/imapsync --nolog --host1 imap.gmail.com  --user1 sebastian.during@audio-gulde.de   --passfile1 /etc/secrets/imapsync/audio-gulde.pass \
                        --host2 imap.gmail.com   --user2 sduring83@gmail.com   --passfile2 /etc/secrets/imapsync/sduring83-gmail.pass \
                        --gmail2 --delete1 "$@"
                        '';
                # Passwortdateien liegen nur auf dem Server, nicht im Repo (siehe secrets.nix)
                unitConfig.AssertPathExists = [ "/etc/secrets/imapsync/audio-gulde.pass" "/etc/secrets/imapsync/sduring83-gmail.pass" ];
                serviceConfig = {
                        Type = "oneshot";
                        User = "colaholiker";
                };
        };



}
