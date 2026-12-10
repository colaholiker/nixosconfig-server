{config, pkgs, lib,... }:

let 

in
{


# Use the systemd-boot EFI boot loader.
	boot = {
		loader = {
			efi.canTouchEfiVariables = true;

			systemd-boot = {
				enable = true;
				configurationLimit = 2;
			};

		};

		tmp.cleanOnBoot = true;
	};




	imports =
		[ 
# Include the results of the hardware scan.
		./hardware-configuration.nix
			./networking.nix
			./secrets.nix
			./fail2ban.nix
			./timer/imapsync_svwtosvbalingen.nix
			./timer/imapsync_colatogmail.nix
			./timer/imapsync_audiotogmail.nix
			./timer/matomo.nix
			./timer/backup.nix
			./timer/typo3_staticfilecache.nix
			./timer/typo3_scheduler.nix
			./websites/mariadb.nix
			./websites/general.nix
			./websites/dashboard.svbalingen.de.nix
			./websites/pad.svbalingen.de.nix
			./websites/munin.svbalingen.de.nix
			./websites/www.svbalingen.de.nix
		];



	zramSwap.enable = true;


	networking.hostName = "nixos1"; # Define your hostname.
		networking.domain = "svbalingen.de";

# Set your time zone.
	time.timeZone = "Europe/Berlin";

	i18n.defaultLocale = "en_US.UTF-8";
	i18n.supportedLocales = [ "en_US.UTF-8/UTF-8" "de_DE.UTF-8/UTF-8" ];

# List packages installed in system profile. To search, run:
# $ nix search wget
	environment.systemPackages = with pkgs; [
		libavif
			imagemagick
			libheif
			vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
			neovim
			polkit
			wget
			curl
			byobu
			screen
			htop
			unzip
			munin
			git
			fuse
			bindfs
			postfix
			mailutils
			imapsync
			httrack
			yt-dlp
			ps
			bash
			gzip
			docker-compose
			tmux
			php84
			phpPackages.composer
			graphicsmagick
			python3
			mysqltuner
matrix-commander
			];

	# matrix-commander braucht olm (veraltet, als insecure markiert)
	nixpkgs.config.permittedInsecurePackages = [ "olm-3.2.16" ];

	virtualisation.docker = {
		enable = true;
	};

	programs.neovim.enable = true;
	programs.neovim.defaultEditor = true;





# Some programs need SUID wrappers, can be configured further or are
# started in user sessions.
# programs.mtr.enable = true;
# programs.gnupg.agent = {
#   enable = true;
#   enableSSHSupport = true;
# };

# List services that you want to enable:

# Enable the OpenSSH daemon.
	services.openssh = {
		enable = true;
		listenAddresses = [
		{
			addr = "94.130.190.14";
			port = 22;
		}
		{
			addr = "94.130.190.14";
			port = 443;
		}
		{
			addr = "[2a01:4f8:c2c:c85b::2]";
			port = 22;
		}
		{
			addr = "[2a01:4f8:c2c:c85b::2]";
			port = 443;
		}
		];
	};

	services.postfix = {
		enable = true;
		postmasterAlias = "sebastian.during@svbalingen.de";
		rootAlias = "sebastian.during@svbalingen.de";

		settings.main = {
			relayhost = ["smtp-relay.gmail.com:587"];

			smtp_tls_security_level = "encrypt";	

			mydomain = "svbalingen.de";
			myhostname = "nixos1.svbalingen.de";

			myorigin = "svbalingen.de";

			smtp_generic_maps = "hash:/etc/postfix/generic";
		};



		mapFiles.generic = pkgs.writeText "generic" ''
# Alles @svbalingen.de -> noreply@svbalingen.de
			@svbalingen.de          noreply@svbalingen.de

# Sicherheitsnetz für evtl. andere lokale Domains/Hostnamen
			@nixos1.svbalingen.de   noreply@svbalingen.de
			@localhost              noreply@svbalingen.de
			@localhost.localdomain  noreply@svbalingen.de

# Sicherheitsnetz für "root" ohne Domain
			root                   noreply@svbalingen.de
			'';
	};

	security.acme = {
		acceptTerms = true;
		defaults.email = "webmaster@svbalingen.de";
	};

	services.munin-node = {
		enable = true;

		extraPlugins = {
# Erstellt den Symlink für das Fail2Ban-Plugin
			"fail2ban" = "${pkgs.munin}/lib/plugins/fail2ban";
		};


  extraAutoPlugins = [
    (pkgs.runCommand "mysql-plugins" {} ''
      mkdir -p $out
      ln -s ${pkgs.munin}/lib/plugins/mysql_ $out/mysql_commands
      ln -s ${pkgs.munin}/lib/plugins/mysql_ $out/mysql_connections
    '')
  ];

		extraConfig = ''
			'';
		extraPluginConfig = ''
			[fail2ban]
			user root


				[mysql_*]
				env.mysqluser munin
					env.mysqlopts --socket=/run/mysqld/mysqld.sock
					'';
	};

	services.munin-cron = {
		enable = true;

		hosts = ''
			[nixos1]
			address localhost 
				'';

	};

	nix.gc = {
		automatic = true;
		dates = "daily";
		options = "--delete-older-than 3d";
	};	



	users.users.munin.extraGroups = [ "mysql" ];

	users.users.colaholiker = {
		isNormalUser = true;
		description = "Sebastian During";
		extraGroups = [ "wheel" "docker" ]; # Enable ‘sudo’ for the user.
			openssh.authorizedKeys.keys = [
			"ssh-rsa AAAAB3NzaC1yc2EAAAABJQAAAQEAimKdi6e/ySszoRksbU2e+MAxw5//sfabYrEdCkKaSW1K36tzXpxM/ddDgUrXIz7/xNJRLqALQvE+ZH6vtWg8k+ZSM25JDb5eFhTICXvQ/Xod5w0NC5dUsui7kRTTXqaUCXT+kdrI1COYqC7b7sLgX0Kq0CdDzZ7s35vqmapHskhKIGiGpsDO9s0ps2cjp2RmGj8Do1gOswAvuYHc6XcjNmugi7qZDDajYgWS3oMEQDNi9qZb4FWn2lS9Cti8n9ucN69QdDv9hxV1adxdf/pVqiIdWmAAxwEc+Ysx3NtY/xZpVg0ibkrLeWhPtCSsVZak1wz8xPv6Uf2LkmGegt+e2w== Sebastian During"
			];
	};


# Open ports in the firewall.
	networking.firewall = {
		enable = true;
		allowPing = true;
		allowedTCPPorts = [ 22 80 443 ];
		allowedUDPPorts = [];
	};

# Copy the NixOS configuration file and link it from the resulting system
# (/run/current-system/configuration.nix). This is useful in case you
# accidentally delete configuration.nix.
	system.copySystemConfiguration = true;

	system.autoUpgrade.enable = true;
	system.autoUpgrade.allowReboot = true;


# This value determines the NixOS release from which the default
# settings for stateful data, like file locations and database versions
# on your system were taken. It‘s perfectly fine and recommended to leave
# this value at the release version of the first install of this system.
# Before changing this value read the documentation for this option
# (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
	system.stateVersion = "22.11"; # Did you read the comment?




		fileSystems."/var/www" = {
			device = "/dev/disk/by-id/scsi-0HC_Volume_102295003";
			fsType = "ext4";
			options = [ # If you don't have this options attribute, it'll default to "defaults" 
# boot options for fstab. Search up fstab mount options you can use
				"users" # Allows any user to mount and unmount
				"nofail" # Prevent system from failing if this drive doesn't mount
				"discard"
				"defaults"

			];
		};

# WICHTIG: Perl-Abhängigkeiten für den Dienst bereitstellen
systemd.services.munin-node.path = [ 
  pkgs.perlPackages.DBI 
  pkgs.perlPackages.DBDmysql 
  pkgs.mariadb 
];

}

