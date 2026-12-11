{ config, accounts, ... }: {
  environment.persistence."/persist".directories = [
    {
      directory = config.services.mpd.dataDir;
      user = config.users.users.mpd.name;
      group = config.users.users.mpd.group;
      mode = "750";
    }
  ];

  # Grant all accounts access to the mpd folder.
  users.users = builtins.mapAttrs (n: v: {
    extraGroups = [ config.users.users.mpd.group ];
  }) accounts;

  services.snapserver.settings.stream.source = [
    "pipe:///run/mpd/snapfifo?name=mpd&mode=read"
  ];
  systemd.services.snapserver.wants = [ "mpd.service" ];
  systemd.services.snapserver.after = [ "mpd.service" ];

  services.mpd = {
    enable = true;
    openFirewall = false;

    settings = {
      bind_to_address = "any";
      port = 6600;

      audio_output = [
        {
          type = "fifo";
          name = "Snapcast";
          path = "/run/mpd/snapfifo";
          format = "44100:16:2";
          mixer_type = "software";
          always_on = true;
        }
      ];
    };
  };
}
