{
  sources,
  config,
  pkgs,
  ...
}:
let
  mimirPackages = import "${sources.mimir}/packages" { inherit pkgs; };
in
{
  imports = [
    "${sources.mimir}/nixos/module"
  ];

  sops.secrets.mimir-env = {
    owner = "mimir";
    group = "mimir";
  };
  services.stne-mimir = {
    enable = true;
    clientPackage = mimirPackages.mimir-client;
    package = mimirPackages.mimir;
    envFile = config.sops.secrets.mimir-env.path;
  };
}
