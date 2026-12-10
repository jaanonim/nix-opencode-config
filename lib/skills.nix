{ pkgs, source }:

# Keep upstream snapshots intact; both installation paths use the same fix.
pkgs.runCommand "opencode-skills" { } ''
  cp -R ${source} "$out"
  chmod u+w "$out/project-memory" "$out/project-memory/SKILL.md"
  substituteInPlace "$out/project-memory/SKILL.md" \
    --replace-fail 'description:' 'description: >-'
''
