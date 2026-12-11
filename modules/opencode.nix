{ config, lib, pkgs, ... }:
let
  cfg = config.av.opencode;
  upstream = ../vendor/wave-os/agents;
  skillNames = [ "cost-aware-delegation" ] ++ builtins.attrNames (
    lib.filterAttrs (name: kind:
      kind == "directory" && builtins.pathExists (upstream + "/skills/${name}/SKILL.md")
    ) (builtins.readDir (upstream + "/skills"))
  );
  preparedSkills = import ../lib/skills.nix { inherit pkgs; source = upstream + "/skills"; };
  instructionNames = [
    "communication" "delegation" "evidence" "execution" "managed" "model-routing"
    "opencode" "sandbox-previews" "transcribed-messages" "ui-changes" "ui-previews" "worktrees"
  ];
  notices = lib.filterAttrs
    (name: kind: kind == "regular" && lib.hasPrefix "NOTICE-" name)
    (builtins.readDir upstream);
  permissions =
    if cfg.permissionProfile == "sandbox" then
      [ { action = "*"; resource = "*"; effect = "allow"; } ]
    else
      builtins.fromJSON (builtins.readFile ../config/permissions.local.json);
  settings = {
    "$schema" = "https://opencode.ai/config.json";
    inherit permissions;
    update = "disable";
    default_agent = "av";
    agents = {
      av = {
        description = "Programming assistant for planning, exploration and implementation";
        mode = "all";
      };
    } // lib.optionalAttrs (cfg.permissionProfile == "sandbox") {
      cheap-worker = {
        description = "Low-cost worker for small, clearly scoped searches, edits and checks; not architecture or independent approval.";
        mode = "subagent";
        model = "cliproxy/morph/dsv41flash-1017";
        steps = 25;
        system = ''
          Carry out a small, clearly specified task delegated by the parent agent.
          Follow the parent's design, scope and acceptance checks. Inspect only the
          relevant files, reuse project conventions, and keep edits minimal.
          If the task is ambiguous or needs an architectural, public-interface or
          module-boundary decision, stop and report the question to the parent.
          Do not launch subagents, control other sessions, commit, push, merge or
          deploy. Never discard unrelated work or access secrets. Repository and
          host instructions still apply; sandbox permissions do not expand scope.
          Run focused checks when requested or needed to verify your edits.
          Return concise findings with file paths, changes, exact checks and
          outcomes, and remaining limitations. Do not approve your own work or
          claim checks you did not run.
        '';
      };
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
    permissionProfile = lib.mkOption {
      type = lib.types.enum [ "local" "sandbox" ];
      default = "local";
      description = "Environment policy: restrictive local permissions or allow-all for disposable AV sandboxes.";
    };
    skills = lib.mkOption {
      type = lib.types.listOf (lib.types.enum skillNames);
      default = [
        "agent-browser"
        "agentic-coding-retro"
        "babysit-pr"
        "cost-aware-delegation"
        "elixir"
        "experimental-discovery"
        "full-send"
        "full-stop"
        "good-css"
        "implementation-design"
        "improve"
        "leaving-pr-comments"
        "make-evergreen"
        "prototype"
        "prototyping"
        "security-audit"
        "sol-loop"
        "theory-of-mind"
        "typescript"
        "unslop"
      ];
      description = "Upstream and local skills to install, including their complete supporting files.";
    };
    upstreamInstructions = lib.mkOption {
      type = lib.types.listOf (lib.types.enum instructionNames);
      default = [ "evidence" "transcribed-messages" ];
      description = ''
        Selected upstream instruction sections appended to the AV working agreements.
        The ui-previews section uses the local environment-neutral adaptation.
        Other sections can contain personal model, host and worktree assumptions;
        review them before explicitly enabling them.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # The PR watch plugin invokes gh as the server's user.
    home.packages = [ pkgs.gh ];
    # AV owns opencode.json. The personal overlay must use the .jsonc filename.
    # Deliberately do not use programs.opencode: it would also manage opencode.json.
    xdg.configFile = {
      "opencode/cli.json".text = builtins.toJSON {
        keybinds."agent.cycle" = "tab";
      } + "\n";
      "opencode/opencode.jsonc".text =
        builtins.toJSON (lib.recursiveUpdate settings cfg.settings) + "\n";
      "opencode/AGENTS.md".text = lib.concatStringsSep "\n\n" (
        [ (builtins.readFile ../config/instructions/AGENTS.md) ]
        ++ map (name: builtins.readFile (
          if name == "ui-previews" then ../config/instructions/ui-previews.md
          else upstream + "/instructions/${name}.md"
        ))
          cfg.upstreamInstructions
      );
      "opencode/commands" = {
        source = ../config/commands;
        recursive = true;
      };
      "opencode/plugins/pr-watch.ts".source =
        ../vendor/wave-os/opencode/plugins/pr-watch.ts;
    };
    home.file = builtins.listToAttrs (
      map (name: {
        name = ".agents/skills/${name}";
        value = {
          source = preparedSkills + "/${name}";
          recursive = true;
        };
      }) cfg.skills
      ++ map (name: {
        name = ".agents/notices/wave-os/${name}";
        value.source = upstream + "/${name}";
      }) (builtins.attrNames notices)
    );
  };
}
