{ pkgs ? import <nixpkgs> { }
, smlnj ? pkgs.smlnj
, calendarSrc ? pkgs.fetchFromGitHub {
    owner = "DzmingLi";
    repo = "Calendar";
    rev = "cea72c52f014d0754f95fd01cdbf22d0f34e9cc9";
    hash = "sha256-OMhZX/4YcAoxYpvv8zlOHr1hok8sNMeb6a/MIC6T/SA=";
  }
}:
let
  inherit (pkgs) lib;
  calendar = if builtins.isPath calendarSrc then lib.cleanSource calendarSrc else calendarSrc;
  src = lib.cleanSourceWith {
    src = ./.;
    filter = path: type:
      let file = baseNameOf path;
      in type == "regular" && (
        builtins.elem file [ "html.g" "html.l" "html-lib.mlb" "example.mlb" ]
        || (lib.hasSuffix ".sml" file && !(builtins.elem file [ "html.g.sml" "html.l.sml" ]))
      );
  };

  html = pkgs.runCommand "sml-html" {
    # Expose the same sibling layout to mlton-nix consumers.
    passthru.sources = {
      sml-html = "${html}/sml-html";
      Calendar = "${calendar}";
    };
  } ''
    mkdir -p "$out/sml-html"
    ln -s ${calendar} "$out/Calendar"
    cd "$out/sml-html"
    cp ${src}/* .
    ${smlnj}/bin/ml-ulex html.l
    ${smlnj}/bin/ml-antlr html.g
  '';
in html
