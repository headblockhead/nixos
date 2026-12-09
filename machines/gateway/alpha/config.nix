{
  lib,
  pkgs,
  inputs,
  config,
  reverseDomainName,
  ...
}:
{
  # Assign custom interface names based on MAC addresses.
  systemd.network.links."10-ethernet1" = {
    matchConfig.PermanentMACAddress = "20:7c:14:fa:38:64";
    linkConfig.Name = "ethernet1";
  };
  systemd.network.links."10-ethernet2" = {
    matchConfig.PermanentMACAddress = "20:7c:14:fa:38:65";
    linkConfig.Name = "ethernet2";
  };
  systemd.network.links."10-ethernet3" = {
    matchConfig.PermanentMACAddress = "20:7c:14:fa:38:66";
    linkConfig.Name = "ethernet3";
  };
  systemd.network.links."10-ethernet4" = {
    matchConfig.PermanentMACAddress = "20:7c:14:fa:38:67";
    linkConfig.Name = "ethernet4";
  };
  systemd.network.links."10-ethernet5" = {
    matchConfig.PermanentMACAddress = "20:7c:14:fa:38:68";
    linkConfig.Name = "ethernet5";
  };

  imports = [
    inputs.agenix.nixosModules.age
  ];

  age.secrets.wg.file = "${inputs.self.outPath}/secrets/${reverseDomainName}.wg.age";

  networking = {
    vlans = {
      inf-lan = {
        id = 10;
        interface = "ethernet4";
      };
      inf-iot = {
        id = 20;
        interface = "ethernet4";
      };
      inf-gst = {
        id = 40;
        interface = "ethernet4";
      };
    };
    bridges = {
      brinf = {
        interfaces = [ "ethernet4" ];
      };
      brlan = {
        interfaces = [
          "ethernet1"
          "inf-lan"
        ];
      };
      briot = {
        interfaces = [
          "ethernet2"
          "inf-iot"
        ];
      };
      brsrv = {
        interfaces = [ "ethernet3" ];
      };
      brgst = {
        interfaces = [ "inf-gst" ];
      };
    };
    interfaces = {
      # Force eths to be up (required to be added to bridges).
      ethernet1.useDHCP = false;
      ethernet2.useDHCP = false;
      ethernet3.useDHCP = false;
      ethernet4.useDHCP = false;

      ethernet5 = {
        useDHCP = true; # boring
      };
      brinf = {
        ipv4.addresses = [
          {
            address = "172.27.1.1";
            prefixLength = 24;
          }
        ];
        ipv6.addresses = [
          {
            address = "fdae:a100:5f6a:1::1";
            prefixLength = 64;
          }
        ];
      };
      brlan = {
        ipv4.addresses = [
          {
            address = "172.27.10.1";
            prefixLength = 24;
          }
        ];
        ipv6.addresses = [
          {
            address = "fdae:a100:5f6a:10::1";
            prefixLength = 64;
          }
        ];
      };
      briot = {
        ipv4.addresses = [
          {
            address = "172.27.20.1";
            prefixLength = 24;
          }
        ];
        ipv6.addresses = [
          {
            address = "fdae:a100:5f6a:20::1";
            prefixLength = 64;
          }
        ];
      };
      brsrv = {
        ipv4.addresses = [
          {
            address = "172.27.30.1";
            prefixLength = 24;
          }
        ];
        ipv6.addresses = [
          {
            address = "fdae:a100:5f6a:30::1";
            prefixLength = 64;
          }
        ];
      };
      brgst = {
        ipv4.addresses = [
          {
            address = "172.27.40.1";
            prefixLength = 24;
          }
        ];
        ipv6.addresses = [
          {
            address = "fdae:a100:5f6a:40::1";
            prefixLength = 64;
          }
        ];
      };
    };
    nat = {
      enable = true;
      enableIPv6 = true;
      # Interfaces that can access the internet.
      internalInterfaces = [
        "brinf"
        "brlan"
        "briot"
        "brsrv"
        "brgst"
      ];
      externalInterface = "ethernet5";
    };
    nftables = {
      enable = true;
      flushRuleset = true;
    };
    wireguard = {
      enable = true;
      interfaces = {
        wg = {
          privateKeyFile = config.age.secrets.wg.path;
          ips = [
            "172.27.100.1/24"
            "fdae:a100:5f6a:100::1/64"
          ];
          peers = [
            {
              name = "edwardh-alpha";
              publicKey = "JOxqaV5gQHbL+op9Amag/H5QjZ2Tvw6eJAdFL+VN5Es=";
              allowedIPs = [
                "172.27.100.91/32"
                "fdae:a100:5f6a:100::91/128"
              ];
              endpoint = "alpha.edwardh.dev:51820";
              persistentKeepalive = 5;
            }
          ];
        };
      };
    };
    firewall = {
      rejectPackets = true;
      logRefusedPackets = true;
      logReversePathDrops = true;
      logRefusedConnections = true;

      trustedInterfaces = [ "brlan" ]; # Allow all input from LAN.
      interfaces = {
        ethernet5 = {
          # NOTE: Opening some of these ports would not normally be considered secure,
          # however, this device is behind another network's NAT.
          # Those ports are allowed here so that devices on the other network
          # can use this machine's services.

          allowedTCPPorts = [
            26 # SSH

            6600 # mpd
            5354 # zeroconf, TODO: NEEDED?
          ];
          allowedUDPPorts = [
            5353 # mDNS
          ];
        };
        wg = {
          allowedTCPPorts = [ ];
          allowedUDPPorts = [ ];
        };
        brinf = {
          allowedTCPPorts = [
            53 # DNS
            8080 # UniFi inform
          ];
          allowedUDPPorts = [
            53 # DNS
            67 # DHCP
            5514 # UniFi syslog
          ];
        };
        briot = {
          allowedTCPPorts = [
            53 # DNS
            5060 # asterisk
            8072 # avaya-setup

            1704 # snapserver streaming
            1705 # snapserver control
          ];
          allowedUDPPorts = [
            53 # DNS
            67 # DHCP
            5060 # asterisk
            5353 # mDNS
          ];
        };
        brsrv = {
          allowedTCPPorts = [
            53 # DNS
          ];
          allowedUDPPorts = [
            53 # DNS
            67 # DHCP
            5353 # mDNS
          ];
        };
        brgst = {
          allowedTCPPorts = [
            53 # DNS
          ];
          allowedUDPPorts = [
            53 # DNS
            67 # DHCP
          ];
        };
      };
      filterForward = true;
      extraForwardRules = ''
        iifname brlan accept comment "from lan"
        oifname brlan ct state established,related accept comment "returning to lan"

        iifname briot oifname brsrv accept comment "from iot to srv"
        iifname brsrv oifname briot accept comment "from srv to iot"

        iifname wg oifname brsrv accept comment "from wg to srv"
        oifname brsrv ct state established,related accept comment "returning to wg"
      '';
    };
  };

  systemd.services.bind = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };

  systemd.services.wireguard-wg-peer-edwardh-alpha = {
    after = [ "bind.service" ];
    wants = [ "bind.service" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };

  services.radvd = {
    enable = true;
    config = ''
      interface brinf {
        AdvSendAdvert on;
        prefix fdae:a100:5f6a:1::/64 { };
      };
      interface brlan {
        AdvSendAdvert on;
        prefix fdae:a100:5f6a:10::/64 { };
      };
      interface briot {
        AdvSendAdvert on;
        prefix fdae:a100:5f6a:20::/64 { };
      };
      interface brsrv {
        AdvSendAdvert on;
        prefix fdae:a100:5f6a:30::/64 { };
      };
      interface brgst {
        AdvSendAdvert on;
        prefix fdae:a100:5f6a:40::/64 { };
      };
    '';
  };

  services.bind = {
    enable = true;
    # When ISP gets ipv6, enable this!
    ipv4Only = true;
    cacheNetworks = [
      # Allow recursive queries from localhost.
      "127.0.0.0/24"
      "::1/128"
      # Allow recursive queries from the local network.
      "172.27.0.0/16"
    ];
    zones."lan" = {
      master = true;
      # Only allow the 'lan' zone to be queried from localhost or the local network.
      allowQuery = [
        "127.0.0.0/24"
        "::1/128"
        "172.27.0.0/16"
      ];
      file = pkgs.writeText "lan.zone" ''
        $TTL 3600

        lan. IN SOA ns.lan. admin.lan. (
          2026102001 	; Serial, MUST be updated every change
          86400       ; Refresh period
          86400       ; Retry period
          86400       ; Expire time
          86400       ; Negative Cache TTL
        )

        lan. IN NS ns.lan.
        ns IN A 172.27.1.1
        ns IN A 172.27.10.1
        ns IN A 172.27.20.1
        ns IN A 172.27.30.1
        ns IN A 172.27.40.1

        alpha.gateway IN A 172.27.1.1
        alpha.gateway IN A 172.27.10.1
        alpha.gateway IN A 172.27.20.1
        alpha.gateway IN A 172.27.30.1
        alpha.gateway IN A 172.27.40.1

        desktop.edward IN A 172.27.10.10
        laptop.edward IN A 172.27.10.11

        alpha.rpi4 IN A 172.27.30.41 
        bravo.rpi4 IN A 172.27.30.42 
        alpha.rpi5 IN A 172.27.30.51 
        bravo.rpi5 IN A 172.27.30.52 
        charlie.rpi5 IN A 172.27.30.53 

        homeassistant IN A 172.27.20.10
      '';
    };
  };

  services.kea = {
    dhcp4 = {
      enable = true;
      settings = {
        interfaces-config.interfaces = [
          "brinf"
          "brlan"
          "briot"
          "brsrv"
          "brgst"
        ];
        lease-database = {
          name = "/var/lib/kea/dhcp4.leases";
          persist = true;
          type = "memfile";
        };
        option-def = [
          {
            name = "avaya";
            code = 242;
            space = "dhcp4";
            type = "string";
          }
        ];
        subnet4 = [
          {
            id = 1;
            pools = [ { pool = "172.27.1.2 - 172.27.1.254"; } ];
            subnet = "172.27.1.0/24";
            option-data = [
              {
                name = "routers";
                data = "172.27.1.1";
              }
              {
                name = "domain-name-servers";
                data = "172.27.1.1";
              }
            ];
            reservations = [
              {
                hostname = "u7-pro";
                hw-address = "28:70:4e:8b:98:91";
                ip-address = "172.27.1.5";
              }
            ];
          }
          {
            id = 10;
            pools = [ { pool = "172.27.10.2 - 172.27.10.254"; } ];
            subnet = "172.27.10.0/24";
            option-data = [
              {
                name = "routers";
                data = "172.27.10.1";
              }
              {
                name = "domain-name-servers";
                data = "172.27.10.1";
              }
            ];
            reservations = [
              {
                hostname = "edward-desktop";
                hw-address = "bc:f4:d4:82:6f:a9";
                ip-address = "172.27.10.10";
              }
              {
                hostname = "edward-laptop";
                hw-address = "34:02:86:2b:84:c3";
                ip-address = "172.27.10.11";
              }
              {
                hostname = "edward-phone";
                hw-address = "5a:35:ab:18:40:82";
                ip-address = "172.27.10.12";
              }
              {
                hostname = "edward-mac-mini";
                hw-address = "26:08:b6:4d:79:2c";
                ip-address = "172.27.10.13";
              }
            ];
          }
          {
            id = 20;
            pools = [ { pool = "172.27.20.2 - 172.27.20.254"; } ];
            subnet = "172.27.20.0/24";
            option-data = [
              {
                name = "routers";
                data = "172.27.20.1";
              }
              {
                name = "domain-name-servers";
                data = "172.27.20.1";
              }
            ];
            reservations = [
              {
                hostname = "homeassistant";
                hw-address = "9c:69:d3:a0:8c:7f";
                ip-address = "172.27.20.10";
              }
              {
                hostname = "hesketh-tv";
                hw-address = "a8:13:74:17:b6:18";
                ip-address = "172.27.20.11";
              }
              {
                hostname = "scuttlebug";
                hw-address = "4c:b9:ea:5a:4f:03";
                ip-address = "172.27.20.12";
              }
              {
                hostname = "sentinel";
                hw-address = "4c:b9:ea:58:81:22";
                ip-address = "172.27.20.13";
              }
              {
                hostname = "ps4";
                hw-address = "0c:fe:45:1d:e6:66";
                ip-address = "172.27.20.14";
              }
              {
                hostname = "officepi";
                hw-address = "00:0b:81:87:e5:5f";
                ip-address = "172.27.20.15";
              }
              {
                hostname = "charlie-charger";
                hw-address = "48:e7:29:18:6f:b0";
                ip-address = "172.27.20.16";
              }
              {
                hostname = "octo-cadlite";
                hw-address = "30:c9:22:19:70:14";
                ip-address = "172.27.20.17";
              }
              {
                hostname = "prusa-mk4";
                hw-address = "ec:64:c9:e9:97:9a";
                ip-address = "172.27.20.21";
              }
              {
                hostname = "panasonic-bluray";
                hw-address = "24:78:23:01:57:b1";
                ip-address = "172.27.20.22";
              }
              {
                hostname = "edward-bedroom-phone";
                hw-address = "00:1b:4f:58:7f:cb";
                ip-address = "172.27.20.24";
                option-data = [
                  {
                    name = "avaya";
                    # Commas must be escaped by a double backslash ('\\') in kea.
                    data = "SIG=2\\,HTTPSRVR=avaya-setup.lan\\,HTTPPORT=8072";
                  }
                ];
              }
            ];
          }
          {
            id = 30;
            pools = [ { pool = "172.27.30.2 - 172.27.30.254"; } ];
            subnet = "172.27.30.0/24";
            option-data = [
              {
                name = "routers";
                data = "172.27.30.1";
              }
              {
                name = "domain-name-servers";
                data = "172.27.30.1";
              }
            ];
            reservations = [
              {
                hostname = "rpi5-alpha";
                hw-address = "2c:cf:67:94:37:82";
                ip-address = "172.27.30.51";
              }
              {
                hostname = "rpi5-bravo";
                hw-address = "2c:cf:67:94:38:23";
                ip-address = "172.27.30.52";
              }
              {
                hostname = "rpi5-charlie";
                hw-address = "d8:3a:dd:97:a9:c4";
                ip-address = "172.27.30.53";
              }
              {
                hostname = "rpi4-alpha";
                hw-address = "dc:a6:32:31:50:3b";
                ip-address = "172.27.30.41";
              }
              {
                hostname = "rpi4-bravo";
                hw-address = "e4:5f:01:11:a6:8e";
                ip-address = "172.27.30.42";
              }
            ];
          }
          {
            id = 40;
            pools = [ { pool = "172.27.40.2 - 172.27.40.254"; } ];
            subnet = "172.27.40.0/24";
            option-data = [
              {
                name = "routers";
                data = "172.27.40.1";
              }
              {
                name = "domain-name-servers";
                data = "172.27.40.1";
              }
            ];
          }
        ];
      };
    };
  };

  services.unifi = {
    enable = true;
    unifiPackage = pkgs.unifi;
    mongodbPackage = pkgs.mongodb-7_0;
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    settings = {
      server.allow-interfaces = [
        # Insecure, see NOTE in firewall config above.
        "ethernet5"

        "brlan"
        "briot"
        "brsrv"
      ];
      reflector.enable-reflector = true;
      publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
      };
    };
  };

  services.snapserver = {
    enable = true;

    settings = {
      http = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1780;
      };
      tcp-streaming = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1704;
      };
      tcp-control = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1705;
      };
      stream = {
        buffer = 800; # ms of buffering on clients before playback
        stream_buffer = 200; # ms of buffering for reading from streams
        codec = "pcm";
        sampleformat = "44100:32:2";
        send_to_muted = true;

        source = [
          "pipe:///run/snapserver/mpd?name=MPD"
          "process://${lib.getExe pkgs.librespot}?name=Spotify&params=--zeroconf-port=5354%20--backend=pipe%20--bitrate=320%20--format=S32%20--volume-ctrl=fixed%20--initial-volume=100%20--name=Snapcast%20--group"
        ];
      };
    };
  };

  services.mpd = {
    enable = true;
    dataDir = "/var/lib/mpd";

    settings = {
      bind_to_address = "any";
      port = 6600;

      audio_output = [
        {
          type = "fifo";
          name = "Snapcast";
          path = "/run/snapserver/mpd";
          format = "44100:32:2";
          mixer_type = "software";
        }
      ];
    };
  };

}
