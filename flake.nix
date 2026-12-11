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
    wave-skills = {
      url = "github:kosciak9/wave-os";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, home-manager, opencode-fork, wave-skills, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkHome = extraModules: home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./profiles/av.nix ] ++ extraModules;
      };

      upstreamSkills = wave-skills + "/modules/home/agents/skills";
      localHome = (mkHome [ ./profiles/local.nix ]).config;
      localConfig = import ./lib/local-config.nix {
        inherit pkgs;
        home = localHome;
        skills = upstreamSkills;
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

      packages.${system}.opencode-config = localConfig;

      devShells.${system}.local = pkgs.mkShell {
        packages = [
          pkgs.gh
          opencode-fork.packages.${system}.opencode
          opencode-fork.packages.${system}.opencode-desktop
        ];
        OPENCODE_CONFIG_SOURCE = "${localConfig}";
        shellHook = ''
          source ${./scripts/local-config.sh}
        '';
      };

      checks.${system} = import ./tests/checks.nix {
        inherit pkgs mkHome localConfig localHome upstreamSkills;
        permissionPolicy = opencode-fork + "/packages/core/src/permission/policy.ts";
      };
    };
}
