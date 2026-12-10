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
  services.httpd.virtualHosts."pad.svbalingen.de" = {
    serverAliases = [
      "etherpad.svbalingen.de"
      "etherpad-lite.svbalingen.de"
    ];
    extraConfig = ''

          ProxyVia On
          ProxyRequests Off
          ProxyPreserveHost on

      <Location "/admin/">
          Header set Cache-Control "private, no-store"
          Header set Vary "x-proxy-path"
      </Location>

          <Location />
              ProxyPass http://localhost:9001/ retry=0 timeout=30
              ProxyPassReverse http://localhost:9001/
          </Location>
          <Location /socket.io>
              # This is needed to handle the websocket transport through the proxy, since
              # etherpad does not use a specific sub-folder, such as /ws/ to handle this kind of traffic.
              # Taken from https://github.com/ether/etherpad-lite/issues/2318#issuecomment-63548542
              # Thanks to beaugunderson for the semantics
              RewriteEngine On
              RewriteCond %{QUERY_STRING} transport=websocket    [NC]
              RewriteRule /(.*) ws://localhost:9001/socket.io/$1 [P,L]
              ProxyPass http://localhost:9001/socket.io retry=0 timeout=30
              ProxyPassReverse http://localhost:9001/socket.io
          </Location>

          <Proxy *>
            Options FollowSymLinks MultiViews
            AllowOverride All
            Require all granted
          </Proxy>


      			'';
  };
}
