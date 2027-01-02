{ inputs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
  ];

  disko.devices = {
    disk.sda = {
      type = "disk";
      device = "/dev/sda";
      imageSize = "10G";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            label = "boot";
            type = "EF00";
            size = "2048M";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          btrfs = {
            label = "root";
            type = "8304";
            size = "100%";
            content = {
              type = "btrfs";
              subvolumes = {
                "/nix" = {
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/nix";
                };
                "/persist" = {
                  mountOptions = [
                    "compress=zstd"
                    "x-systemd.growfs"
                  ];
                  mountpoint = "/persist";
                };
                "/swap" = {
                  mountpoint = "/var/lib/swap";
                  swap.swapfile.size = "4G";
                };
              };
            };
          };
        };
      };
    };
    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = [
        "size=50%"
        "mode=755"
      ];
    };
  };

  disko.imageBuilder.imageFormat = "qcow2";
  fileSystems."/persist".neededForBoot = true;
}
