{
  description = "AltCore - macOS Desktop Environment Replacements";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    coverflow = {
      url = "github:aspauldingcode/CoverFlowFinder";
      # Consume the flake's outputs directly
    };
  };

  outputs = { self, nixpkgs, coverflow }: 
    let
      supportedSystems = [ "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      pkgsFor = system: nixpkgs.legacyPackages.${system};
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = pkgsFor system;
        in
        {
          # Re-export coverflow from the fork's flake
          coverflow = coverflow.packages.${system}.default;
          
          default = self.packages.${system}.coverflow;
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
            buildInputs = [
              pkgs.clang
              pkgs.gnumake
            ];
          };
        }
      );
    };
}
