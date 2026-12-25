{ config, accounts, ... }:
let
  jellyfinDir = directory: {
    inherit directory;
    user = config.users.users.jellyfin.name;
    group = config.users.users.jellyfin.group;
    mode = "750";
  };
in
{
  environment.persistence."/persist".directories = [
    (jellyfinDir config.services.jellyfin.dataDir)
    # Cache must be made persistent to avoid filling the root tmpfs.
    (jellyfinDir config.services.jellyfin.cacheDir)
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
  };
}
