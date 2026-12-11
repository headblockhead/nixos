{
  inputs,
  overlays,
  nixosModules,
  hostName,
  reverseDomainName,
  accounts,
  ...
}:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = {
    inherit inputs hostName reverseDomainName;
    nixos-raspberrypi = inputs.nixos-raspberrypi;
    accounts = inputs.nixpkgs.lib.filterAttrs (
      username: account: builtins.elem username [ "headb" ]
    ) accounts;
    radicleAlias = "alpha.seed.edwardh.dev";
    radiclePublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBV3gnYcsqk2Cd5M6Tw08qTEZaTSigbZmO4jVdBTYjLu";
    radicleNodePort = 8775;
    grafanaAlias = "alpha.grafana.edwardh.dev";
  };
  modules = with nixosModules; [
    {
      system.stateVersion = "26.11";
      networking.hostName = hostName;
      nixpkgs = {
        config.permittedInsecurePackages = [
          "radicle-node-1.10.3"
        ];
        overlays = builtins.attrValues overlays;
      };
    }

    ./config.nix
    ../hardware.nix

    conf.en-gb
    conf.impermanence
    conf.passwordless
    conf.utility
    disko.rpi5
    nix.buildMachines
    nix.gc
    nix.optimise
    nix.registry
    nix.settings
    programs.fzf
    programs.zsh
    services.grafana
    services.immich
    services.jellyfin
    services.journald
    services.openssh
    services.prometheus.exporters.node
    services.prometheus.prometheus
    services.radicle
    services.tranquil-pds
    users.users
  ];
}
