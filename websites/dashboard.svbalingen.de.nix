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
  services.httpd.virtualHosts."dashboard.svbalingen.de".serverAliases = [
    "dashboard.svbalingen.de"
    "dashboard.waskurzes.de"
  ];
}
