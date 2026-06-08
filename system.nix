let
  sources = import ./npins;
  nixosSystem = import "${sources.nixpkgs.outPath}/nixos/lib/eval-config.nix";
  lib = import (sources.nixpkgs.outPath + "/lib");

  mkSystem =
    system: hostName:
    lib.attrsets.genAttrs [ hostName ] (
      hostName:
      nixosSystem {
        inherit system;
        specialArgs = { inherit sources; };
        modules = [
          ./hosts/${hostName}/configuration.nix
          "${sources.impermanence.outPath}/nixos.nix"
          "${sources.home-manager.outPath}/nixos"
          "${sources.sops-nix.outPath}/modules/sops"
          ./modules
          (
            { config, ... }:
            {
              nix.nixPath = [ "nixpkgs=${sources.nixpkgs}" ];
              networking.hostId = builtins.substring 0 8 (
                builtins.hashString "md5" "${config.networking.hostName}"
              );
            }
          )
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                {
                  imports = [ "${sources.sops-nix.outPath}/modules/home-manager/sops.nix" ];
                }
              ];
            };
          }
        ];
      }
    );
in

mkSystem "x86_64-linux" "pointalpha"
// mkSystem "x86_64-linux" "tank"
// mkSystem "aarch64-linux" "watchtower"
