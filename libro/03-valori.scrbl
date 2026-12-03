#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "valori"]{Procedure come valori}

Quando in bottega una figura doveva tornare su più pareti, non la si ridisegnava ogni volta. La
si tracciava una volta sola su un grande foglio, il cartone, e se ne foravano i contorni con un
ago; poi si appoggiava il foglio al muro e vi si batteva sopra un sacchetto di polvere di
carbone. Sull'intonaco restava la figura, a puntini. Lo stesso cartone poteva servire per un angelo a
Firenze e, anni dopo, per un altro in una chiesa di provincia.

Il cartone non è un disegno: è ciò che hanno in comune molti disegni, reso un oggetto che si può
arrotolare, prestare, conservare. In questo capitolo facciamo la stessa cosa con le procedure.
Finora hanno ricevuto numeri e restituito numeri. Ora riceveranno e restituiranno altre
procedure, e potremo dare un nome non più a un calcolo, ma alla forma che molti calcoli
condividono.

@section{Tre somme che si somigliano}

La somma degli interi da @italic{a} a @italic{b}:

@esempio[(define (sum-integers a b)
           (if (> a b)
               0
               (+ a (sum-integers (+ a 1) b))))
         (sum-integers 1 10)]

La somma dei loro cubi:

@esempio[(define (cube x) (* x x x))
         (define (sum-cubes a b)
           (if (> a b)
               0
               (+ (cube a) (sum-cubes (+ a 1) b))))
         (sum-cubes 1 10)]

(3025 è il quadrato di 55, e non per caso: la somma dei primi cubi è sempre il quadrato della
somma dei primi numeri. Lo sapeva già Nicomaco, nel primo secolo.)

E una somma più strana, che Leibniz trovò nel 1674: 1/(1·3) + 1/(5·7) + 1/(9·11) + …, che si
avvicina, molto lentamente, a un ottavo di π.

@esempio[(define (pi-sum a b)
           (if (> a b)
               0
               (+ (/ 1.0 (* a (+ a 2)))
                  (pi-sum (+ a 4) b))))
         (* 8 (pi-sum 1 1000))]

Si mettano le tre procedure una sull'altra, in controluce, come tre fogli. Coincidono quasi
dappertutto. Cambiano due cose sole: che cosa si fa a ogni numero prima di sommarlo, e come si
passa al numero successivo. Tutto il resto è lo stesso disegno, ricopiato tre volte.

Un matematico per questo disegno ha un segno, Σ, e proprio perché ce l'ha può ragionare sulle
somme in generale invece che su ciascuna. A noi serve l'equivalente.

@section{Il cartone}

Si tratta di forare il disegno nei due punti in cui cambia, e di fare di quei due punti dei
parametri.

@esempio[(define (sum term a next b)
           (if (> a b)
               0
               (+ (term a)
                  (sum term (next a) next b))))]

@racket[term] e @racket[next] sono parametri come @racket[a] e @racket[b]. Soltanto, al loro
posto non arriveranno numeri ma procedure, e infatti nel corpo compaiono in testa a una
parentesi: @racket[(term a)], @racket[(next a)]. Non abbiamo dovuto imparare niente di nuovo per
scriverlo. La regola del primo capitolo diceva che la prima parte di una combinazione si valuta
come le altre, e che un nome ha per valore ciò che gli è stato dato: basta questo.

Le tre somme ora si dicono in una riga ciascuna.

@esempio[(define (inc n) (+ n 1))
         (define (identity x) x)
         (sum identity 1 inc 10)
         (sum cube 1 inc 10)]

@esempio[(define (pi-sum a b)
           (define (pi-term x) (/ 1.0 (* x (+ x 2))))
           (define (pi-next x) (+ x 4))
           (sum pi-term a pi-next b))
         (* 8 (pi-sum 1 1000))]

Una procedura che ne riceve altre come argomenti si dice @emph{di ordine superiore}. Il nome è
più solenne della cosa.

@section{Procedure senza nome}

Nell'ultima definizione c'è un fastidio. Per dire «avanza di quattro» abbiamo dovuto inventare
un nome, @racket[pi-next], che serve una volta e poi mai più. Quando in un conto serve il numero
4 lo si scrive, senza prima battezzarlo. Lo stesso si può fare con una procedura.

@esempio[(lambda (x) (+ x 4))]

Si legge: la procedura che, dato @racket[x], restituisce @racket[x] più 4. @racket[lambda] è una
forma speciale; il suo valore è una procedura, che non ha nome e non ne ha bisogno. La si usa
dove serve.

@esempio[((lambda (x) (+ x 4)) 10)
         (define (pi-sum a b)
           (sum (lambda (x) (/ 1.0 (* x (+ x 2))))
                a
                (lambda (x) (+ x 4))
                b))
         (* 8 (pi-sum 1 1000))]

La lettera viene da Alonzo Church, che negli anni Trenta, prima che esistesse un calcolatore,
studiò che cosa si può calcolare usando soltanto funzioni, e per scriverle scelse la λ. Lisp ne
ereditò il nome e l'idea.

E ora una piccola rivelazione su ciò che abbiamo fatto fin dal primo capitolo. Queste due
scritture sono la stessa cosa:

@racketblock[
  (define (square x) (* x x))
  (define square (lambda (x) (* x x)))]

La prima è un'abbreviazione della seconda. Non esistono due @racket[define], uno per i valori e
uno per le procedure: ce n'è uno solo, che lega un nome a un valore, e a volte quel valore è una
procedura. Dal primo capitolo diamo nomi a delle @racket[lambda] senza saperlo.

Con @racket[lambda] si può scrivere una cosa che sembra chiedere strumenti ben più pesanti:
l'area sotto una curva. La si approssima sommando tanti rettangoli sottili, e la somma ce
l'abbiamo già.

@esempio[(define (integral f a b dx)
           (* (sum f
                   (+ a (/ dx 2.0))
                   (lambda (x) (+ x dx))
                   b)
              dx))
         (integral cube 0 1 0.01)
         (integral cube 0 1 0.001)]

Il valore esatto è un quarto. A @racket[integral] si può dare qualunque funzione: è un attrezzo
che lavora su altri attrezzi.

@section{Nomi per un momento}

Capita di volere un nome che duri solo il tempo di un'espressione, per non scrivere due volte lo
stesso conto. C'è una forma apposta, @racket[let].

@esempio[(define (cylinder-area r h)
           (let ([base (* pi r r)]
                 [side (* 2 pi r h)])
             (+ base base side)))
         (cylinder-area 1 2)]

Dentro il @racket[let], e solo lì, @racket[base] e @racket[side] hanno un valore. Ma non è una
cosa nuova nemmeno questa. Un nome che vale qualcosa soltanto dentro un corpo lo conosciamo già:
è un parametro. @racket[let] è un altro modo di scrivere una @racket[lambda] applicata subito.

@esempio[((lambda (base side)
            (+ base base side))
          (* pi 1 1)
          (* 2 pi 1 2))]

È la seconda volta in poche pagine che una forma in apparenza nuova si rivela un vestito di una che avevamo. Il
linguaggio ha un nocciolo molto piccolo, e buona parte di ciò che si vede in superficie è
comodità. Converrà ricordarsene al capitolo 10, quando il nocciolo dovremo scriverlo noi: sarà
breve per questa ragione.

@section{Procedure che fabbricano procedure}

Una procedura può ricevere procedure. Può anche restituirne.

@esempio[(define (adder n)
           (lambda (x) (+ x n)))
         (define add5 (adder 5))
         (add5 10)
         ((adder 100) 1)]

@racket[adder] non somma: fabbrica sommatori. @racket[(adder 5)] è una procedura, e la si può
tenere da parte con un nome, oppure usarla sul posto, mettendola in testa a una parentesi.

Una domanda sorge da sola. Quando @racket[add5] viene chiamata, @racket[adder] ha finito da un
pezzo. Dove ha trovato @racket[n]? Il modello di sostituzione risponde senza scomporsi: applicare
@racket[adder] a 5 vuol dire mettere 5 al posto di @racket[n] nel corpo, e il corpo è
@racket[(lambda (x) (+ x n))]. Dunque @racket[add5] è @racket[(lambda (x) (+ x 5))]: il 5 c'è
scritto dentro. Una procedura che si porta dietro i valori del luogo in cui è nata si chiama
@emph{chiusura}. È la visibilità lessicale del capitolo scorso, vista dall'altro capo: allora
una procedura interna vedeva i nomi di quella che la conteneva; ora continua a vederli anche
dopo che quella è tornata.

Con questo attrezzo si possono costruire procedure a partire da procedure, come si costruiscono
numeri a partire da numeri.

@esempio[(define (compose f g)
           (lambda (x) (f (g x))))
         (define square-then-inc (compose inc square))
         (square-then-inc 6)
         ((compose square inc) 6)]

@section{Un vecchio lavoro, rifatto}

Chi ha una calcolatrice con il tasto del coseno può fare un esperimento: scrivere un numero
qualunque e premere il tasto, ancora e ancora. Le cifre ballano, poi si calmano, e infine si
fermano su 0,739. Quel numero è un @emph{punto fisso} del coseno: un @italic{x} tale che
cos @italic{x} = @italic{x}. Premere di nuovo non cambia più niente.

Premere un tasto finché il risultato non si muove più è un procedimento, e si può scrivere per
una funzione qualunque.

@esempio[(define tolerance 0.00001)
         (define (fixed-point f first-guess)
           (define (close-enough? v1 v2)
             (< (absolute (- v1 v2)) tolerance))
           (define (try guess)
             (let ([next (f guess)])
               (if (close-enough? guess next)
                   next
                   (try next))))
           (try first-guess))
         (fixed-point cos 1.0)]

Che cosa c'entra con noi? La radice di @italic{x} è il numero @italic{y} per cui
@italic{y} · @italic{y} = @italic{x}, cioè per cui @italic{y} = @italic{x}/@italic{y}. È un
punto fisso della funzione che manda @italic{y} in @italic{x}/@italic{y}. Purtroppo premendo
quel tasto le cifre non si calmano mai: da un tentativo @italic{y} si va a @italic{x}/@italic{y},
e da lì si torna esattamente a @italic{y}, avanti e indietro per sempre.

Il rimedio è non saltare fino in fondo: fermarsi a metà strada fra dove si è e dove la funzione
vorrebbe portarci. Si chiama @emph{smorzare}, e si applica a qualunque funzione, quindi è una
procedura che prende una funzione e ne restituisce un'altra.

@esempio[(define (average-damp f)
           (lambda (x) (average x (f x))))
         ((average-damp square) 10)]

Ed ecco la radice quadrata.

@esempio[(define (square-root x)
           (fixed-point (average-damp (lambda (y) (/ x y)))
                        1.0))
         (square-root 2)]

Si confronti con quella del primo capitolo. Là c'erano cinque procedure, e il metodo stava
sparso fra tutte. Qui la definizione dice in una riga che cosa si sta facendo: si cerca un punto
fisso, di una funzione smorzata, che è @italic{y} ↦ @italic{x}/@italic{y}. Le tre idee hanno
tre nomi, e ciascuna si può riusare da sola. Per la radice cubica cambia soltanto la funzione.

@esempio[(define (cube-root x)
           (fixed-point (average-damp (lambda (y) (/ x (square y))))
                        1.0))
         (cube-root 27)]

Il programma è lo stesso del primo capitolo, e fa gli stessi conti. Quello che è cambiato è
quanto del nostro pensiero vi si legge.

Un ultimo esempio, per misurare fin dove si arriva. La derivata non è un numero: è
un'operazione che da una funzione ne ricava un'altra. Detta così, è già una procedura.

@esempio[(define dx 0.00001)
         (define (deriv g)
           (lambda (x)
             (/ (- (g (+ x dx)) (g x))
                dx)))
         ((deriv cube) 5)]

La derivata di @italic{x}@superscript{3} è 3@italic{x}@superscript{2}, che in 5 vale 75.

@section{Cittadini di prima classe}

Christopher Strachey, negli anni Sessanta, propose di distinguere in un linguaggio i cittadini
di prima classe da quelli di seconda. I primi sono le cose a cui il linguaggio non pone
restrizioni:

@itemlist[
  @item{possono avere un nome;}
  @item{possono essere passate come argomenti;}
  @item{possono essere restituite come risultati;}
  @item{possono stare dentro una struttura di dati.}]

In quasi tutti i linguaggi i numeri godono di tutti e quattro i diritti. In Lisp ne godono anche
le procedure, dal 1958. Dei primi tre abbiamo fatto uso in questo capitolo; il quarto aspetta
che ci siano le strutture di dati, e cominciano alla prossima pagina.

@section[#:tag "valori-controluce"]{In controluce: che cosa fa eval con una lambda}

Fino al capitolo scorso si poteva pensare che le procedure fossero un altro genere di cosa
rispetto ai valori: stavano in testa alle parentesi, e i valori stavano dietro. Ora sappiamo che
non c'è un altro genere. Guardiamo che cosa questo chiede alle due regole.

A @bold{eval} chiede una forma speciale in più. Davanti a @racket[(lambda (x) (+ x n))] eval non
deve valutare il corpo: non può, @racket[x] non ha ancora un valore. Deve @emph{fabbricare} un
oggetto, la procedura, mettendoci dentro tre cose: i parametri, il corpo così com'è, e un modo
per ritrovare i nomi del luogo di nascita, come @racket[n]. Con la sostituzione, il terzo
ingrediente è già sciolto nel corpo; al capitolo 8 dovremo conservarlo a parte, e si chiamerà
ambiente.

Ad @bold{apply} non chiede niente di nuovo. Riceve quell'oggetto, ne prende i parametri e il
corpo, e valuta il corpo con gli argomenti al loro posto, come ha sempre fatto.

E c'è un dettaglio del primo capitolo che ora mostra a che cosa serviva. Si era detto che la
prima parte di una combinazione viene valutata come tutte le altre. Per questo si può scrivere
@racket[((adder 5) 10)]: in testa non c'è un nome ma un'espressione, eval la valuta, ne esce una
procedura, e apply la applica. Un linguaggio in cui in testa può stare soltanto un nome non
potrebbe farlo.

Nel valutatore che scriveremo, tutto questo capitolo sarà due righe: una in eval, che davanti a
una @racket[lambda] costruisce la procedura, e una in apply, che la apre.

@section{Altrove}

Le procedure come valori sono l'idea di Lisp che più ha viaggiato. Oggi le hanno quasi tutti, ma
ciascuno a modo suo, e i modi sono istruttivi.

@bold{JavaScript} le ha per intero, e non è un caso: nel 1995 Brendan Eich fu assunto da
Netscape con la promessa che avrebbe messo Scheme nel browser. Poi gli fu chiesto che somigliasse
a Java, ma sotto la sintassi il cuore rimase quello.

@verbatim{
const adder = n => x => x + n;
const add5 = adder(5);
add5(10)                      // 15
}

@bold{Python} ha @tt{lambda}, ma zoppa: il corpo può essere una sola espressione.

@verbatim{
add5 = lambda x: x + 5        # va bene
lambda x: if x < 0: ...       # errore di sintassi
}

La ragione è quella incontrata nel primo capitolo. In Python @tt{if}, @tt{while} e
l'assegnamento sono istruzioni, e un'istruzione non può stare dentro un'espressione; dunque non
può stare dentro una @tt{lambda}. Dove tutto è espressione, il problema non si pone. Le scelte
di un linguaggio si tengono l'una con l'altra più di quanto sembri.

@bold{C} ha i puntatori a funzione: una funzione si può passare e restituire, ma non la si può
@emph{fabbricare} mentre il programma gira. Non c'è modo di scrivere @racket[adder], perché non
c'è dove mettere @racket[n]. Ci sono le funzioni come valori, ma mancano le chiusure, ed è la
metà che conta.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{@racket[sum] genera un processo ricorsivo. La si riscriva in modo che generi un processo
        iterativo.}

  @item{Si scriva @racket[product], l'analogo di @racket[sum] per le moltiplicazioni, e la si
        usi per definire @racket[factorial] in una riga.}

  @item{@racket[sum] e @racket[product] si somigliano quanto si somigliavano le tre somme
        dell'inizio. Si faccia un altro cartone: una procedura @racket[accumulate] che riceve
        anche l'operazione con cui combinare i termini e il valore da cui partire, e si
        ridefiniscano @racket[sum] e @racket[product] per mezzo suo.}

  @item{Data questa definizione,
        @racketblock[
          (define (f g)
            (g 2))]
        @racket[(f square)] vale 4. Che cosa succede valutando @racket[(f f)]? Lo si segua con
        la sostituzione prima di provare.}

  @item{Si scriva @racket[repeated], che data una procedura @racket[f] e un numero @italic{n}
        restituisce la procedura che applica @racket[f] @italic{n} volte:
        @racket[((repeated square 2) 5)] vale 625. Conviene usare @racket[compose].}

  @item{Sia @racket[double] la procedura che, data una procedura di un argomento, restituisce
        quella che la applica due volte: @racket[((double inc) 5)] vale 7. Quanto vale
        @racket[(((double (double double)) inc) 5)]? Si risponda prima di chiederlo a Racket; la
        risposta non è 13.}

  @item{@racket[deriv] ci dà la derivata di una funzione. Il metodo di Newton, nella sua forma
        generale, dice che uno zero di @italic{g} è un punto fisso di
        @italic{x} ↦ @italic{x} − @italic{g}(@italic{x})/@italic{g}′(@italic{x}). Si scriva
        @racket[newton], che data @italic{g} e un tentativo ne trova uno zero, e con essa una
        terza @racket[square-root].}]

Gli esercizi vengono quasi tutti da SICP: 1.30, 1.31, 1.32, 1.34, 1.43, 1.41.

@section[#:style 'unnumbered #:tag "fine-parte-1"]{Fine della prima parte}

I colori sono macinati. Con espressioni, nomi, procedure e scelte, e con le procedure trattate
da valori, si può già calcolare tutto ciò che è calcolabile: al calcolo di Church bastava ancora
meno. Ma finora abbiamo maneggiato soltanto numeri, uno alla volta. Un punto ha due coordinate,
una frazione un numeratore e un denominatore, una frase molte parole. Per tenere insieme le cose
che vanno insieme serve la colla, e la colla, in Lisp, è una sola: la coppia. Da lì comincia il
disegno.
