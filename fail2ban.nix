{
  config,
  lib,
  pkgs,
  nix,
  ...
}:

let

in
{

  services.fail2ban = {
    enable = true;
    bantime = "24h"; # Ban IPs for one day on the first ban
    bantime-increment = {
      enable = true; # Enable increment of bantime after each violation
      #formula = "ban.Time * math.exp(float(ban.Count+1)*banFactor)/math.exp(1*banFactor)";
      multipliers = "1 2 4 8 16 32 64";
      maxtime = "168h"; # Do not ban for more than 1 week
      overalljails = true; # Calculate the bantime based on all the violations
    };
    jails = {
      # NixOS bringt einen sshd-Jail mit, der aber nur services.openssh.ports (22) kennt.
      # SSH lauscht zusätzlich auf 443 (siehe configuration.nix), daher beide Ports sperren.
      # Hinweis: Eine gesperrte IP erreicht damit auch die Websites per HTTPS nicht mehr.
      sshd.settings = {
        port = "22,443";
        filter = "sshd[mode=aggressive]";
      };
      apache-nohome-iptables.settings = {
        # Block an IP address if it accesses a non-existent
        # home directory more than 5 times in 10 minutes,
        # since that indicates that it's scanning.
        filter = "apache-nohome";
        action = ''iptables-multiport[name=HTTP, port="http,https"]'';
        logpath = "/var/log/httpd/error*";
        backend = "auto";
        findtime = 600;
        bantime = 600;
        maxretry = 5;
      };
    };
  };
}
