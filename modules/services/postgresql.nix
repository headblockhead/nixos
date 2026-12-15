{ config, ... }:
{
  services.postgresql.enable = true;

  environment.persistence."/persist".directories = [
    {
      directory = config.services.postgresql.dataDir;
      user = config.users.users.postgres.name;
      group = config.users.users.postgres.group;
      mode = "750";
    }
  ];
}
