{ pkgs, ... }:
{
  # For OBS virtual camera.
  #boot.extraModulePackages = with config.boot.kernelPackages; [
  #v4l2loopback
  #];
  environment.systemPackages = with pkgs; [
    # Audio
    euphonica
    spotify
    audacity
    easyeffects
    qpwgraph
    obs-studio
    gimp
    inkscape
    musescore
  ];
}
