{
  description = "Garzoncello: SICP per gradi, verso bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # Di bottega serve solo Ocra, i colori e i caratteri del sito.
  inputs.bottega = { url = "github:avit-io/bottega"; inputs.nixpkgs.follows = "nixpkgs"; };

  outputs = { self, nixpkgs, bottega, ... }:
    let
      # ponytail: solo x86_64-linux, come bottega; genAttrs sui sistemi quando serve.
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Il libro, libro/: Scribble. Ogni esempio è valutato mentre il sito si costruisce
      # (libro/lib.rkt), quindi un esempio rotto rompe il build.
      site = pkgs.runCommand "garzoncello-site" { nativeBuildInputs = [ pkgs.racket ]; } ''
        export HOME=$TMPDIR
        cp -r ${self}/libro libro && chmod -R u+w libro
        racket ${bottega.packages.${system}.bottega}/share/bottega/ocra/main.rkt css > ocra.css
        scribble --htmls ++style ocra.css ++style libro/stile.css --dest out libro/garzoncello.scrbl
        cp -r out/garzoncello $out
      '';
    in {
      packages.${system} = { inherit site; default = site; };
      checks.${system}.site = site;
      devShells.${system}.default = pkgs.mkShell { packages = [ pkgs.racket ]; };
    };
}
