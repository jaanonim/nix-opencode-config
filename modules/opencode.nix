{ config, lib, ... }:
let
  cfg = config.av.opencode;
  settings = {
    "$schema" = "https://opencode.ai/config.json";
    update = "disable";
    default_agent = "av";
    agents.av = {
      description = "Programming assistant for planning, exploration and implementation";
      mode = "all";
    };
  } // lib.optionalAttrs (cfg.model != null) {
    model = cfg.model;
  };
in
{
  options.av.opencode = {
    enable = lib.mkEnableOption "personal OpenCode configuration (without installing OpenCode)";
    model = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional default provider/model; null preserves the infrastructure default.";
    };
    settings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "Additional personal OpenCode settings. Never put secrets in Nix configuration.";
    };
  };

  config = lib.mkIf cfg.enable {
    # AV owns opencode.json. The personal overlay must use the .jsonc filename.
    # Deliberately do not use programs.opencode: it would also manage opencode.json.
    xdg.configFile = {
      "opencode/opencode.jsonc".text =
        builtins.toJSON (lib.recursiveUpdate settings cfg.settings) + "\n";
      "opencode/AGENTS.md".source = ../config/instructions/AGENTS.md;
      "opencode/commands" = {
        source = ../config/commands;
        recursive = true;
      };
    };
    home.file.".agents/skills" = {
      source = ../config/skills;
      recursive = true;
    };
  };
}
