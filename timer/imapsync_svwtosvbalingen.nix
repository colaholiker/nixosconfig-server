{ lib, pkgs, ... }: {


        systemd.timers."imapsync_svwtosvbalingen" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                        OnBootSec = "5m";
                        OnUnitActiveSec = "15m";
                        Unit = "imapsync_svwtosvbalingen.service";
                        Persistent = true;
                };
        };


        systemd.services."imapsync_svwtosvbalingen" = {
                script = ''
                        set -eu
                        ${pkgs.imapsync}/bin/imapsync --nolog --host1 imap.helsinki.tools  --user1 sebastian.during@svw.info   --passfile1 /etc/secrets/imapsync/svw.pass \
                        --host2 imap.gmail.com   --user2 sebastian.during@svbalingen.de   --passfile2 /etc/secrets/imapsync/svbalingen-gmail.pass \
                        --gmail2 --delete1 "$@"
                        '';
                # Passwortdateien liegen nur auf dem Server, nicht im Repo (siehe secrets.nix)
                unitConfig.AssertPathExists = [ "/etc/secrets/imapsync/svw.pass" "/etc/secrets/imapsync/svbalingen-gmail.pass" ];
                serviceConfig = {
                        Type = "oneshot";
                        # Hängender Sync darf nixos-rebuild switch nicht blockieren
                        TimeoutStartSec = "10min";
                        User = "colaholiker";
                };
        };



}
