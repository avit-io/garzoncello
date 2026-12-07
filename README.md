# Garzoncello

Un apprendistato: *Structure and Interpretation of Computer Programs* per gradi, in italiano, con
gli esempi in Emacs Lisp e, accanto, in Racket. Segue il percorso di SICP con passo più corto, si
ferma su come è costruita la macchina eval/apply e su che cosa distingue Lisp dagli altri linguaggi,
e dove i due Lisp si separano (i numeri, i due registri dei nomi, le chiamate in coda, le due regole
per cercare un nome) si ferma a guardare perché. Finisce a [bottega](https://github.com/avit-io/bottega),
che è scritto in Emacs Lisp.

Il garzoncello era l'ultimo arrivato in bottega: macinava i colori prima di toccare il pennello.

## Come si legge

Dentro Emacs: il libro è in `libro/`, in Org, e comincia da [`libro/README.org`](libro/README.org).
Ogni esempio si valuta dove sta, con `C-c C-c`, dopo aver caricato una volta `tools/libro.el`
(`M-x load-file`), che insegna a Org a valutarli come al prompt di Emacs e di Racket. Oggi ci sono i capitoli 1–9; i capitoli 10–19 sono ancora
nell'edizione in Racket, sul ramo `main`.

## Come si costruisce

Serve Emacs, 29 o più recente, e Racket per gli esempi che gli stanno accanto; oppure
[Nix](https://nixos.org) con i flake, che li dà tutti e due.

```
make check              # le risposte scritte sotto gli esempi sono quelle che Emacs e Racket danno ora
make libro              # le ricalcola e le riscrive, dopo una modifica
make sito               # il sito, in _site/index.html (con bottega accanto, per i colori di Ocra)
nix flake check         # check e sito, da zero
nix develop             # Emacs e Racket, per provare gli esempi
```

Le risposte sotto gli esempi non sono scritte a mano: le calcola `tools/libro.el`, che valuta gli
esempi di Emacs Lisp in un Emacs senza configurazione (`emacs -Q`) e quelli di Racket in Racket. Il
check si ferma alla prima risposta che non torna, e controlla anche che il libro non ridefinisca
nessun nome che Emacs ha già: gli esempi si valutano nell'Emacs di chi legge, e non devono
romperlo.

## Licenza

[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), la stessa di SICP, di Harold
Abelson e Gerald Jay Sussman con Julie Sussman, di cui questo libro segue il percorso. La prosa è
originale e gli esempi sono riscritti.
