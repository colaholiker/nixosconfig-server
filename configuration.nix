{
  config,
  pkgs,
  lib,
  ...
}:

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

  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./networking.nix
    ./secrets.nix
    ./fail2ban.nix
    ./timer/imapsync_svwtosvbalingen.nix
    ./timer/imapsync_colatogmail.nix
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
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "de_DE.UTF-8/UTF-8"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # Nicht nötig, weil schon von Diensten/NixOS mitgebracht:
    # neovim (programs.neovim), postfix, munin, bindfs/fuse (Mounts), curl, gzip, ps, bash
    libavif
    imagemagick
    libheif
    graphicsmagick
    wget
    byobu
    screen
    tmux
    htop
    unzip
    git
    mailutils
    imapsync
    httrack
    yt-dlp
    docker-compose
    php84
    phpPackages.composer
    python3
    mysqltuner
    iamb # Matrix-Client fürs Terminal (Ersatz für matrix-commander, ohne olm)
    polkit
  ];

  virtualisation.docker = {
    enable = true;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    # "vim" und "vi" starten neovim (eigenes vim-Paket entfällt)
    vimAlias = true;
    viAlias = true;
  };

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
    settings.PermitRootLogin = "no";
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
      relayhost = [ "smtp-relay.gmail.com:587" ];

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
      (pkgs.runCommand "mysql-plugins" { } ''
        mkdir -p $out
        ln -s ${pkgs.munin}/lib/plugins/mysql_ $out/mysql_commands
        ln -s ${pkgs.munin}/lib/plugins/mysql_ $out/mysql_connections
      '')
    ];

    extraConfig = "			";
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
    extraGroups = [
      "wheel"
      "docker"
    ]; # Enable ‘sudo’ for the user.
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAABJQAAAQEAimKdi6e/ySszoRksbU2e+MAxw5//sfabYrEdCkKaSW1K36tzXpxM/ddDgUrXIz7/xNJRLqALQvE+ZH6vtWg8k+ZSM25JDb5eFhTICXvQ/Xod5w0NC5dUsui7kRTTXqaUCXT+kdrI1COYqC7b7sLgX0Kq0CdDzZ7s35vqmapHskhKIGiGpsDO9s0ps2cjp2RmGj8Do1gOswAvuYHc6XcjNmugi7qZDDajYgWS3oMEQDNi9qZb4FWn2lS9Cti8n9ucN69QdDv9hxV1adxdf/pVqiIdWmAAxwEc+Ysx3NtY/xZpVg0ibkrLeWhPtCSsVZak1wz8xPv6Uf2LkmGegt+e2w== Sebastian During"
    ];
  };

  # Open ports in the firewall.
  networking.firewall = {
    enable = true;
    allowPing = true;
    allowedTCPPorts = [
      22
      80
      443
    ];
    allowedUDPPorts = [ ];
  };

  # Konfiguration kommt aus flake.nix (system.copySystemConfiguration geht mit Flakes nicht).
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Tägliches Upgrade direkt von GitHub: aktueller Stand von main + neuestes nixos-26.05-small.
  # Was auf main gepusht wird, ist also spätestens nach dem nächsten Lauf aktiv.
  system.autoUpgrade = {
    enable = true;
    allowReboot = true;
    # Neustart nur nachts. Das Upgrade läuft standardmäßig um 04:40 (dates),
    # holt der Timer einen verpassten Lauf tagsüber nach, wird nicht neu gestartet.
    rebootWindow = {
      lower = "03:00";
      upper = "05:00";
    };
    # git+https statt github:, weil Nix auf dem Server keine GitHub-Archive laden kann
    flake = "git+https://github.com/colaholiker/nixosconfig-server#nixos1";
    upgrade = false;
    flags = [
      "--override-input"
      "nixpkgs"
      "https://channels.nixos.org/nixos-26.05-small/nixexprs.tar.xz"
    ];
  };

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
    options = [
      # If you don't have this options attribute, it'll default to "defaults"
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
