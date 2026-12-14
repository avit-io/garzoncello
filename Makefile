# Garzoncello: il libro è in libro/*.org, gli esempi li valuta tools/libro.el.
#   make libro    ricalcola le risposte sotto gli esempi e le scrive nei capitoli
#   make check    controlla che le risposte scritte siano quelle che Emacs e Racket danno ora
#   make sito     il sito in _site/, nei colori di Ocra
# Gli ultimi capitoli usano bottega: i suoi sorgenti in BOTTEGA (di solito ../bottega).
# I colori del sito sono di Ocra: i suoi sorgenti Lisp in OCRA (di solito ../ocra/lisp).
# Con Nix: nix flake check fa check e sito da zero; nix develop dà Emacs e Racket.

EMACS   ?= emacs
BOTTEGA ?= ../bottega
OCRA    ?= ../ocra/lisp
export BOTTEGA
BATCH    = $(EMACS) --batch -Q -l tools/libro.el

libro:
	$(BATCH) -f garzoncello-libro-update

check:
	$(BATCH) -f garzoncello-libro-check

sito:
	mkdir -p _site
	$(EMACS) --batch -Q -L $(OCRA) -l ocra -f ocra-batch css > _site/ocra.css
	$(BATCH) -f garzoncello-libro-site

.PHONY: libro check sito
