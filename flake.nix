{
  description = "Personal OpenCode and Zsh dotfiles for Alergeek Ventures sandboxes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      mkHome = extraModules: home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./profiles/av.nix ] ++ extraModules;
      };
      testHomes = {
        dev = mkHome [ {
          home.username = "dev";
          home.homeDirectory = "/home/dev";
        } ];
        coordinator = mkHome [ {
          home.username = "coordinator";
          home.homeDirectory = "/var/lib/coordinator";
        } ];
      };
    in
    {
      homeModules = {
        default = import ./modules;
        opencode = import ./modules/opencode.nix;
        shell = import ./modules/shell.nix;
      };

      # av-dotfiles passes USER and HOME and builds this output with --impure.
      homeConfigurations.mateusz = mkHome [ ];

      checks.${system} = import ./tests/checks.nix {
        inherit pkgs testHomes;
      };
    };
}
