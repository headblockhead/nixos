{
  description = "NixOS configuration for my desktops, laptops, and local network.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-2605.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";
    nixos-raspberrypi.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko/master";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    agenix.url = "github:ryantm/agenix/main";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
    nixos-mailserver.url = "gitlab:simple-nixos-mailserver/nixos-mailserver/nixos-26.11";
    nixos-mailserver.inputs.nixpkgs.follows = "nixpkgs";
    impermanence.url = "github:nix-community/impermanence/master";
    impermanence.inputs.nixpkgs.follows = "nixpkgs";

    edwardh-dev.url = "git+https://seed.edwardh.dev/rad:zudXi8ABTLpwYLAce7NR8KntbcZU";
    edwardh-dev.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, self, ... }@inputs:
    let
      explore =
        do: path:
        builtins.listToAttrs (
          builtins.filter (x: x != null) (
            nixpkgs.lib.mapAttrsToList (name: type: do { inherit name type; }) (builtins.readDir path)
          )
        );

      findFiles =
        do: path:
        explore (
          element:
          let
            elementPath = path + "/${element.name}";
          in
          if element.type == "directory" then
            nixpkgs.lib.nameValuePair element.name (findFiles do elementPath)
          else if nixpkgs.lib.hasSuffix ".nix" element.name then
            nixpkgs.lib.nameValuePair (nixpkgs.lib.removeSuffix ".nix" element.name) (do elementPath)
          else
            null
        ) path;

      findDirectories =
        do: path:
        explore (
          element:
          let
            elementPath = path + "/${element.name}";
          in
          if builtins.pathExists (elementPath + "/default.nix") then
            nixpkgs.lib.nameValuePair element.name (do elementPath)
          else if element.type == "directory" then
            nixpkgs.lib.nameValuePair element.name (findDirectories do elementPath)
          else
            null
        ) path;

      flatten =
        prefix: set:
        nixpkgs.lib.concatMapAttrs (
          name: value:
          let
            key = if prefix == "" then name else "${prefix}-${name}";
          in
          if builtins.isPath value then { ${key} = value; } else flatten key value
        ) set;

      findConfigurations =
        do: path:
        nixpkgs.lib.mapAttrs (name: value: do { inherit name value; }) (
          flatten "" (findDirectories (p: p) path)
        );

      radicle-node =
        prev:
        (prev.radicle-node.override ({
          version = "1.12.0";
          srcHash = "sha256-hImYypRo+H3b5yqyvXPjBbZarmafm/Qo8LxgbJvhcLc=";
          cargoHash = "sha256-mxzNhildfyht1r2arIm8g3AhB/BLHFS2F6htaFGuH9E=";
        }));
    in
    rec {
      overlays = {
        override = (
          final: prev: {
            go-migrate = prev.go-migrate.overrideAttrs (oldAttrs: {
              tags = [ "postgres" ];
            });
          }
        );
        downgrade = (
          final: prev:
          let
            previousPkgs = import inputs.nixpkgs-2605 {
              system = prev.stdenv.hostPlatform.system;
              config = {
                inherit (prev.config) allowUnfreePackages permittedInsecurePackages;
              };
            };
          in
          {
            radicle-tui = previousPkgs.radicle-tui.override ({
              radicle-node = radicle-node prev;
            });
          }
        );
        replace = (
          final: prev: {
            librespot = prev.callPackage ./custom-packages/librespot/default.nix {
              withMDNS = true;
              withDNS-SD = true;
              withAvahi = true;
            };
            unifi = prev.callPackage ./custom-packages/unifi/default.nix { };
            radicle-node = radicle-node prev;
          }
        );
        fix = (final: prev: { });
      };

      nixosModules = findFiles (f: f) ./modules;

      nixosConfigurations = findConfigurations (
        { name, value }:
        import value {
          inherit inputs overlays nixosModules;
          hostName = name;
          reverseDomainName = builtins.replaceStrings [ "-" ] [ "." ] name;
          accounts = findFiles (f: import f) ./accounts;
        }
      ) ./machines;

      allNixosConfigurations =
        nixpkgs.legacyPackages.x86_64-linux.linkFarmFromDrvs "allNixosConfigurations"
          (nixpkgs.lib.mapAttrsToList (name: value: value.config.system.build.toplevel) nixosConfigurations);
    };
}
