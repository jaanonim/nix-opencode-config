{ pkgs, mkHome, localConfig, localHome, upstreamSkills, permissionPolicy }:
let
  upstream = ../vendor/wave-os/agents;
  vendorSkills = import ../lib/skills.nix { inherit pkgs; source = upstream + "/skills"; };
  previewInstructions = (mkHome [
    {
      home = { username = "dev"; homeDirectory = "/home/dev"; };
      av.opencode.upstreamInstructions = [ "ui-previews" ];
    }
  ]).config.xdg.configFile."opencode/AGENTS.md".text;
  testHomes = pkgs.lib.mapAttrs (username: homeDirectory: mkHome [
    { home = { inherit username homeDirectory; }; }
  ]) {
    dev = "/home/dev";
    coordinator = "/var/lib/coordinator";
  };
  countFiles = path:
    let entries = builtins.readDir path;
    in builtins.foldl' (total: name:
      total + (if entries.${name} == "directory" then countFiles (path + "/${name}") else 1)
    ) 0 (builtins.attrNames entries);
  checkHome =
    name: home:
    let
      files = home.config.home.file;
      overlay = home.config.xdg.configFile."opencode/opencode.jsonc";
      settings = builtins.fromJSON overlay.text;
      cli = builtins.fromJSON home.config.xdg.configFile."opencode/cli.json".text;
    in
    assert !(files ? ".config/opencode/opencode.json");
    assert !(settings ? providers);
    assert !(settings ? mcp);
    assert !(settings ? plugins);
    assert !(settings ? experimental);
    assert !(settings ? model);
    assert settings.agents."cheap-worker".mode == "subagent";
    assert settings.agents."cheap-worker".model == "cliproxy/morph/dsv41flash-1017";
    assert home.config.av.opencode.permissionProfile == "sandbox";
    assert settings.permissions == [ { action = "*"; resource = "*"; effect = "allow"; } ];
    assert cli.keybinds."agent.cycle" == "tab";
    assert home.config.systemd.user.enable == false;
    assert countFiles upstream == 143;
    assert home.config.av.opencode.skills == [
      "agent-browser" "agentic-coding-retro" "babysit-pr" "cost-aware-delegation" "elixir"
      "experimental-discovery" "full-send" "full-stop" "good-css"
      "implementation-design" "improve" "leaving-pr-comments" "make-evergreen"
      "prototype" "prototyping" "security-audit" "sol-loop" "theory-of-mind"
      "typescript" "unslop"
    ];
    assert !(files ? ".agents/skills/camofox-browser");
    assert files ? ".agents/notices/wave-os/NOTICE-unslop.md";
    assert pkgs.lib.hasInfix "# Evidence and source links"
      home.config.xdg.configFile."opencode/AGENTS.md".text;
    assert !(pkgs.lib.hasInfix "wave-os" home.config.xdg.configFile."opencode/AGENTS.md".text);
    assert pkgs.lib.hasInfix (builtins.readFile ../config/instructions/ui-previews.md) previewInstructions;
    assert !(pkgs.lib.hasInfix "wave-os" previewInstructions);
    assert !(pkgs.lib.hasInfix "wave.exposed" previewInstructions);
    pkgs.runCommand "av-dotfiles-${name}" {
      nativeBuildInputs = [ pkgs.zsh ];
    } ''
      # Building both profiles also checks all Home Manager assertions.
      test -x ${home.activationPackage}/activate
      test -x ${home.config.home.path}/bin/gh
      cmp ${home.config.xdg.configFile."opencode/plugins/pr-watch.ts".source} ${
        ../vendor/wave-os/opencode/plugins/pr-watch.ts
      }
      zsh -n ${home.config.av.shell.promptFile}
      test -f ${files.".agents/skills/typescript".source}/references/stack.md
      test -f ${files.".agents/skills/good-css".source}/references/layout.md
      test -f ${files.".agents/skills/unslop".source}/references/refs/meadow-3d.webp
      test -f ${files.".agents/skills/security-audit".source}/validate-findings.cjs
      ${builtins.concatStringsSep "\n" (map (skill:
        "cmp ${files.".agents/skills/${skill}".source}/SKILL.md ${vendorSkills}/${skill}/SKILL.md"
      ) home.config.av.opencode.skills)}
      touch "$out"
    '';
in
pkgs.lib.mapAttrs checkHome testHomes // {
  portable-instructions = pkgs.runCommand "opencode-portable-instructions-check" {
    nativeBuildInputs = [ pkgs.bun ];
  } ''
    bun ${./portable-instructions.mjs} ${localConfig} ${vendorSkills}
    touch "$out"
  '';
  config-policy = pkgs.runCommand "opencode-config-policy-check" {
    nativeBuildInputs = [ pkgs.bun ];
  } ''
    bun ${./config.mjs} ${localConfig} ${vendorSkills} ${permissionPolicy} ${
      builtins.toFile "sandbox-configs.json" (builtins.toJSON (
        pkgs.lib.mapAttrs (_: home:
          builtins.fromJSON home.config.xdg.configFile."opencode/opencode.jsonc".text
        ) testHomes
      ))
    }
    touch "$out"
  '';
  local-config =
    let
      agents = builtins.fromJSON (builtins.readFile ../config/agents.json);
      localSettings = builtins.fromJSON (builtins.readFile ../config/local.json);
      settings = builtins.fromJSON localHome.xdg.configFile."opencode/opencode.jsonc".text;
      skillNames = builtins.attrNames (
        pkgs.lib.filterAttrs (name: kind:
          kind == "directory" && !(builtins.elem name [ "project-memory" "camofox-browser" "delegation" ])
        ) (builtins.readDir upstreamSkills)
      ) ++ [ "cost-aware-delegation" ];
    in
    assert settings.default_agent == agents.default_agent;
    assert !(settings.agents ? cheap-worker);
    assert localHome.av.opencode.permissionProfile == "local";
    assert settings.permissions == builtins.fromJSON (builtins.readFile ../config/permissions.local.json);
    assert builtins.all (name: settings.agents.${name} == agents.agents.${name})
      (builtins.attrNames agents.agents);
    assert builtins.all (name: settings.${name} == localSettings.${name})
      (builtins.attrNames localSettings);
    pkgs.runCommand "av-opencode-local-config-check" { } ''
    test -s ${localConfig}/opencode.jsonc
    test -s ${localConfig}/cli.json
    test -s ${localConfig}/AGENTS.md
    test -f ${localConfig}/commands/grill-me.md
    cmp ${localConfig}/plugins/pr-watch.ts ${../vendor/wave-os/opencode/plugins/pr-watch.ts}
    cmp ${localConfig}/plugins/pr-watch.ts ${
      upstreamSkills + "/../../opencode/plugins/pr-watch.ts"
    }
    test ! -e ${localConfig}/.zshrc
    test ! -e ${localConfig}/opencode.json
    for skill in project-memory camofox-browser delegation; do
      test ! -e "${localConfig}/skills/$skill"
      test ! -e "${vendorSkills}/$skill"
    done
    ${builtins.concatStringsSep "\n" (map (name: ''
      cmp ${../config/skills}/${name}/SKILL.md ${localConfig}/skills/${name}/SKILL.md
      cmp ${../config/skills}/${name}/SKILL.md ${vendorSkills}/${name}/SKILL.md
    '') [
      "agent-browser" "agentic-coding-retro" "cost-aware-delegation"
      "implementation-design" "make-evergreen" "theory-of-mind"
      "full-send" "full-stop" "babysit-pr"
    ])}
    for skill in ${builtins.concatStringsSep " " skillNames}; do
      test -f "${localConfig}/skills/$skill/SKILL.md"
    done
    export OPENCODE_CONFIG_SOURCE=${localConfig}
    source ${../scripts/local-config.sh}
    test -d "$OPENCODE_CONFIG_DIR"
    test ! -L "$OPENCODE_CONFIG_DIR"
    test -f "$OPENCODE_CONFIG_DIR/opencode.jsonc"
    test -f "$OPENCODE_CONFIG_DIR/cli.json"
    test -f "$OPENCODE_CONFIG_DIR/commands/grill-me.md"
    cmp "$OPENCODE_CONFIG_DIR/plugins/pr-watch.ts" ${localConfig}/plugins/pr-watch.ts
    for skill in ${builtins.concatStringsSep " " skillNames}; do
      test -f "$OPENCODE_CONFIG_DIR/skills/$skill/SKILL.md"
    done
    printf '%s\n' '{"port":49374}' > "$OPENCODE_CONFIG_DIR/service.json.123.tmp"
    mv "$OPENCODE_CONFIG_DIR/service.json.123.tmp" "$OPENCODE_CONFIG_DIR/service.json"
    source ${../scripts/local-config.sh}
    test -f "$OPENCODE_CONFIG_DIR/service.json"
    test ! -L "$OPENCODE_CONFIG_DIR/service.json"
    grep -q '"port":49374' "$OPENCODE_CONFIG_DIR/service.json"
    touch "$out"
  '';
}
