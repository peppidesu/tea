{
  description = "Haskell dev shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        let
          lib = nixpkgs.lib;
          filled = lib.genAttrs systems (
            system:
            (f (
              import nixpkgs {
                inherit system;
              }
            ))
          );
          flip =
            attrs:
            lib.zipAttrsWith (_inner: perOuter: lib.mergeAttrsList perOuter) (
              lib.mapAttrsToList (outer: inner: lib.mapAttrs (_: v: { ${outer} = v; }) inner) attrs
            );
        in
        flip filled;

    in
    forAllSystems (
      pkgs:
      let
        hp = pkgs.haskellPackages;
        # Add libraries here if the judge provides them (e.g. containers, vector).
        ghc = hp.ghcWithPackages (
          ps: with ps; [
            tasty
            tasty-hunit
          ]
        );
      in
      {
        devShells = {
          default = pkgs.mkShell {
            packages = [
              ghc
              hp.haskell-language-server
              hp.hlint
              hp.ormolu
              pkgs.wgo
            ];
          };
        };

        checks = {
          tasty = pkgs.runCommand "ghc-tests" { nativeBuildInputs = [ ghc ]; } ''
            cp -r ${self} src-copy
            cd src-copy
            runghc -isrc src/test.hs
            touch $out
          '';
        };
      }
    );
}
