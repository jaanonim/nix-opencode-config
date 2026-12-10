{ pkgs, home, skills }:
let
  inherit (pkgs) lib;
  filesUnder = prefix: files:
    lib.mapAttrsToList (name: file: {
      name = lib.removePrefix prefix name;
      path = file.source;
    }) (lib.filterAttrs (name: _: lib.hasPrefix prefix name) files);
  preparedSkills = import ./skills.nix { inherit pkgs; source = skills; };
in
# Bundle the module's evaluated files without activating Home Manager.
pkgs.linkFarm "opencode-local-config" (
  filesUnder "opencode/" home.xdg.configFile
  ++ filesUnder ".agents/" home.home.file
  ++ [ { name = "skills"; path = preparedSkills; } ]
)
