{ config, inputs, ... }:
{
  imports = [
    "${inputs.self.outPath}/modules/services/postgresql.nix"
  ];

  environment.persistence."/persist".directories = [
    {
      directory = config.services.immich.mediaLocation;
      user = config.users.users.immich.name;
      group = config.users.users.immich.group;
      mode = "750";
    }
  ];

  services.immich = {
    enable = true;
    host = "";
    settings = {
      server.externalDomain = "https://immich.edwardh.dev";
    };
  };
}
