{ accounts, ... }:
{
  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/docker";
      user = "root";
      group = "root";
      mode = "710";
    }
  ];
  virtualisation.docker = {
    enable = true;
    storageDriver = "btrfs";
  };
  users.users = builtins.mapAttrs (n: v: {
    extraGroups = (if v.superuser then [ "docker" ] else [ ]);
  }) accounts;
}
