{
  description = "Typed HTML for Standard ML";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    calendar = {
      url = "github:DzmingLi/Calendar";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, calendar }:
    let
      forSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in {
      packages = forSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          src = pkgs.lib.cleanSourceWith {
            src = ./.;
            filter = path: type:
              let file = baseNameOf path;
              in type == "regular" && (
                builtins.elem file [ "html.g" "html.l" "html-lib.mlb" "example.mlb" ]
                || (pkgs.lib.hasSuffix ".sml" file && !(builtins.elem file [ "html.g.sml" "html.l.sml" ]))
              );
          };
          generated = pkgs.runCommand "sml-html-sources" { } ''
            mkdir -p "$out"
            cd "$out"
            cp ${src}/* .
            ${pkgs.smlnj}/bin/ml-ulex html.l
            ${pkgs.smlnj}/bin/ml-antlr html.g
          '';
          library = pkgs.linkFarm "sml-html" {
            Calendar = calendar.outPath;
            sml-html = generated;
          };
        in {
          default = library;
          example = pkgs.runCommand "sml-html-example" { } ''
            mkdir -p "$out/bin"
            ${pkgs.mlton}/bin/mlton -output "$out/bin/sml-html-example" ${library}/sml-html/example.mlb
          '';
        });

      checks = forSystems (system: { inherit (self.packages.${system}) example; });
      devShells = forSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in { default = pkgs.mkShell { packages = [ pkgs.mlton pkgs.smlnj ]; }; });
    };
}
