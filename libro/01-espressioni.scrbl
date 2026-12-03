#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "espressioni"]{Espressioni}

Il primo giorno non si dipinge. Si impara di che cosa sono fatti i colori, e qui i colori sono le
espressioni: tutto ciò che scriveremo, fino all'ultima pagina, sarà un'espressione o sarà fatto
di espressioni. Sono poche cose, e si imparano in un pomeriggio. Conviene impararle bene, perché
il resto del libro non ne aggiunge quasi nessuna: mostra soltanto quanto lontano portano.

@section{Si scrive, e qualcosa risponde}

Racket ha un prompt. Vi si scrive un'espressione, lui la @emph{valuta} e risponde con il suo
valore. Poi aspetta la prossima. Tutto il lavoro di questo capitolo si fa così, in dialogo.

Le espressioni più semplici sono quelle che hanno per valore sé stesse.

@esempio[486
         "buongiorno"
         #t]

Un numero, un testo fra virgolette, e @racket[#t], che è il vero (il falso è @racket[#f]). A
queste espressioni non c'è niente da fare: sono già arrivate. Le chiameremo @emph{valori}.

@section{Combinazioni}

Per fare qualcosa a un valore si scrive una @emph{combinazione}: una parentesi aperta,
un'operazione, le cose su cui opera, una parentesi chiusa.

@esempio[(+ 137 349)
         (* 5 99)
         (- 1000 334)
         (/ 10 5)]

L'operazione sta sempre al primo posto. Chi viene da altri linguaggi all'inizio lo trova strano,
perché a scuola si scrive @tt{137 + 349}, con il segno in mezzo. La stranezza passa presto, e in
cambio si ricevono tre cose.

La prima: un'operazione può avere quanti argomenti vuole.

@esempio[(+ 21 35 12 7)
         (* 25 4 12)]

La seconda: non c'è niente da ricordare sulle precedenze. In @tt{3 + 4 * 2} bisogna sapere che
la moltiplicazione viene prima; qui le parentesi dicono già tutto, e non esiste un altro modo di
leggerle.

@esempio[(+ 3 (* 4 2))
         (* (+ 3 4) 2)]

La terza è la più importante, e per ora la si può solo annunciare: una combinazione è scritta
come una lista, e una lista è un dato che il linguaggio sa maneggiare. Un programma che ha la
forma di un dato può essere letto, costruito e trasformato da un altro programma. È la porta da
cui passeremo al capitolo 6.

Le combinazioni si annidano senza limite. Per leggerle aiuta andare a capo e allineare gli
argomenti di una stessa operazione:

@esempio[(+ (* 3
               (+ (* 2 4)
                  (+ 3 5)))
            (+ (- 10 7)
               6))]

Un'ultima cosa, piccola. Racket con i numeri è onesto.

@esempio[(/ 1 3)
         (/ 1.0 3)]

Un terzo è un terzo, e non @tt{0.333}. Se lo si vuole approssimato lo si chiede, scrivendo un
numero con il punto.

@section{Dare un nome}

Un valore che serve più volte merita un nome. Lo dà @racket[define].

@esempio[(define size 2)
         size
         (* 5 size)]

@racket[define] non risponde niente, ma da quel momento @racket[size] è un'espressione, e il suo
valore è @racket[2]. I nomi si costruiscono l'uno sull'altro:

@esempio[(define pi 3.14159)
         (define radius 10)
         (* pi (* radius radius))
         (define circumference (* 2 pi radius))
         circumference]

Dare un nome è il gesto più umile della programmazione ed è anche il primo modo di astrarre: chi
scrive @racket[circumference] non deve più sapere come la si calcola.

Perché questo funzioni, da qualche parte deve esserci una memoria che tiene insieme i nomi e i
loro valori. Si chiama @emph{ambiente}. Per ora è un posto solo, e basta pensarlo come un
registro di bottega: nome a sinistra, valore a destra. Diventerà più interessante al capitolo 8.

@section[#:tag "regola"]{Come si valuta una combinazione}

Finora ci siamo fidati. Guardiamo adesso che cosa fa Racket quando gli si dà una combinazione,
perché la regola è breve e tutto il resto ne discende.

@nested[#:style 'inset]{
  Per valutare una combinazione:
  @itemlist[#:style 'ordered
    @item{si valutano tutte le sue parti;}
    @item{si applica il valore della prima, che è una procedura, ai valori delle altre.}]}

Due righe. La prima però nasconde qualcosa: per valutare una combinazione bisogna valutarne le
parti, e una parte può essere a sua volta una combinazione. La regola chiama sé stessa. Si
scende così di parentesi in parentesi finché non si arriva a ciò che non ne ha: un valore, che è
già il proprio valore, oppure un nome, il cui valore si legge nell'ambiente.

Prendiamo @racket[(* (+ 2 (* 4 6)) (+ 3 5 7))] e seguiamola.

@verbatim{
(* (+ 2 (* 4 6)) (+ 3 5 7))
(* (+ 2 24)      (+ 3 5 7))
(* 26            (+ 3 5 7))
(* 26            15)
390
}

Si noti che nella regola la @emph{prima} parte non ha privilegi: viene valutata come le altre.
E infatti @racket[+] è un nome come @racket[size], e ha un valore.

@esempio[+
         size]

Il valore di @racket[+] è una procedura, quella che somma. Lo si può perfino dare in prestito a
un altro nome:

@esempio[(define plus +)
         (plus 2 3)]

In molti linguaggi gli operatori sono segni di punteggiatura, fuori dal mondo dei valori. Qui
non c'è un fuori.

@section{Le eccezioni alla regola}

Una cosa non torna. Se la regola valesse sempre, @racket[(define size 2)] dovrebbe valutare
tutte le sue parti, e quindi anche @racket[size], che in quel momento non ha ancora un valore.

@esempio[(eval:error (* 5 height))]

@racket[define] dunque non segue la regola: del nome non cerca il valore, lo prende così com'è
e lo scrive nel registro. Le espressioni che fanno eccezione si chiamano @emph{forme speciali}.
Ognuna ha una regola sua, e sono poche: in questo capitolo ne incontriamo cinque. Tutto ciò che
non è una forma speciale obbedisce alle due righe di prima.

Vale la pena fermarsi su quanto è piccola questa grammatica. Altri linguaggi hanno decine di
costrutti, ciascuno con la sua punteggiatura. Qui c'è una forma sola, la parentesi con
l'operazione in testa, e un elenco breve di eccezioni.

@section{Procedure}

I nomi che abbiamo dato finora stanno per un valore. Si può dare un nome anche a un modo di
calcolare. Elevare al quadrato, per esempio, vuol dire moltiplicare una cosa per sé stessa:

@esempio[(define (square x) (* x x))]

Si legge quasi come una frase: per fare il quadrato di @racket[x], moltiplica @racket[x] per
@racket[x]. @racket[square] è il nome della procedura, @racket[x] il suo @emph{parametro}, cioè
il nome che dentro la procedura sta per l'argomento, qualunque esso sia; ciò che segue è il
@emph{corpo}.

@esempio[(square 21)
         (square (+ 2 5))
         (square (square 3))]

Una procedura definita da noi si usa come quelle che c'erano già. Niente, guardando
@racket[(square 21)], dice se @racket[square] sia nata con il linguaggio o cinque minuti fa. E
con le procedure nostre se ne costruiscono altre:

@esempio[(define (sum-of-squares x y)
           (+ (square x) (square y)))
         (sum-of-squares 3 4)
         (define (f a)
           (sum-of-squares (+ a 1) (* a 2)))
         (f 5)]

@section[#:tag "sostituzione"]{Il modello di sostituzione}

La regola diceva: si applica la procedura ai valori degli argomenti. Per @racket[+] ci basta
sapere che somma. Ma che cosa vuol dire applicare @racket[f], che abbiamo scritto noi?

@nested[#:style 'inset]{
  Per applicare una procedura composta ai suoi argomenti si valuta il corpo della procedura,
  dopo avere messo ogni argomento al posto del parametro corrispondente.}

Si @emph{sostituisce}, come in algebra. Seguiamo @racket[(f 5)]. Il corpo di @racket[f] è
@racket[(sum-of-squares (+ a 1) (* a 2))]; al posto di @racket[a] mettiamo @racket[5] e
proseguiamo, ogni volta valutando gli argomenti e poi aprendo il corpo della procedura.

@verbatim{
(f 5)
(sum-of-squares (+ 5 1) (* 5 2))
(sum-of-squares 6 10)
(+ (square 6) (square 10))
(+ (* 6 6) (* 10 10))
(+ 36 100)
136
}

Niente di ciò che accade qui è nascosto. Con carta e matita chiunque può fare quello che fa la
macchina, e arrivare allo stesso numero. È un modo di pensare, non una descrizione fedele di ciò
che avviene dentro Racket, che è più accorto di così. Ma finché non useremo l'assegnamento, al
capitolo 8, il modello non sbaglia mai, e un modello che non sbaglia e sta in tre righe è un
bene raro.

@subsection{Prima gli argomenti, o prima il corpo?}

C'era un'altra strada. Invece di valutare subito gli argomenti si poteva sostituirli così come
sono, ancora da calcolare, e fare i conti soltanto alla fine:

@verbatim{
(f 5)
(sum-of-squares (+ 5 1) (* 5 2))
(+ (square (+ 5 1)) (square (* 5 2)))
(+ (* (+ 5 1) (+ 5 1)) (* (* 5 2) (* 5 2)))
(+ (* 6 6) (* 10 10))
(+ 36 100)
136
}

Il risultato è lo stesso, la strada è diversa: @racket[(+ 5 1)] è stato calcolato due volte. La
prima maniera si chiama @emph{ordine applicativo}, ed è quella di Racket e di quasi tutti i
linguaggi; la seconda @emph{ordine normale}. Non è una curiosità. Ci sono programmi che con un
ordine finiscono e con l'altro no (l'esercizio 3 ne mostra uno), e al capitolo 11 costruiremo
una macchina che valuta nel secondo modo, per vedere che cosa cambia.

@section{Scegliere}

Fin qui le nostre procedure fanno sempre la stessa cosa. Per fare cose diverse secondo i casi
serve una forma che scelga. Il valore assoluto di un numero è il numero stesso se è positivo, il
suo opposto se è negativo:

@esempio[(define (absolute x)
           (cond [(> x 0) x]
                 [(= x 0) 0]
                 [(< x 0) (- x)]))
         (absolute -7)
         (absolute 7)]

@racket[cond] prende una serie di clausole. Ciascuna ha una domanda e una risposta. Le domande
sono valutate una dopo l'altra, dall'alto; alla prima che è vera, @racket[cond] valuta la
risposta corrispondente e ha finito. Le espressioni come @racket[(> x 0)], che valgono vero o
falso, si chiamano @emph{predicati}.

Quando i casi sono due c'è una forma più asciutta.

@esempio[(define (absolute x)
           (if (< x 0)
               (- x)
               x))
         (absolute -7)]

@racket[if] valuta la domanda; se è vera valuta la seconda espressione, altrimenti la terza.
@emph{Mai tutte e due.} Per questo @racket[if] è una forma speciale e non potrebbe essere una
procedura: una procedura, per la regola, valuterebbe tutti i suoi argomenti prima di cominciare.
Qui sotto la divisione per zero non avviene, perché nessuno la valuta.

@esempio[(define (safe-div a b)
           (if (= b 0)
               0
               (/ a b)))
         (safe-div 10 0)
         (safe-div 10 4)]

Nello stesso modo si comportano @racket[and] e @racket[or], che compongono i predicati e si
fermano appena la risposta è certa.

@esempio[(define (between? x low high)
           (and (>= x low) (<= x high)))
         (between? 5 1 10)
         (or (= 1 2) (< 1 2))
         (not (= 1 2))]

Le forme speciali incontrate sono cinque: @racket[define], @racket[cond], @racket[if],
@racket[and] e @racket[or]. Bastano per il prossimo paragrafo.

@section{Un primo lavoro: la radice quadrata}

La matematica dice che cosa è una radice quadrata: la radice di @italic{x} è quel numero
@italic{y}, non negativo, il cui quadrato è @italic{x}. È una definizione ineccepibile, e non
serve a niente per trovarla. Dice @emph{che cosa} è, non @emph{come} si fa. Una procedura è una
conoscenza dell'altro genere.

Il come lo si conosce da molto tempo, e porta il nome di Newton, benché Erone d'Alessandria lo
usasse già. Si parte da un tentativo qualunque. Se @italic{y} è un tentativo per la radice di
@italic{x}, allora la media fra @italic{y} e @italic{x/y} è un tentativo migliore. Si ripete
finché ci si accontenta.

Per la radice di 2, partendo da 1:

@tabular[#:sep @hspace[3] #:style 'boxed
  (list (list @bold{tentativo} @bold{quoziente} @bold{media})
        (list "1"      "2 / 1 = 2"           "(1 + 2) / 2 = 1.5")
        (list "1.5"    "2 / 1.5 = 1.3333"    "(1.5 + 1.3333) / 2 = 1.4167")
        (list "1.4167" "2 / 1.4167 = 1.4118" "(1.4167 + 1.4118) / 2 = 1.4142"))]

Ora lo si scrive, e conviene scriverlo come lo si è detto, un pezzo per ogni frase. «Un
tentativo migliore è la media fra il tentativo e il quoziente»:

@esempio[(define (average a b)
           (/ (+ a b) 2))
         (define (improve guess x)
           (average guess (/ x guess)))]

«Finché ci si accontenta»: ci accontentiamo quando il quadrato del tentativo dista da
@italic{x} meno di un millesimo.

@esempio[(define (good-enough? guess x)
           (< (absolute (- (square guess) x)) 0.001))]

E il procedimento: se il tentativo va bene è la risposta, altrimenti si ricomincia con uno
migliore.

@esempio[(define (sqrt-iter guess x)
           (if (good-enough? guess x)
               guess
               (sqrt-iter (improve guess x) x)))
         (define (square-root x)
           (sqrt-iter 1.0 x))
         (square-root 2)
         (square-root 9)
         (square (square-root 1000))]

Funziona. Prima di passare oltre, due osservazioni.

@racket[sqrt-iter] si ripete, eppure non abbiamo usato nessun costrutto per ripetere: niente
@tt{for}, niente @tt{while}. È bastato che la procedura chiamasse sé stessa. Il prossimo capitolo
è dedicato a questo, e a capire quando una procedura che si richiama consuma memoria e quando no.

E poi: @racket[square-root] è fatta di cinque procedure piccole, ognuna delle quali dice una
cosa sola e ha un nome che la dice. Chi legge @racket[sqrt-iter] non ha bisogno di sapere
@emph{come} si migliora un tentativo; gli basta sapere che @racket[improve] lo fa. Quasi tutta
l'arte di programmare sta nel tagliare un problema lungo queste giunture.

@section[#:tag "in-controluce"]{In controluce: eval e apply}

Rileggiamo le due regole di questo capitolo, una accanto all'altra.

@itemlist[
  @item{Per @bold{valutare} una combinazione si valutano le sue parti, e poi si @bold{applica}
        la procedura agli argomenti.}
  @item{Per @bold{applicare} una procedura composta agli argomenti si @bold{valuta} il suo corpo,
        con gli argomenti al posto dei parametri.}]

Ciascuna delle due finisce chiamando l'altra. Valutare porta ad applicare, applicare porta a
valutare, e il giro continua finché si tocca il fondo: un valore, un nome, o una procedura come
@racket[+], che la macchina sa fare da sé.

Questo giro ha un nome. Le due regole si chiamano @bold{eval} e @bold{apply}, e insieme sono
l'intero linguaggio: non c'è un terzo ingranaggio. Per ora le abbiamo eseguite a mano, con la
matita. Al capitolo 10 le scriveremo come due procedure, in Racket, e saranno lunghe poco più di
come le abbiamo dette qui. A quel punto avremo costruito un linguaggio con le nostre mani, e
potremo cambiarlo.

Tutto quello che sta in mezzo, da qui a là, serve ad arrivarci sapendo che cosa si sta
guardando.

@section{Altrove}

Chi conosce Python o JavaScript ha già visto quasi tutto quello che c'è in questo capitolo, ma
disposto altrimenti. Tre differenze meritano di essere dette subito.

@bold{Espressioni e istruzioni.} In Python @tt{if} è un'istruzione: fa qualcosa, ma non ha un
valore, e non lo si può mettere dove serve un numero.

@verbatim{
if x < 0:          # un'istruzione: non vale niente
    y = -x
else:
    y = x

y = -x if x < 0 else x    # un'espressione, con un'altra sintassi
}

Servono due costrutti per la stessa idea. In Racket ce n'è uno, perché non esistono istruzioni:
ogni cosa che si scrive ha un valore, e dunque può stare dentro un'altra.

@esempio[(define x -7)
         (+ 100 (if (< x 0) (- x) x))]

@bold{Gli operatori.} In Python @tt{+} è sintassi. Per passarlo a un'altra funzione bisogna
andarne a prendere una copia in una libreria, @tt{operator.add}. Qui @racket[+] è un nome, il
suo valore è una procedura, e lo si tratta come ogni altro valore.

@bold{La grammatica.} Per leggere @tt{a + b * c ** d} serve una tabella di precedenze, e ogni
linguaggio ha la sua. La parentesi con l'operazione in testa non ne ha bisogno. Si paga con
qualche parentesi in più, e si compra una forma così regolare che un programma può leggerla
quanto noi.

Nessuna di queste è una questione di gusto. Sono le tre condizioni che renderanno possibile, più
avanti, scrivere il valutatore in una pagina.

@section{Alla prova}

Si risponde prima a mente, o con la matita, e poi si chiede a Racket.

@itemlist[#:style 'ordered
  @item{Che cosa risponde Racket a ciascuna di queste espressioni, date nell'ordine?
        @racketblock[
          (define a 3)
          (define b (+ a 1))
          (+ a b (* a b))
          (if (and (> b a) (< b (* a b)))
              b
              a)
          (cond [(= a 4) 6]
                [(= b 4) (+ 6 7 a)]
                [else 25])
          (* (cond [(> a b) a]
                   [(< a b) b]
                   [else -1])
             (+ a 1))]
        (@racket[else], in fondo a un @racket[cond], è la domanda che è sempre vera.)}

  @item{Si scriva una procedura che prende tre numeri e restituisce la somma dei quadrati dei
        due più grandi.}

  @item{Si considerino queste due definizioni.
        @racketblock[
          (define (p) (p))
          (define (test x y)
            (if (= x 0)
                0
                y))]
        Che cosa accade valutando @racket[(test 0 (p))] in ordine applicativo? E in ordine
        normale? Lo si segua con la sostituzione prima di provarlo, e se lo si prova ci si tenga
        pronti a interrompere.}

  @item{Qualcuno, non vedendo perché @racket[if] debba essere una forma speciale, la riscrive
        come procedura per mezzo di @racket[cond].
        @racketblock[
          (define (new-if question then-value else-value)
            (cond [question then-value]
                  [else else-value]))]
        @racket[(new-if (= 2 3) 0 5)] risponde @racket[5], come deve. Che cosa succede però se
        si usa @racket[new-if] al posto di @racket[if] dentro @racket[sqrt-iter]? Perché?}

  @item{@racket[good-enough?] si accontenta di un millesimo. Si provi
        @racket[(square-root 0.0001)]: la risposta giusta è @racket[0.01]. Che cosa è andato
        storto? Si scriva un @racket[good-enough?] che si ferma quando il tentativo, da un passo
        al successivo, cambia di una frazione molto piccola di sé stesso.}

  @item{Si esegua a mano, con il modello di sostituzione, @racket[(square-root 4)] per i primi
        due giri di @racket[sqrt-iter]. Quante volte si passa da @emph{valutare} ad
        @emph{applicare}?}]

Gli esercizi 3 e 4 vengono da SICP (1.5 e 1.6), e sono lì da quarant'anni perché chi li ha
capiti ha capito il capitolo.
