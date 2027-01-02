{ ... }:
{
  networking = {
    firewall.interfaces.ens5 = {
      allowedTCPPorts = [
        26 # SSH
      ];
    };
  };

  services.fail2ban = {
    enable = true;
    bantime = "8h";

    bantime-increment = {
      enable = true;
      rndtime = "30m";
      maxtime = "168h";
    };
    jails = {
      sshd.settings = {
        enabled = true;
        mode = "aggressive";
      };
    };
  };
}
