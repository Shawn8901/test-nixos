{ lib, moduleWithSystem, ... }:
let
  inherit (lib)
    mapAttrs
    ;

  generateModule =
    modulePathes:
    moduleWithSystem (
      { config }:
      { ... }:
      {
        imports = modulePathes;
      }
    );

  getLoadableModules =
    dir: (lib.filterAttrs (name: type: name != "default.nix") (builtins.readDir dir));

  listFilesInModuleDir =
    baseDir: moduleName: lib.attrNames (builtins.readDir "${toString baseDir}/${moduleName}");

  getFilesForModule =
    baseDir: fileType: moduleName:
    if fileType == "directory" then
      map (name: "${toString baseDir}/${moduleName}/${name}") (listFilesInModuleDir baseDir moduleName)
    else
      [ "${toString baseDir}/${moduleName}" ];

in
mapAttrs (moduleName: fileType: generateModule (getFilesForModule ./. fileType moduleName)) (
  getLoadableModules ./.
)
