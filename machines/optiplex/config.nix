{ config, ... }:
let
  armDir = name: {
    directory = "/var/lib/arm/${name}";
    user = config.users.users.arm.name;
    group = config.users.users.arm.group;
    mode = "750";
  };
in
{
  users.groups.arm.gid = 1001;
  users.users.arm = {
    uid = 1001;
    group = "arm";
    isSystemUser = true;
    home = "/var/lib/arm/home";
  };

  boot.kernelModules = [ "sg" ];

  environment.persistence."/persist".directories = [
    (armDir "")
    (armDir "home")
    (armDir "music")
    (armDir "logs")
    (armDir "media")
    (armDir "config")
  ];

  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  virtualisation.oci-containers.containers.arm = {
    image = "automaticrippingmachine/automatic-ripping-machine:latest";
    ports = [ "8080:8080" ];
    environment = {
      ARM_UID = "1001";
      ARM_GID = "1001";
      TZ = "Europe/London";
    };
    volumes = [
      "/var/lib/arm/home:/home/arm"
      "/var/lib/arm/music:/home/arm/music"
      "/var/lib/arm/logs:/home/arm/logs"
      "/var/lib/arm/media:/home/arm/media"
      "/var/lib/arm/config:/etc/arm/config"
    ];
    extraOptions = [
      "--privileged"
      "--device=/dev/sr0:/dev/sr0"
      "--device=/dev/sr1:/dev/sr1"
      "--device=/dev/sg1:/dev/sg1"
      "--device=/dev/sg2:/dev/sg2"
    ];
  };
}
