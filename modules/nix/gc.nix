{
  nix.gc = {
    automatic = true;
    persistent = false; # don't start garbage collection on boot if the last collection interval was missed.
    dates = "daily"; # run garbage collection daily.
    options = "-d"; # delete all old generations of profiles.
    randomizedDelaySec = "3h"; # random delay to (most likely) prevent all machines from doing gc at the same time.
  };
}
