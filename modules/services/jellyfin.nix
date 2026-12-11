{ config, ... }:
{

  environment.persistence."/persist".directories = [
    {
      directory = config.services.jellyfin.dataDir;
      user = config.users.users.jellyfin.name;
      group = config.users.users.jellyfin.group;
      mode = "750";
    }
  ];

  services.jellyfin = {
    enable = true;
    hardwareAcceleration = {
      enable = true;
      device = "/dev/dri/renderD128";
    };
  };
}
