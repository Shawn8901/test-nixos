{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.includes.printer.enable = lib.mkEnableOption "Enable printer configurations";

  config = lib.mkIf (config.includes.printer.enable) {

    nixpkgs.config.allowUnfreePackages = [ "epsonscan2" ];

    hardware.sane = {
      enable = true;
      extraBackends = [
        (pkgs.epsonscan2.override {
          withNonFreePlugins = true;
          withGui = true;
        })
      ];
    };

    services.printing = {
      enable = true;
      browsed.enable = false;
      listenAddresses = [ "localhost:631" ];
    };

    environment.systemPackages = with pkgs.kdePackages; [
      print-manager
      skanlite
    ];
  };
}
