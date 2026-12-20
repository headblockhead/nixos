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
    accounts = inputs.nixpkgs.lib.filterAttrs (
      username: account: builtins.elem username [ "headb" ]
    ) accounts;
  };
  modules = with nixosModules; [
    {
      system.stateVersion = "26.05";
      networking.hostName = hostName;
      nixpkgs.overlays = builtins.attrValues overlays;
    }

    ./config.nix
    ./hardware.nix

    boot.loader.systemd-boot
    conf.en-gb
    conf.impermanence
    conf.passwordless
    conf.utility
    disko.optiplex
    hardware.enableRedistributableFirmware
    nix.gc
    nix.registry
    nix.settings
    programs.fzf
    programs.zsh
    services.journald
    services.openssh
    users.users
    virtualisation.docker
  ];
}
