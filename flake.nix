{
  description = "Garzoncello: SICP per gradi, in Emacs Lisp con Racket accanto, verso bottega";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  # Di bottega servono i sorgenti del linguaggio, che gli ultimi capitoli del libro usano davvero;
  # di Ocra quelli per i colori del sito. Non servono i loro flake.
  inputs.bottega = { url = "github:avit-io/bottega"; flake = false; };
  inputs.ocra = { url = "github:avit-io/ocra"; flake = false; };

  outputs = { self, nixpkgs, bottega, ocra, ... }:
    let
      # ponytail: solo x86_64-linux, come bottega; genAttrs sui sistemi quando serve.
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Il libro, libro/*.org, e chi ne valuta gli esempi, tools/libro.el.
      source = pkgs.lib.fileset.toSource {
        root = ./.;
        fileset = pkgs.lib.fileset.unions [ ./libro ./tools ];
      };

      # Emacs per gli esempi in Emacs Lisp, Racket per quelli che gli stanno accanto.
      tools = [ pkgs.emacs-nox pkgs.racket ];

      # Gli esempi: ogni risposta scritta sotto un esempio è quella che Emacs e Racket danno ora,
      # e nessun nome definito dal libro è già di Emacs. Una risposta che non torna ferma il check,
      # e dice dove: il libro non può allontanarsi dal codice.
      libro = pkgs.runCommand "garzoncello-libro" { nativeBuildInputs = tools; } ''
        export HOME=$TMPDIR BOTTEGA=${bottega}
        cp -r ${source} src && chmod -R u+w src && cd src
        emacs --batch -Q -l tools/libro.el -f garzoncello-libro-check
        touch $out
      '';

      # Il sito: Org esportato in HTML, nei colori di Ocra. Non valuta niente; lo fa il check.
      site = pkgs.runCommand "garzoncello-site" { nativeBuildInputs = [ pkgs.emacs-nox ]; } ''
        export HOME=$TMPDIR
        cp -r ${source} src && chmod -R u+w src && cd src
        mkdir -p _site
        emacs --batch -Q -L ${ocra}/lisp -l ocra -f ocra-batch css > _site/ocra.css
        emacs --batch -Q -l tools/libro.el -f garzoncello-libro-site
        cp -r _site $out
      '';
    in {
      packages.${system} = { inherit site; default = site; };
      checks.${system} = { inherit libro site; };
      devShells.${system}.default = pkgs.mkShell { packages = tools; };
    };
}
