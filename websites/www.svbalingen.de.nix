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
  services.httpd.virtualHosts."www.svbalingen.de" = {
    serverAliases = [
      "svbalingen.de"
      "svbalingen.waskurzes.de"
      "www.svbalingen.waskurzes.de"
    ];
  };
}
