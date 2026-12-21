{ config, accounts, ... }:
{
  environment.persistence."/persist".directories = [
    {
      directory = config.services.jellyfin.dataDir;
      user = config.users.users.jellyfin.name;
      group = config.users.users.jellyfin.group;
      mode = "750";
    }
  ];

  # Grant all accounts access to the jellyfin folder.
  users.users = builtins.mapAttrs (n: v: {
    extraGroups = [ config.users.users.jellyfin.group ];
  }) accounts;

  systemd.tmpfiles.rules = [
    "d ${config.services.jellyfin.dataDir}/media 750 jellyfin jellyfin -"
  ];

  services.jellyfin = {
    enable = true;
    hardwareAcceleration = {
      enable = true;
      device = "/dev/dri/renderD128";
    };
  };
}
