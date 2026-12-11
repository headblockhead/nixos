{ config, ... }: {
  networking.firewall.allowedTCPPorts = [
    config.services.radicle.node.listenPort
    config.services.radicle.httpd.listenPort

    config.services.prometheus.port
    config.services.prometheus.exporters.node.port
    config.services.grafana.settings.server.http_port

    config.services.tranquil-pds.settings.server.port
    config.services.immich.port
    8096 # Jellyfin
  ];
  networking.firewall.allowedUDPPorts = [
    7359 # Jellyfin
  ];
}
