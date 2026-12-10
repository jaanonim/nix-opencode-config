{
  description = "Personal OpenCode and Zsh dotfiles for Alergeek Ventures sandboxes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode-fork = {
      url = "git+https://github.com/Alergeek-Ventures/opencode?ref=ocfork/workspace-api&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, opencode-fork, ... }:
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
      # Reuse the module's evaluated files without activating Home Manager.
      # New commands, selected skills and instructions automatically enter the bundle.
      localHome = (mkHome [ {
        home.username = "dev";
        home.homeDirectory = "/home/dev";
        av.opencode.settings = pkgs.lib.recursiveUpdate
          (builtins.fromJSON (builtins.readFile ./config/agents.json))
          (builtins.fromJSON (builtins.readFile ./config/local.json));
      } ]).config;
      localConfig = pkgs.linkFarm "opencode-local-config" (
        pkgs.lib.mapAttrsToList (name: file: {
          name = pkgs.lib.removePrefix "opencode/" name;
          path = file.source;
        }) (pkgs.lib.filterAttrs (name: _: pkgs.lib.hasPrefix "opencode/" name)
          localHome.xdg.configFile)
        ++ pkgs.lib.mapAttrsToList (name: file: {
          name = pkgs.lib.removePrefix ".agents/" name;
          path = file.source;
        }) (pkgs.lib.filterAttrs (name: _: pkgs.lib.hasPrefix ".agents/" name)
          localHome.home.file)
      );
    in
    {
      homeModules = {
        default = import ./modules;
        opencode = import ./modules/opencode.nix;
        shell = import ./modules/shell.nix;
      };

      # av-dotfiles passes USER and HOME and builds this output with --impure.
      homeConfigurations.mateusz = mkHome [ ];

      packages.${system}.opencode-config = localConfig;

      devShells.${system}.local = pkgs.mkShell {
        packages = [
          opencode-fork.packages.${system}.opencode
          opencode-fork.packages.${system}.opencode-desktop
        ];
        OPENCODE_CONFIG_SOURCE = "${localConfig}";
        shellHook = ''
          source ${./scripts/local-config.sh}
        '';
      };

      checks.${system} = import ./tests/checks.nix {
        inherit pkgs testHomes localConfig localHome;
      };
    };
}
