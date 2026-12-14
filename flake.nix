{
  description = "MySkills: skill e agent per Claude Code e OpenCode";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # Modulo home-manager: installa skill, agent e AGENTS.md in ~/.config/opencode.
      homeManagerModules.opencode = import ./nix/hm-module.nix self;
      homeManagerModules.default = self.homeManagerModules.opencode;

      checks = forAllSystems (pkgs: {
        # Frontmatter, profili, permessi degli agent, lunghezza di AGENTS.md.
        validate = pkgs.runCommand "myskills-validate"
          { nativeBuildInputs = [ (pkgs.python3.withPackages (ps: [ ps.pyyaml ])) ]; }
          ''
            cp -r ${self} src && chmod -R u+w src
            python3 src/scripts/validate.py
            touch $out
          '';

        shellcheck = pkgs.runCommand "myskills-shellcheck"
          { nativeBuildInputs = [ pkgs.shellcheck ]; }
          ''
            shellcheck ${self}/install-opencode.sh
            touch $out
          '';

        # Valuta il modulo con opzioni di esempio e controlla i file generati.
        hm-module = import ./nix/hm-module-test.nix { inherit pkgs self; };
      });

      formatter = forAllSystems (pkgs: pkgs.nixpkgs-fmt);
    };
}
