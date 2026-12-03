#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "processi"]{Procedure e processi}

Uno spartito non è la musica. È un foglio fermo, che si legge in un minuto; la musica è ciò che
accade quando qualcuno lo esegue, e dura quanto deve durare. Chi sa leggere le note non per
questo sa come suonerà il pezzo: per saperlo deve averne sentiti molti, e avere imparato a
riconoscere sulla carta la forma di ciò che verrà.

Con le procedure è lo stesso. La @emph{procedura} è il testo che scriviamo. Il @emph{processo} è
ciò che la macchina fa quando la esegue: quanti passi, quanta memoria, in che ordine. Nel primo
capitolo abbiamo imparato a scrivere. In questo impariamo a prevedere, guardando poche righe,
che forma avrà il processo che ne nasce. Le forme ricorrenti sono poche, e le incontreremo quasi
tutte su due esempi soli.

@section{Un processo che cresce e poi cala}

Il fattoriale di @italic{n} è il prodotto dei numeri da 1 a @italic{n}. Si può anche dire in un
altro modo, che è quello buono per noi: il fattoriale di @italic{n} è @italic{n} per il
fattoriale di @italic{n} − 1, e il fattoriale di 1 è 1.

@esempio[(define (factorial n)
           (if (= n 1)
               1
               (* n (factorial (- n 1)))))
         (factorial 6)
         (factorial 30)]

La definizione dice @racket[factorial] per mezzo di @racket[factorial], e non è un circolo
vizioso, perché ogni volta chiede il fattoriale di un numero più piccolo, e a 1 si ferma. (Il
secondo risultato, intanto, mostra che Racket non ha paura dei numeri lunghi.)

Seguiamo @racket[(factorial 6)] con il modello di sostituzione, e guardiamo il disegno che ne
esce più che i numeri.

@verbatim{
(factorial 6)
(* 6 (factorial 5))
(* 6 (* 5 (factorial 4)))
(* 6 (* 5 (* 4 (factorial 3))))
(* 6 (* 5 (* 4 (* 3 (factorial 2)))))
(* 6 (* 5 (* 4 (* 3 (* 2 (factorial 1))))))
(* 6 (* 5 (* 4 (* 3 (* 2 1)))))
(* 6 (* 5 (* 4 (* 3 2))))
(* 6 (* 5 (* 4 6)))
(* 6 (* 5 24))
(* 6 120)
720
}

Si gonfia e poi si sgonfia. Nella discesa non si moltiplica niente: ogni riga lascia una
moltiplicazione @emph{in sospeso}, in attesa che qualcuno più in basso le porti il numero che le
manca. Solo toccato il fondo le moltiplicazioni cominciano a chiudersi, una dopo l'altra, a
ritroso. La macchina, mentre scende, deve ricordare tutte quelle promesse, e più @italic{n} è
grande più sono. Un processo di questa forma si chiama @emph{ricorsivo}; e poiché le promesse
crescono di pari passo con @italic{n}, ricorsivo @emph{lineare}.

@section{Un processo che non lascia niente in sospeso}

C'è un altro modo di calcolare lo stesso numero, ed è quello di chi fa il conto a mano su un
foglio: si tiene un prodotto parziale e un contatore, e a ogni passo si moltiplica il prodotto
per il contatore e si fa avanzare il contatore di uno.

@esempio[(define (fact-iter product counter max-count)
           (if (> counter max-count)
               product
               (fact-iter (* counter product)
                          (+ counter 1)
                          max-count)))
         (define (factorial n)
           (fact-iter 1 1 n))
         (factorial 6)]

Il disegno è un altro.

@verbatim{
(factorial 6)
(fact-iter   1 1 6)
(fact-iter   1 2 6)
(fact-iter   2 3 6)
(fact-iter   6 4 6)
(fact-iter  24 5 6)
(fact-iter 120 6 6)
(fact-iter 720 7 6)
720
}

Una colonna diritta. Nessuna riga aspetta qualcosa da quella dopo: ognuna contiene tutto ciò che
serve per andare avanti. Se a metà strada si spegnesse la macchina, basterebbero quei tre numeri
per riprendere dal punto esatto. Nel processo di prima no: i tre numeri non bastano, bisogna
sapere anche quante moltiplicazioni sono rimaste aperte, e quali. Un processo così, il cui stato
sta tutto in un numero fisso di variabili, si chiama @emph{iterativo}.

@section{Il testo e l'esecuzione}

Qui c'è un inciampo, ed è meglio guardarlo in faccia. @racket[fact-iter] chiama sé stessa: come
testo è una procedura ricorsiva, tanto quanto la prima @racket[factorial]. Eppure il processo
che genera è iterativo.

Sono due domande diverse. «Ricorsiva» detto di una @emph{procedura} riguarda lo spartito: nel
suo corpo compare il suo nome. «Ricorsivo» detto di un @emph{processo} riguarda l'esecuzione:
restano operazioni in sospeso. La differenza sta tutta in dove cade la chiamata.

@itemlist[
  @item{In @racket[(* n (factorial (- n 1)))] la chiamata sta @emph{dentro} una moltiplicazione.
        Quando torna, c'è ancora da fare.}
  @item{In @racket[fact-iter] la chiamata è l'ultima cosa: il suo valore è il valore
        dell'intera procedura. Quando torna, non c'è più niente da fare.}]

Una chiamata nella seconda posizione si dice @emph{in coda}. Scheme, e Racket con lui, promette
una cosa precisa: una chiamata in coda non consuma memoria. Per questo qui un ciclo non ha
bisogno di una parola sua.

@esempio[(define (sum-iter total n)
           (if (= n 0)
               total
               (sum-iter (+ total n) (- n 1))))
         (sum-iter 0 1000000)]

Un milione di giri, e la memoria usata all'ultimo è quella del primo.

@section{Nascondere gli attrezzi}

@racket[fact-iter] serve solo a @racket[factorial], ma sta sul banco in mezzo a tutto il resto,
dove chiunque può prenderla per sbaglio. Una procedura può tenere i propri attrezzi dentro di sé.

@esempio[(define (factorial n)
           (define (iter product counter)
             (if (> counter n)
                 product
                 (iter (* counter product) (+ counter 1))))
           (iter 1 1))
         (factorial 6)]

@racket[iter] esiste soltanto dentro @racket[factorial]. E ha perso un parametro: non le serve
più @racket[max-count], perché da dove si trova @emph{vede} @racket[n]. Un nome è visibile in
tutto il testo della procedura in cui è definito, comprese le procedure scritte lì dentro. Si
chiama @emph{visibilità lessicale}, perché per sapere a che cosa si riferisce un nome basta
guardare il testo, senza eseguire niente. Sembra un dettaglio di ordine. Al capitolo 3 ne
nasceranno le chiusure, e al capitolo 10 sarà una riga precisa del valutatore.

@section{I conigli di Leonardo}

Nel 1202 Leonardo Pisano, che i posteri chiamarono Fibonacci, mise nel suo @italic{Liber Abaci}
un problema di conigli: una coppia ne genera un'altra ogni mese, a partire dal secondo mese di
vita; quante coppie ci sono dopo un anno? La risposta è una successione in cui ogni numero è la
somma dei due che lo precedono: 0, 1, 1, 2, 3, 5, 8, 13, 21…

La definizione si trascrive da sola.

@esempio[(define (fib n)
           (cond [(= n 0) 0]
                 [(= n 1) 1]
                 [else (+ (fib (- n 1))
                          (fib (- n 2)))]))
         (fib 10)
         (fib 30)]

Questa volta la procedura si chiama @emph{due} volte, e il processo non scende lungo una linea:
si dirama.

@verbatim{
                  (fib 4)
                 /       \
           (fib 3)       (fib 2)
           /     \       /     \
      (fib 2)  (fib 1) (fib 1) (fib 0)
      /     \
 (fib 1)  (fib 0)
}

Si guardi @racket[(fib 2)]: compare due volte, e tutte e due le volte viene calcolato da capo.
Più si sale, peggio va. Per @racket[(fib 30)] le chiamate sono 2 692 537, quasi tutte spese a
rifare conti già fatti; e ogni volta che @italic{n} cresce di uno, il lavoro si moltiplica per
circa 1,6. È un processo @emph{ricorsivo ad albero}, e il suo costo cresce in modo esponenziale.
I conigli, del resto, fanno così.

La successione però si può percorrere anche in avanti, tenendo a mente soltanto gli ultimi due
numeri: è ciò che fa chiunque la scriva su un foglio.

@esempio[(define (fib n)
           (define (iter a b count)
             (if (= count 0)
                 b
                 (iter (+ a b) a (- count 1))))
           (iter 1 0 n))
         (fib 30)
         (fib 100)]

Trenta passi invece di due milioni e mezzo. Il centesimo numero, che alla prima versione
chiederebbe decine di migliaia di anni, arriva subito.

Non se ne concluda che la ricorsione ad albero sia un errore. La prima @racket[fib] è la
definizione, quasi parola per parola, e si capisce guardandola; la seconda va capita. Quando i
dati stessi sono alberi, e lo saranno dal capitolo 5, la forma ad albero è quella naturale. Qui
serviva a vedere quanto possono distare due processi che calcolano la stessa cosa.

@section{Quanto costa}

Per confrontare i processi serve una misura, e deve essere grossolana di proposito: non importa
se un calcolo fa 100 passi o 130, importa che cosa succede quando il problema raddoppia. Si
guardano due cose, i @emph{passi} e la @emph{memoria}, e si chiede come crescono al crescere di
@italic{n}.

@tabular[#:sep @hspace[3] #:style 'boxed
  (list (list @bold{processo}                 @bold{passi}          @bold{memoria})
        (list "fattoriale ricorsivo"          "come n"              "come n")
        (list "fattoriale iterativo"          "come n"              "costante")
        (list "Fibonacci ad albero"           "esponenziali"        "come n")
        (list "Fibonacci iterativo"           "come n"              "costante"))]

«Come @italic{n}» vuol dire: problema doppio, costo doppio. «Costante»: problema doppio, costo
uguale. «Esponenziale»: un'unità in più, costo moltiplicato. C'è un quarto modo di crescere,
migliore di tutti questi, ed è il prossimo.

@section{Dimezzare}

Per elevare @italic{b} alla @italic{n} si può moltiplicare @italic{b} per sé stesso @italic{n}
volte.

@esempio[(define (power b n)
           (if (= n 0)
               1
               (* b (power b (- n 1)))))
         (power 2 10)]

Passi come @italic{n}. Ma @italic{b}@superscript{8} non chiede otto moltiplicazioni: è il
quadrato di @italic{b}@superscript{4}, che è il quadrato di @italic{b}@superscript{2}, che è il
quadrato di @italic{b}. Tre. Quando l'esponente è pari si può dimezzarlo; quando è dispari gli
si toglie uno, e torna pari.

@esempio[(define (fast-power b n)
           (cond [(= n 0) 1]
                 [(even? n) (square (fast-power b (/ n 2)))]
                 [else (* b (fast-power b (- n 1)))]))
         (fast-power 2 10)
         (fast-power 2 100)]

Raddoppiare @italic{n} costa @emph{una} moltiplicazione in più. Per un esponente di mille ne
bastano una quindicina; per un milione, una trentina. Questa crescita si chiama
@emph{logaritmica}, e ogni volta che un procedimento riesce a buttare via metà del problema a
ogni passo, la si ritrova.

@section{Il più antico}

Il massimo comun divisore di due numeri è il più grande numero che li divide entrambi. Euclide,
nel settimo libro degli @italic{Elementi}, osserva che i divisori comuni di @italic{a} e
@italic{b} sono gli stessi di @italic{b} e del resto di @italic{a} diviso @italic{b}. Dunque si
può sostituire la coppia con una più piccola, e poi ancora, finché il resto è zero.

@esempio[(define (euclid a b)
           (if (= b 0)
               a
               (euclid b (remainder a b))))
         (euclid 206 40)
         (euclid 1071 462)]

@verbatim{
(euclid 206 40)
(euclid 40 6)
(euclid 6 4)
(euclid 4 2)
(euclid 2 0)
2
}

Ha ventitré secoli ed è scritto, senza saperlo, nel modo che oggi diremmo migliore: la chiamata
è in coda, il processo è iterativo, e i passi crescono come il logaritmo dei numeri. Tre righe.
Chi programma da tempo conosce la sensazione di avere davanti qualcosa a cui non si può togliere
niente; questa procedura è uno dei posti dove la si prova prima.

@section[#:tag "processi-controluce"]{In controluce: dove stanno le promesse}

Torniamo alle due regole del primo capitolo. Per valutare @racket[(* n (factorial (- n 1)))] la
macchina deve valutarne le parti, e una delle parti è una chiamata che va lontano. Mentre quella
chiamata lavora, qualcuno deve tenere a mente che al ritorno c'è una moltiplicazione da fare, e
per quale numero. Le «operazioni in sospeso» sono questo: i luoghi in cui @bold{eval} si è
fermato a metà di una combinazione, in attesa di un valore.

La macchina li impila uno sull'altro, e quella pila ha un nome che chi programma ha già sentito:
lo @emph{stack}. Un processo ricorsivo è un processo che fa crescere la pila.

Una chiamata in coda è diversa per una ragione semplice: eval non si è fermato a metà di niente.
Non resta nulla da ricordare, e quindi nulla da impilare. Che in Scheme la chiamata in coda non
costi memoria non è dunque un'astuzia aggiunta dopo: è ciò che accade quando la macchina non
mette da parte quello che non le serve. Lo vedremo con i nostri occhi al capitolo 13, quando la
pila la costruiremo noi.

@section{Altrove}

@bold{I cicli.} Quasi tutti i linguaggi hanno parole apposta per ripetere, @tt{for} e
@tt{while}, e ne hanno bisogno, perché lì una procedura che si richiama consuma memoria a ogni
giro, anche quando la chiamata è in coda. Ecco @racket[sum-iter] in Python, riga per riga la
stessa:

@verbatim{
def sum_iter(total, n):
    if n == 0:
        return total
    return sum_iter(total + n, n - 1)

sum_iter(0, 1000000)    # RecursionError: maximum recursion depth exceeded
}

Python si ferma dopo un migliaio di chiamate annidate, per prudenza. Non è un difetto di chi ha
scritto la funzione: è una scelta di chi ha scritto il linguaggio, che ha preferito conservare
la traccia di ogni chiamata, utile quando si cerca un errore. Così in Python il ciclo va scritto
con @tt{while}, e la ricorsione resta per i casi in cui serve davvero.

Scheme sceglie al contrario, e lo mette nella definizione del linguaggio: la chiamata in coda
non costa. Ne segue che il ciclo non è un costrutto, ma un modo di usare la chiamata di
procedura; e che di costrutti, ancora una volta, ne serve uno di meno.

@bold{La pila.} Anche in Racket il processo ricorsivo consuma memoria, ma non c'è una soglia
fissata a mille: la pila cresce finché c'è memoria. Per questo @racket[(factorial 30)], nella
prima versione, non ha dato pensieri, e non ne darebbe nemmeno con numeri molto più grandi.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Ecco due modi di sommare due numeri naturali usando soltanto «più uno» e «meno uno».
        @racketblock[
          (define (inc n) (+ n 1))
          (define (dec n) (- n 1))

          (define (plus-a a b)
            (if (= a 0)
                b
                (inc (plus-a (dec a) b))))

          (define (plus-b a b)
            (if (= a 0)
                b
                (plus-b (dec a) (inc b))))]
        Si segua con la sostituzione @racket[(plus-a 4 5)] e @racket[(plus-b 4 5)]. Quale dei
        due processi è ricorsivo, quale iterativo? Lo si dica prima guardando soltanto il testo.}

  @item{@racket[power] genera un processo ricorsivo. Se ne scriva una versione che genera un
        processo iterativo, con la procedura d'aiuto nascosta all'interno.}

  @item{Più difficile: una @racket[fast-power] iterativa, che usi sempre un numero logaritmico
        di passi. Un aiuto: si tenga, accanto a @italic{b} e @italic{n}, un terzo numero
        @italic{a}, in modo che il prodotto @italic{a} · @italic{b}@superscript{n} non cambi mai
        da un passo all'altro. All'inizio @italic{a} vale 1; alla fine, quando @italic{n} è
        zero, la risposta è @italic{a}. Cercare una quantità che resta ferma mentre tutto il
        resto si muove è uno dei modi più sicuri di progettare un'iterazione.}

  @item{Il triangolo che in Italia porta il nome di Tartaglia ha 1 sui bordi, e ogni numero
        all'interno è la somma dei due che gli stanno sopra.
        @verbatim{
            1
           1 1
          1 2 1
         1 3 3 1
        1 4 6 4 1
        }
        Si scriva una procedura che, date la riga e la posizione, restituisce il numero. Che
        forma ha il processo?}

  @item{Nell'albero di @racket[(fib 5)], quante volte viene calcolato @racket[(fib 1)]? E in
        quello di @racket[(fib 6)]? Si riconosce la successione?}

  @item{Si supponga di non avere la moltiplicazione, ma soltanto l'addizione e due procedure,
        @racket[double] e @racket[halve], che raddoppiano e dimezzano un intero. Si scriva una
        moltiplicazione che usi un numero logaritmico di passi. È il metodo con cui
        moltiplicavano gli scribi egizi, e non è molto diverso da quello che fa oggi un
        processore.}]

Gli esercizi 1, 3 e 6 vengono da SICP (1.9, 1.16 e 1.17), il 4 dall'1.12.
