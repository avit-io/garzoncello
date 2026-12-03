# Garzoncello

Un apprendistato: *Structure and Interpretation of Computer Programs* per gradi, in italiano, con
gli esempi in Racket. Segue il percorso di SICP con passo più corto, si ferma su come è costruita
la macchina eval/apply e su che cosa distingue Lisp dagli altri linguaggi, e finisce alle porte di
[bottega](https://github.com/avit-io/bottega).

Il garzoncello era l'ultimo arrivato in bottega: macinava i colori prima di toccare il pennello.

## Come si costruisce

Serve [Nix](https://nixos.org) con i flake.

```
nix build .#site        # il libro, in result/index.html
nix develop             # Racket, per provare gli esempi al prompt
```

Il libro è in `libro/`, in [Scribble](https://docs.racket-lang.org/scribble/). Ogni esempio è
valutato mentre il sito si costruisce (`libro/lib.rkt`): un esempio che solleva un errore ferma il
build, così il testo non si allontana dal codice.

L'indice dei capitoli, scritti e da scrivere, è in `libro/garzoncello.scrbl`.

## Licenza

[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), la stessa di SICP, di Harold
Abelson e Gerald Jay Sussman con Julie Sussman, di cui questo libro segue il percorso. La prosa è
originale e gli esempi sono riscritti.
