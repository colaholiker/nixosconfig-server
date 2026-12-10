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
  services.httpd.virtualHosts."munin.svbalingen.de" = {

    documentRoot = lib.mkForce "/var/www/munin/";

    extraConfig = ''



      			'';
  };
}
