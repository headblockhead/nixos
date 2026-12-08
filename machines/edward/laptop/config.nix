{ pkgs, ... }:
{
  services.openssh.openFirewall = true;
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  services.flatpak.enable = true;

  services.printing = {
    enable = true;
    drivers = [
      (pkgs.writeTextDir "share/cups/model/sharp-bp-80C70.ppd" (builtins.readFile ./80C70.ppd))
    ];
  };

  networking.firewall = {
    allowedUDPPorts = [ 50110 ];
    allowedUDPPortRanges = [
      {
        from = 50120;
        to = 50123;
      }
    ];
  };

  # Do not sleep on lid close when docked/plugged in.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  environment.systemPackages = [
    pkgs.ardour
    pkgs.x32edit
    pkgs.obsidian
    pkgs.vanilla-wiiu
  ];

  programs.ssh = {
    # Redirect SSH connections to GitHub to port 443, to get around firewall.
    extraConfig = ''
      Host github.com
        Hostname ssh.github.com
        Port 443
        User git
    '';
  };

  networking.hosts = {
    "crosscountrywifi.co.uk" = [ "192.168.200.1" ];
  };
}
