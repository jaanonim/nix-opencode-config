{ pkgs, testHomes }:
let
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
