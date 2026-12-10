{ lib, pkgs, ... }: {


        systemd.timers."imapsync_colatogmail" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                        OnBootSec = "5m";
                        OnUnitActiveSec = "15m";
                        Unit = "imapsync_colatogmail.service";
                        Persistent = true;
                };
        };


        systemd.services."imapsync_colatogmail" = {
                script = ''
                        set -eu
                        ${pkgs.imapsync}/bin/imapsync --nolog --host1 mail.dipling.cloud  --user1 colaholiker@waskurzes.de   --passfile1 /etc/secrets/imapsync/waskurzes-colaholiker.pass \
                        --host2 imap.gmail.com   --user2 sduring83@gmail.com   --passfile2 /etc/secrets/imapsync/sduring83-gmail.pass \
                        --gmail2 --delete1 "$@"
                        '';
                # Passwortdateien liegen nur auf dem Server, nicht im Repo (siehe secrets.nix)
                unitConfig.AssertPathExists = [ "/etc/secrets/imapsync/waskurzes-colaholiker.pass" "/etc/secrets/imapsync/sduring83-gmail.pass" ];
                serviceConfig = {
                        Type = "oneshot";
                        # Hängender Sync darf nixos-rebuild switch nicht blockieren
                        TimeoutStartSec = "10min";
                        User = "colaholiker";
                };
        };



}
