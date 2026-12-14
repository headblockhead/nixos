{
  config,
  inputs,
  reverseDomainName,
  ...
}:
{
  imports = [
    inputs.agenix.nixosModules.age
  ];

  age.secrets.kanidm.file = "${inputs.self.outPath}/secrets/${reverseDomainName}.kanidm.age";

  environment.persistence."/persist".directories = [
    {
      directory = config.services.kanidm.server.settings.db_path;
      user = config.users.users.kanidm.name;
      group = config.users.users.kanidm.group;
      mode = "755";
    }
  ];

  services.kanidm.server = {
    enable = true;
    settings = {
      role = "WriteReplicaNoUI";
      domain = "edwardh.dev";
      origin = "https://kanidm.edwardh.dev";
      tls_key = config.age.secrets.kanidm.path;
      # TODO!
    };
  };
}
