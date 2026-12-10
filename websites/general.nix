{
  config,
  lib,
  pkgs,
  nix,
  ...
}:

let
  http_listen = [
    {
      ip = "167.235.28.157";
      port = 80;
      ssl = false;
    }
    {
      ip = "167.235.28.157";
      port = 443;
      ssl = true;
    }
    {
      ip = "[2a01:4f8:c2c:c85b::1]";
      port = 80;
      ssl = false;
    }
    {
      ip = "[2a01:4f8:c2c:c85b::1]";
      port = 443;
      ssl = true;
    }
  ];

  domains = [
    "www.svbalingen.de"
    "backup.svbalingen.de"
    "dashboard.svbalingen.de"
    "ergebnisse.svbalingen.de"
    "old.svbalingen.de"
    "pad.svbalingen.de"
    "matomo.svbalingen.de"
    "munin.svbalingen.de"
    "engelsystem.svbalingen.de"
    "svw.svbalingen.de"
    "fideid.svbalingen.de"
  ];

  genDomains =
    names: string: f:
    lib.listToAttrs (map (n: lib.nameValuePair (string + n) (f n)) names);

in
{
  users.extraUsers = lib.genAttrs domains (user: {
    # Nur Dienst-User für PHP-FPM/Timer, kein SSH-Login.
    # Dateien bearbeitest du über die bindfs-Mounts unter /home/colaholiker/www/.
    # Befehle als Website-User: sudo -u <domain> <befehl>
    isSystemUser = true;
    shell = "${pkgs.shadow}/bin/nologin";
    createHome = true;
    #group = "${user}";
    group = "wwwrun";
    home = "/var/www/${user}";
    homeMode = "750";
  });

  users.groups = lib.genAttrs domains (user: {

  });

  system.activationScripts.create-varwww = "mkdir -p -m 0755 /var/www";
  system.activationScripts.webspace = "	
		for dir in /var/www/*/; 
		     do
			echo website \${dir} 
			     #chmod -R 0750 \${dir};
			     mkdir -p -m 0750 \${dir}/htdocs;
			     mkdir -p -m 0750 \${dir}/tmp; 
			     #find \${dir} -type f ! -perm 0750 -print0 | xargs -0r chmod 0750
			     #find \${dir} -type d ! -perm 0750 -print0 | xargs -0r chmod 0750
			     #chown \$(stat -c \"%U:wwwrun\" \${dir}) \${dir}; 
			     #find \${dir} ! -user \$(stat -c \"%U\" \${dir}) -o ! -group wwwrun -print0 | xargs -0r chown \$(stat -c \"%U:wwwrun\" \${dir})
			     #find \${dir} ! -user \$(stat -c \"%U\" \${dir}) -print0 | xargs -0r chown \$(stat -c \"%U\" \${dir})
			     #find \${dir} ! -group wwwrun -print0 | xargs -0r chown :wwwrun \${dir}
		     done
                ";

  fileSystems = genDomains domains "/home/colaholiker/www/" (domain: {
    device = "/var/www/${domain}";
    fsType = "fuse.bindfs";
    options = [
      "rw,nosuid,nodev,mirror=colaholiker,create-for-user=${domain},create-for-group=wwwrun"
    ];
  });

  services.httpd = {
    enable = true;
    enablePHP = false;

    extraModules = [
      "http2"
      "proxy"
      "proxy_fcgi"
      "filter"
      "brotli"
    ];
    # Kein services.httpd.phpOptions: wirkt nur mit enablePHP (mod_php).
    # PHP läuft über PHP-FPM, Einstellungen siehe services.phpfpm.pools unten.
    adminAddr = "webmaster@svbalingen.de";

    virtualHosts = lib.genAttrs domains (domain: {
      listen = http_listen;
      hostName = "${domain}";
      serverAliases = [ "${domain}" ];
      documentRoot = "/var/www/${domain}/htdocs/";
      forceSSL = true;
      enableACME = true;

      extraConfig = ''
        					<Directory "/var/www/${domain}/htdocs/">
        						DirectoryIndex index.php index.htm index.html
        						Require all granted
        						Options FollowSymLinks
        						AllowOverride All
        					</Directory>

        					# Enable http authorization headers
        					<IfModule setenvif_module>
        						SetEnvIfNoCase ^Authorization$ "(.+)" HTTP_AUTHORIZATION=$1
        					</IfModule>
        	
        					Timeout 600
        					ProxyTimeout 600
        					<FilesMatch ".+\.ph(?:ar|p|tml)$">
        						<If "-f %{SCRIPT_FILENAME}">
        							SetHandler "proxy:unix:${config.services.phpfpm.pools.${domain}.socket}|fcgi://localhost/"
        						</If>
        					</FilesMatch>


        					<FilesMatch ".+\.phps$">
        						# Deny access to raw php sources by default
        						# To re-enable it's recommended to enable access to the files
        						# only in specific virtual host or directory
        						Require all denied
        					</FilesMatch>

        					# Deny access to files without filename (e.g. '.php')
        					<FilesMatch "^\.ph(?:ar|p|ps|tml)$">
        						Require all denied
        					</FilesMatch>


        					<IfModule mod_brotli.c>
        		   				AddOutputFilterByType BROTLI_COMPRESS text/html text/plain text/css application/javascript 
        					</IfModule>
        				'';

    });

  };

  services.phpfpm.pools = lib.genAttrs domains (domain: {
    user = "${domain}";
    group = "${domain}";

    settings = {
      "listen.owner" = config.services.httpd.user;
      "listen.group" = config.services.httpd.group;
      "pm" = "dynamic";
      "pm.max_children" = 32;
      "pm.max_requests" = 500;
      "pm.start_servers" = 2;
      "pm.min_spare_servers" = 2;
      "pm.max_spare_servers" = 5;
      "php_admin_value[error_log]" = "stderr";
      "php_admin_flag[log_errors]" = true;
      "catch_workers_output" = true;
    };

    phpOptions = ''
      display_errors = off;
      max_execution_time=240;
      max_input_vars=1500;
      post_max_size=30M;
      upload_max_filesize=30M;
      upload_tmp_dir = "/var/www/${domain}/tmp";
      date.timezone = "Europe/Berlin";
      sendmail_from = "noreply@svbalingen.de";
    '';

    # Nutze das oben definierte phpPackage auch für den Pfad
    phpEnv."PATH" = lib.makeBinPath [
      (pkgs.php.withExtensions ({ enabled, all }: enabled))
    ];
  });

}
