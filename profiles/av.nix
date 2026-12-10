{ config, lib, pkgs, ... }:
{
  imports = [ ../modules ];

  home = {
    username = lib.mkDefault (builtins.getEnv "USER");
    homeDirectory = lib.mkDefault (builtins.getEnv "HOME");
    stateVersion = "26.11";
  };

  assertions = [
    {
      assertion = config.home.username != "" && config.home.homeDirectory != "";
      message = "The AV profile needs USER and HOME: build homeConfigurations.mateusz with --impure.";
    }
    {
      assertion = config.home.username != "root";
      message = "Activate personal AV dotfiles as dev or coordinator, not root.";
    }
  ];

  av.opencode.enable = true;
  av.opencode.permissionProfile = lib.mkDefault "sandbox";
  av.shell.enable = true;

  # Ubuntu containers have no user systemd session. Do not manage OS services.
  systemd.user.enable = false;
  programs.man.enable = false;
  manual.manpages.enable = false;
  xdg.mime.enable = false;
  i18n.glibcLocales = pkgs.glibcLocales.override {
    allLocales = false;
    locales = [ "en_US.UTF-8/UTF-8" ];
  };
  news.display = "silent";
}
