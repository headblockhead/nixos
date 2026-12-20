{ ... }:
{
  services.snapserver = {
    enable = true;
    openFirewall = false;

    settings = {
      http = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1780;
      };
      tcp-streaming = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1704;
      };
      tcp-control = {
        enabled = true;
        bind_to_address = "0.0.0.0";
        port = 1705;
      };
      stream = {
        buffer = 2000; # Size of buffer on clients for playback (milliseconds).
        stream_buffer = 10; # Size of buffer on server for source input (milliseconds).
        codec = "flac";
        sampleformat = "48000:32:2";
        send_to_muted = true;
        source = [ ]; # Sources are added by other modules, for example services.mpd.
      };
    };
  };
}
