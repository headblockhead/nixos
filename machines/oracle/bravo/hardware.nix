{ lib, ... }:
{
  boot.initrd.systemd.repart.enable = true;
  boot.initrd.systemd.repart.device = "/dev/sda";
  systemd.repart.partitions."10-root".Type = "root";

  boot.loader.efi.canTouchEfiVariables = lib.mkForce false;
  zramSwap.enable = true;

  nixpkgs.hostPlatform = "x86_64-linux";
}
