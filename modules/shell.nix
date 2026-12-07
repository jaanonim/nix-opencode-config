{ config, lib, pkgs, ... }:

let
  inherit (lib) mkIf mkOption types;
  cfg = config.av.shell;
in
{
  options.av.shell = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Enable the interactive Zsh shell configuration.";
    };

    promptFile = mkOption {
      type = types.path;
      default = ../config/p10k.zsh;
      description = "Powerlevel10k configuration file to source.";
    };
  };

  config = mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 10000000;
        save = 10000000;
        share = true;
        ignoreDups = true;
        ignoreAllDups = true;
        expireDuplicatesFirst = true;
        extended = true;
      };

      oh-my-zsh = {
        enable = true;
        theme = "";
        plugins = [
          "git"
          "rust"
          "python"
          "sudo"
          "fzf"
          "man"
        ];
      };

      plugins = [
        {
          name = "powerlevel10k";
          src = pkgs.zsh-powerlevel10k;
          file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
        }
      ];

      initContent = lib.mkMerge [
        (lib.mkOrder 500 ''
          if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
            source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
          fi
        '')
        (lib.mkOrder 1000 ''
          source ${lib.escapeShellArg (toString cfg.promptFile)}
        '')
      ];
    };

    home.file.".p10k.zsh".source = cfg.promptFile;

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [ "--cmd" "cd" ];
    };
  };
}
