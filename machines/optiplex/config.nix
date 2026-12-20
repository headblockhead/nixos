{ config, pkgs, ... }:
let
  armUid = 1001;
  armGid = 1001;
  base = "/persist/arm";
in
{
  users.groups.arm.gid = armGid;
  users.users.arm = {
    uid = armUid;
    group = "arm";
    isSystemUser = true;
    home = "${base}/home";
  };

  systemd.tmpfiles.rules = [
    "d ${base}         0755 arm arm -"
    "d ${base}/home    0755 arm arm -"
    "d ${base}/music   0755 arm arm -"
    "d ${base}/logs    0755 arm arm -"
    "d ${base}/media   0755 arm arm -"
    "d ${base}/config  0755 arm arm -"
  ];

  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  virtualisation.oci-containers.containers.arm = {
    image = "automaticrippingmachine/automatic-ripping-machine:latest";
    ports = [ "8080:8080" ];
    environment = {
      ARM_UID = toString armUid;
      ARM_GID = toString armGid;
      TZ = "Europe/London";
    };
    volumes = [
      "${base}/home:/home/arm"
      "${base}/music:/home/arm/music"
      "${base}/logs:/home/arm/logs"
      "${base}/media:/home/arm/media"
      "${base}/config:/etc/arm/config"
    ];
    extraOptions = [
      "--privileged"
      "--device=/dev/sr0:/dev/sr0"
      "--device=/dev/sg0:/dev/sg0"
    ];
  };
}
