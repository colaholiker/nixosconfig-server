{ lib, ... }:

{
  # This file was populated at runtime with the networking
  # details gathered from the active system.
  networking = {
    # Höchstens 3 Einträge (glibc). Google bleibt erster, dazu die Hetzner-Resolver.
    nameservers = [
      "8.8.8.8"
      "185.12.64.1"
      "2a01:4ff:ff00::add:1"
    ];

    defaultGateway = {
      address = "172.31.1.1";
      interface = "eth0";
    };

    defaultGateway6 = {
      address = "fe80::1";
      interface = "eth0";
    };

    dhcpcd.enable = false;
    usePredictableInterfaceNames = lib.mkForce false;

    interfaces = {
      eth0 = {
        ipv4.addresses = [
          {
            address = "167.235.28.157";
            prefixLength = 32;
          }
          {
            address = "94.130.190.14";
            prefixLength = 32;
          }
        ];

        ipv4.routes = [
          {
            address = "172.31.1.1";
            prefixLength = 32;
          }
        ];

        ipv6.addresses = [
          {
            address = "fe80::9400:2ff:fec7:1908";
            prefixLength = 64;
          }
          {
            address = "2a01:4f8:c2c:c85b::1";
            prefixLength = 64;
          }
          {
            address = "2a01:4f8:c2c:c85b::2";
            prefixLength = 64;
          }
        ];

        ipv6.routes = [
          {
            address = "fe80::1";
            prefixLength = 128;
          }
        ];
      };

      enp7s0 = {
        ipv4.addresses = [
          {
            address = "10.0.0.2";
            prefixLength = 32;
          }
        ];

        ipv6.addresses = [
          {
            address = "fe80::8400:ff:fe6b:1792";
            prefixLength = 64;
          }
        ];
      };
    };
  };

  services.udev.extraRules = ''
    ATTR{address}=="96:00:02:c7:19:08", NAME="eth0"
    ATTR{address}=="86:00:00:6b:17:92", NAME="enp7s0"
  '';
}
