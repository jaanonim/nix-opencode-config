{ lib, ... }:
{
  # Evaluation-only overlay on the AV profile; never activated on the local PC.
  home.username = "dev";
  home.homeDirectory = "/home/dev";

  av.opencode = {
    # The bundle supplies the complete upstream skill directory separately.
    skills = [ ];
    permissionProfile = "local";
    settings = lib.recursiveUpdate
      (builtins.fromJSON (builtins.readFile ../config/agents.json))
      (builtins.fromJSON (builtins.readFile ../config/local.json));
  };
}
