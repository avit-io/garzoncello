#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "liste"]{Liste e sequenze}

Il colore, in una bottega grande, non lo faceva uno solo. C'era chi sceglieva le pietre e
scartava quelle venate; chi le macinava sul porfido; chi passava la polvere al setaccio; chi
alla fine la impastava con l'olio o con l'uovo. Ciascuno faceva un gesto solo, lo faceva a
tutto ciò che gli arrivava, e passava il risultato al vicino. Nessuno dei quattro doveva sapere
che cosa facessero gli altri tre. Doveva sapere soltanto in che forma il materiale gli sarebbe
arrivato, e in che forma consegnarlo.

Questo capitolo parla di quella forma. Con la coppia sappiamo incollare due cose; ora ne
incolliamo quante vogliamo, in fila, e scopriamo che una volta che tutti si sono accordati sulla
fila, i gesti si possono scrivere una volta sola e combinare a piacere.

@section{Una fila di coppie}

Al capitolo scorso si è visto che la metà di una coppia può essere un'altra coppia. Si prenda
l'abitudine di mettere nella prima metà un elemento, e nella seconda @emph{tutto il resto}:

@esempio[(cons 1 (cons 2 (cons 3 (cons 4 null))))]

@racket[null] è la @emph{lista vuota}: ciò che resta quando non resta niente, e che chiude la
fila. Una catena di coppie fatta così si chiama @emph{lista}, e Racket la scrive nel modo più
semplice, con gli elementi uno dopo l'altro fra parentesi.

@verbatim{
 ┌───┬───┐   ┌───┬───┐   ┌───┬───┐   ┌───┬───┐
 │ 1 │ ●─┼──▶│ 2 │ ●─┼──▶│ 3 │ ●─┼──▶│ 4 │ ╱ │
 └───┴───┘   └───┴───┘   └───┴───┘   └───┴───┘
}

Scrivere tutti quei @racket[cons] è noioso, e c'è una procedura che lo fa per noi.

@esempio[(define one-through-four (list 1 2 3 4))
         one-through-four
         (car one-through-four)
         (cdr one-through-four)
         (car (cdr one-through-four))
         (cons 10 one-through-four)]

Qui si vede perché le due metà hanno ruoli diversi. Il @racket[car] di una lista è il suo primo
elemento; il @racket[cdr] è la lista di tutti gli altri, cioè ancora una lista. E per
aggiungere un elemento in testa basta un @racket[cons]: la lista vecchia non viene copiata né
toccata, diventa la coda di quella nuova.

Una definizione così, in cui la cosa definita compare nella propria definizione, l'abbiamo già
vista per le procedure. Vale anche per i dati:

@nested[#:style 'inset]{
  una lista è la lista vuota, oppure una coppia il cui @racket[cdr] è una lista.}

@section{Camminare lungo la fila}

Un dato definito in due casi si lavora con una procedura in due casi. È quasi una regola
meccanica: la forma della procedura ricalca la forma del dato.

Quanti elementi ha una lista? Se è vuota, nessuno. Altrimenti uno, più quelli del resto.

@esempio[(define (length items)
           (if (null? items)
               0
               (+ 1 (length (cdr items)))))
         (length one-through-four)]

@racket[null?] è il predicato che riconosce la lista vuota. L'elemento di posto @italic{n},
contando da zero come è uso:

@esempio[(define (list-ref items n)
           (if (= n 0)
               (car items)
               (list-ref (cdr items) (- n 1))))
         (list-ref one-through-four 2)]

E per mettere due liste una dopo l'altra si ricostruisce la prima davanti alla seconda:

@esempio[(define (append list1 list2)
           (if (null? list1)
               list2
               (cons (car list1)
                     (append (cdr list1) list2))))
         (append one-through-four (list 5 6))]

Racket queste tre procedure le ha già, con questi nomi. Le abbiamo riscritte sopra le sue, e
così faremo per tutto il capitolo, perché si veda che sotto non c'è niente che non sappiamo
fare: una lista non è un oggetto misterioso fornito dal linguaggio, sono coppie, e quattro
righe.

Si noti un costo, perché tornerà. Per arrivare al terzo elemento bisogna passare dal primo e
dal secondo: una lista si percorre, non vi si salta dentro. In cambio, aggiungere in testa non
costa nulla.

@section{Lo stesso gesto a tutti}

Moltiplicare per un fattore ogni numero di una lista:

@esempio[(define (scale-list items factor)
           (if (null? items)
               null
               (cons (* (car items) factor)
                     (scale-list (cdr items) factor))))
         (scale-list one-through-four 10)]

Chi ha letto il capitolo 3 sente già che cosa sta per succedere. Se invece di moltiplicare
volessimo elevare al quadrato, ricopieremmo tutto cambiando una riga. È un altro cartone da
forare, e il foro è il gesto da fare a ciascun elemento.

@esempio[(define (map f items)
           (if (null? items)
               null
               (cons (f (car items))
                     (map f (cdr items)))))
         (map square one-through-four)
         (map (lambda (x) (* x 10)) one-through-four)
         (map absolute (list -3 5 -8 0))]

@racket[map] è forse la procedura di ordine superiore più usata che esista. Ma il guadagno non è
solo di righe risparmiate. Chi scrive @racket[(map square items)] non pensa più a una lista da
percorrere, a un caso vuoto, a un @racket[cons]: pensa «il quadrato di tutti». È salito sopra
una barriera, e la fila, da lì, non si vede più come fila.

@section{Liste di liste}

Niente vieta che un elemento di una lista sia una lista.

@esempio[(define tree (list (list 1 2) 3 4))
         tree
         (length tree)
         (car tree)]

Tre elementi: il primo è una lista di due numeri. Una struttura così non è più una fila, è un
@emph{albero}: ha rami che portano ad altri rami, e in fondo le foglie.

@verbatim{
        ((1 2) 3 4)
        /     |    \
    (1 2)     3     4
    /   \
   1     2
}

Quante foglie ha un albero? @racket[length] ne conta tre, perché guarda solo il primo livello.
Per scendere dappertutto serve una procedura in tre casi, perché un albero è di tre specie:
vuoto, una foglia, oppure una coppia, e allora ha foglie da tutte e due le parti.

@esempio[(define (count-leaves t)
           (cond [(null? t) 0]
                 [(not (pair? t)) 1]
                 [else (+ (count-leaves (car t))
                          (count-leaves (cdr t)))]))
         (count-leaves tree)
         (count-leaves (list tree tree))]

@racket[pair?] dice se una cosa è una coppia. La procedura si chiama due volte, una per parte:
è la ricorsione ad albero del capitolo 2, quella che con Fibonacci sprecava tanto. Qui non
spreca niente, perché ogni ramo viene visitato una volta sola. Quando il dato è un albero, il
processo ad albero è il suo modo naturale di camminarci.

@section{I quattro gesti}

Ecco due procedure che non paiono avere niente in comune. La prima somma i quadrati delle foglie
dispari di un albero.

@esempio[(define (sum-odd-squares t)
           (cond [(null? t) 0]
                 [(not (pair? t))
                  (if (odd? t) (square t) 0)]
                 [else (+ (sum-odd-squares (car t))
                          (sum-odd-squares (cdr t)))]))
         (sum-odd-squares (list 1 (list 2 3) (list 4 5)))]

La seconda fa la lista dei numeri di Fibonacci pari, fra i primi @italic{n}.

@esempio[(define (even-fibs n)
           (define (next k)
             (if (> k n)
                 null
                 (let ([f (fib k)])
                   (if (even? f)
                       (cons f (next (+ k 1)))
                       (next (+ k 1))))))
           (next 0))
         (even-fibs 10)]

Guardate come testo, sono diversissime. Ma si provi a dire a parole che cosa fanno.

@tabular[#:sep @hspace[3] #:style 'boxed
  (list (list @bold{}           @bold{sum-odd-squares}        @bold{even-fibs})
        (list "si parte da"     "le foglie di un albero"      "gli interi da 0 a n")
        (list "si tiene"        "quelle dispari"              "(tutti)")
        (list "a ciascuno"      "il quadrato"                 "il suo Fibonacci")
        (list "si tiene"        "(tutti)"                     "quelli pari")
        (list "si raccoglie"    "sommando, da 0"              "con cons, dalla lista vuota"))]

Sono la stessa filiera: qualcuno @emph{enumera}, qualcuno passa al @emph{setaccio}, qualcuno
@emph{trasforma}, qualcuno @emph{raccoglie}. Nei due testi questo non si vede, perché i quattro
gesti sono impastati insieme in un'unica ricorsione: il garzone solo che fa tutto. Separiamoli.
Trasformare è @racket[map], e c'è. Il setaccio:

@esempio[(define (filter keep? items)
           (cond [(null? items) null]
                 [(keep? (car items))
                  (cons (car items) (filter keep? (cdr items)))]
                 [else (filter keep? (cdr items))]))
         (filter odd? (list 1 2 3 4 5))]

Raccogliere: si combina il primo elemento con ciò che si è raccolto dal resto, e dalla lista
vuota si parte con un valore dato.

@esempio[(define (accumulate op initial items)
           (if (null? items)
               initial
               (op (car items)
                   (accumulate op initial (cdr items)))))
         (accumulate + 0 (list 1 2 3 4 5))
         (accumulate * 1 (list 1 2 3 4 5))
         (accumulate cons null (list 1 2 3 4 5))]

L'ultima riga merita uno sguardo: raccogliere con @racket[cons] a partire da @racket[null]
restituisce la lista com'era. Una lista è già, per come è fatta, la ricetta per accumularla;
@racket[accumulate] non fa che sostituire ogni @racket[cons] con un'altra operazione e
@racket[null] con un altro punto di partenza.

Restano i due enumeratori.

@esempio[(define (enumerate-interval low high)
           (if (> low high)
               null
               (cons low (enumerate-interval (+ low 1) high))))
         (enumerate-interval 2 7)
         (define (enumerate-tree t)
           (cond [(null? t) null]
                 [(not (pair? t)) (list t)]
                 [else (append (enumerate-tree (car t))
                               (enumerate-tree (cdr t)))]))
         (enumerate-tree (list 1 (list 2 (list 3 4)) 5))]

E ora le due procedure di prima, riscritte.

@esempio[(define (sum-odd-squares t)
           (accumulate + 0
                       (map square
                            (filter odd?
                                    (enumerate-tree t)))))
         (sum-odd-squares (list 1 (list 2 3) (list 4 5)))
         (define (even-fibs n)
           (accumulate cons null
                       (filter even?
                               (map fib
                                    (enumerate-interval 0 n)))))
         (even-fibs 10)]

Si leggono dal basso in alto, come il materiale le percorre, e dicono ciò che la tabella diceva.
E i pezzi si rimontano. Il prodotto dei quadrati dei dispari di una lista, che nessuno ci aveva
chiesto, costa una riga:

@esempio[(accumulate * 1 (map square (filter odd? (list 1 2 3 4 5))))]

Tutto questo funziona per un accordo: ogni gesto riceve una lista e consegna una lista. La
lista qui non è più un dato fra gli altri. È la forma in cui i pezzi si passano il lavoro,
un'@emph{interfaccia convenuta}, come il diametro dei tubi o lo scartamento dei binari. Finché
tutti la rispettano, ogni pezzo nuovo si innesta su tutti i vecchi.

Un prezzo c'è. Fra un gesto e l'altro si costruisce ogni volta una lista intera, anche se alla
fine serviva un numero solo. Per cinque elementi non importa; per un milione sì. Al capitolo 9
vedremo come tenere questa eleganza senza pagarla, facendo in modo che ogni elemento percorra
tutta la filiera prima che parta il successivo.

@section[#:tag "liste-controluce"]{In controluce: la macchina è una lista}

Due cose di questo capitolo riguardano direttamente la macchina, e la seconda è una sorpresa.

La prima. La regola di @bold{eval} dice: per valutare una combinazione si valutano
@emph{tutte le sue parti}. Lo stesso gesto a tutti: è un @racket[map]. Quando scriveremo eval,
la riga che valuta gli argomenti sarà proprio un @racket[map] di eval sulla lista degli
operandi. E il risultato, la lista dei valori, è ciò che viene consegnato ad @bold{apply}.

Racket, del resto, il suo apply non lo tiene nascosto. È una procedura come le altre, e prende
esattamente questo: una procedura e una lista di argomenti.

@esempio[(apply + (list 1 2 3 4))
         (apply max (list 3 9 2))
         (apply cylinder-area (list 1 2))]

È la prima volta che vediamo in faccia uno dei due ingranaggi. @racket[(+ 1 2 3 4)] e
@racket[(apply + (list 1 2 3 4))] fanno la stessa cosa; nella seconda, il lavoro di eval
l'abbiamo fatto noi a mano, preparando la lista.

La seconda. Si guardi come Racket scrive una lista di tre elementi, e come noi scriviamo una
somma.

@verbatim{
(1 2 3)
(+ 2 3)
}

Sono la stessa scrittura. Una combinazione @emph{ha la forma} di una lista: una parentesi, delle
cose in fila, una parentesi. Dal primo capitolo scriviamo programmi nella notazione dei dati, e
solo ora abbiamo i dati per accorgercene. Manca un passo: un modo di dire a Racket «questa non
valutarla, dammela così com'è, come lista». Quel modo è un apostrofo, ed è il prossimo
capitolo.

@section{Altrove}

@bold{I quattro gesti} oggi sono dappertutto. In JavaScript sono metodi delle liste, e si
leggono da sinistra a destra, nel verso in cui scorre il materiale:

@verbatim{
[1, 2, 3, 4, 5].filter(x => x % 2 == 1)
               .map(x => x * x)
               .reduce((a, b) => a + b, 0)      // 35
}

Python ha per questo una sintassi apposta, che fonde setaccio e trasformazione:

@verbatim{
sum(x * x for x in [1, 2, 3, 4, 5] if x % 2 == 1)   # 35
}

È comoda, ed è un costrutto in più da imparare, con le sue regole; qui sono tre procedure
ordinarie, e una quarta la si aggiunge quando serve senza chiedere niente al linguaggio.

@bold{La shell.} L'idea dell'interfaccia convenuta ha un'altra incarnazione celebre, nata da
tutt'altra parte: le pipe di Unix, volute da Doug McIlroy e arrivate nel 1973.

@verbatim{
cat registro.txt | grep pagato | sort | uniq -c
}

Programmi piccoli, ciascuno con un gesto solo, che si passano righe di testo. L'accordo, lì, è
la riga; qui è la lista. Il principio è lo stesso, e chi ha amato l'uno riconosce l'altro.

@bold{Che cosa c'è sotto.} Una «lista» di Python o un array di JavaScript non sono catene di
coppie: sono caselle contigue in memoria. Si salta al millesimo elemento in un passo, ma
aggiungere in testa costringe a spostare tutti gli altri. La catena di coppie fa l'opposto, e ha
una virtù che le caselle non hanno: due liste possono avere la stessa coda senza che nessuna
delle due lo sappia. Finché nessuno modifica niente, e per ora nessuno modifica niente,
condividere è gratis e senza pericolo.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva @racket[last-pair], che data una lista non vuota restituisce la lista che ne
        contiene soltanto l'ultimo elemento: @racket[(last-pair (list 23 72 149 34))] è
        @racket[(34)].}

  @item{Si scriva @racket[reverse], che rovescia una lista. Poi la si riscriva in modo che il
        processo sia iterativo. Quale delle due è venuta più naturale?}

  @item{@racket[reverse] rovescia solo il primo livello. Si scriva @racket[deep-reverse], che
        rovescia anche tutte le liste contenute: da @racket[((1 2) (3 4))] a
        @racket[((4 3) (2 1))].}

  @item{@racket[accumulate] è più generale di quanto sembri. Si completino queste definizioni,
        senza usare ricorsione esplicita:
        @racketblock[
          (define (map f items)
            (accumulate (lambda (x rest) ....) null items))
          (define (append list1 list2)
            (accumulate cons .... ....))
          (define (length items)
            (accumulate .... 0 items))]}

  @item{Si riscriva @racket[count-leaves] come una filiera: enumerare, trasformare, raccogliere.}

  @item{@racket[accumulate] combina il primo elemento con il risultato del resto: lavora da
        destra. Si scriva @racket[fold-left], che combina da sinistra, portandosi dietro il
        risultato parziale; il suo processo è iterativo. Che cosa danno
        @racket[(accumulate / 1 (list 1 2 3))] e @racket[(fold-left / 1 (list 1 2 3))]? Quale
        proprietà deve avere un'operazione perché i due versi diano sempre lo stesso risultato?}

  @item{Racket chiama @racket[accumulate] con un altro nome, @racket[foldr]. Si verifichi che
        @racket[(foldr + 0 (list 1 2 3))] si comporta allo stesso modo, e si cerchi nella
        documentazione che cosa accetta in più.}]

Gli esercizi 1, 2, 3, 4, 5 e 6 vengono da SICP (2.17, 2.18, 2.27, 2.33, 2.35, 2.38).
