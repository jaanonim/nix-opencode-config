{ pkgs, source }:
let
  excluded = [ "project-memory" "camofox-browser" "delegation" ];
  entries = builtins.readDir source;
  names = builtins.filter
    (name: entries.${name} == "directory" && !(builtins.elem name excluded))
    (builtins.attrNames entries);
  overrides = ../config/skills;
in
# Apply the same exclusions and local entrypoints to both upstream sources.
pkgs.runCommand "opencode-skills" { } ''
  mkdir -p "$out"
  ${builtins.concatStringsSep "\n" (map (name: ''
    cp -R ${source}/${name} "$out/${name}"
  '') names)}
  cp -R ${overrides}/cost-aware-delegation "$out/cost-aware-delegation"
  ${builtins.concatStringsSep "\n" (map (name: ''
    chmod u+w "$out/${name}/SKILL.md"
    cp ${overrides}/${name}/SKILL.md "$out/${name}/SKILL.md"
  '') [
    "agent-browser" "agentic-coding-retro"
    "implementation-design" "make-evergreen" "theory-of-mind"
    "full-send" "full-stop" "babysit-pr"
  ])}
''
