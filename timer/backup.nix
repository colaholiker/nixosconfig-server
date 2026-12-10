{ lib, pkgs, nix, ... }: {


        systemd.timers."backup" = {
                wantedBy = [ "timers.target" ];
                timerConfig = {
                        OnBootSec = "5m";
                        OnUnitActiveSec = "6h";
                        Unit = "backup.service";
                        Persistent = true;
                };
        };


        systemd.services."backup" = {
                script = ''
                        set -eu
			
			backup_path="/var/www/backup.svbalingen.de/htdocs"
			htdocs_path="/var/www/"

			dayofweek=`date '+%A'`
			dayofweek="latest"

			temp_path=$(mktemp -d)
			
			temp_path=/tmp/backup_sql/
			${pkgs.coreutils}/bin/mkdir $temp_path			

			echo $temp_path

			echo "mysqldump"
			${pkgs.mariadb}/bin/mysqldump --all-databases > $temp_path/mysqldump.sql

			echo "tar"
			cd $htdocs_path
			${pkgs.gnutar}/bin/tar --ignore-failed-read --exclude=backup.svbalingen.de -C $htdocs_path -czPf $temp_path/htdocs.$dayofweek.tar.gz * $temp_path/mysqldump.sql /var/opt/pgbackups

			echo "gpg"
			${pkgs.gnupg}/bin/gpg -c --batch --passphrase-file /etc/secrets/backup-gpg.pass $temp_path/htdocs.$dayofweek.tar.gz

			echo "move"
			rm $backup_path/htdocs.$dayofweek.tar.gz.gpg 
			mv $temp_path/htdocs.$dayofweek.tar.gz.gpg $backup_path/htdocs.$dayofweek.tar.gz.gpg

			echo "rm tmp"
			${pkgs.coreutils}/bin/rm -rf $temp_path/*
			${pkgs.coreutils}/bin/rm -rf $temp_path
                        '';
                serviceConfig = {
                        Type = "oneshot";
                        User = "root";
                };

		unitConfig.AssertPathExists = [ "/etc/secrets/backup-gpg.pass" ];
		 path = [pkgs.gzip];
        };



}
