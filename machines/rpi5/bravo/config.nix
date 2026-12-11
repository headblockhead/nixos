{ config, ... }: {
  networking.firewall.allowedTCPPorts = [
    config.services.radicle.node.listenPort
    config.services.radicle.httpd.listenPort

    config.services.prometheus.port
    config.services.prometheus.exporters.node.port
    config.services.grafana.settings.server.http_port

    config.services.mpd.settings.port
    config.services.snapserver.settings.http.port
    config.services.snapserver.settings.tcp-streaming.port
    config.services.snapserver.settings.tcp-control.port
  ];
}
