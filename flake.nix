{
  description = "Typed HTML for Standard ML";

  inputs = {
    mlton-nix.url = "github:DzmingLi/mlton-nix";
    nixpkgs.follows = "mlton-nix/nixpkgs";
    calendar = {
      url = "github:DzmingLi/Calendar";
      flake = false;
    };
  };

  outputs = { mlton-nix, calendar, ... }:
    mlton-nix.lib.mkProject ({ pkgs, ... }: {
      name = "sml-html";
      src = mlton-nix.lib.smlSources {
        root = ./.;
        extra = [ "html.g" "html.l" ];
        exclude = [ "html.g.sml" "html.l.sml" ];
      };
      extraSources.Calendar = calendar.outPath;
      nativeBuildInputs = [ pkgs.smlnj ];
      prepare = ''
        ml-ulex html.l
        ml-antlr html.g
      '';
      executables.example = { name = "sml-html-example"; mlb = "example.mlb"; };
    });
}
