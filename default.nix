let
  sources = import ./npins;
  nixosSystem = import "${sources.nixpkgs.outPath}/nixos/lib/eval-config.nix";

  defaultImports = [
    "${sources.home-manager.outPath}/nixos"
    "${sources.sops-nix.outPath}/modules/sops"
    (
      { lib, moduleWithSystem, ... }:
      {
        imports = (import ./modules { inherit lib moduleWithSystem; });
      }
    )
  ];
in
{
  pointalpha = nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./hosts/pointalpha/configuration.nix
      { nix.nixPath = [ "nixpkgs=${sources.nixpkgs}" ]; }
      {
        imports = defaultImports ++ [ "${sources.impermanence.outPath}/nixos.nix" ];
      }
    ];
  };

}
