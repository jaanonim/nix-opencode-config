{ pkgs, testHomes }:
let
  upstream = ../vendor/wave-os/agents;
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
    in
    assert !(files ? ".config/opencode/opencode.json");
    assert !(settings ? providers);
    assert !(settings ? mcp);
    assert !(settings ? plugins);
    assert !(settings ? experimental);
    assert !(settings ? model);
    assert home.config.systemd.user.enable == false;
    assert countFiles upstream == 148;
    assert builtins.length home.config.av.opencode.skills == 11;
    assert !(files ? ".agents/skills/camofox-browser");
    assert !(files ? ".agents/skills/improve");
    assert builtins.pathExists (files.".agents/skills/typescript".source + "/references/stack.md");
    assert builtins.pathExists (files.".agents/skills/good-css".source + "/references/layout.md");
    assert builtins.pathExists (files.".agents/skills/unslop".source + "/references/refs/meadow-3d.webp");
    assert builtins.pathExists (files.".agents/skills/security-audit".source + "/validate-findings.cjs");
    assert files ? ".agents/notices/wave-os/NOTICE-unslop.md";
    assert pkgs.lib.hasInfix "# Evidence and source links"
      home.config.xdg.configFile."opencode/AGENTS.md".text;
    pkgs.runCommand "av-dotfiles-${name}" {
      nativeBuildInputs = [ pkgs.zsh ];
    } ''
      # Building both profiles also checks all Home Manager assertions.
      test -x ${home.activationPackage}/activate
      zsh -n ${home.config.av.shell.promptFile}
      touch "$out"
    '';
in
pkgs.lib.mapAttrs checkHome testHomes
