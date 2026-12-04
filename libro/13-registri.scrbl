#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "registri"]{Registri e stack}

Un affresco si dipinge sull'intonaco ancora umido, un pezzo al giorno. Ma prima, sullo strato
ruvido che sta sotto, il pittore tracciava a pennello tutto il disegno, con una terra rossa
che veniva da Sinope, sul Mar Nero: la sinopia. Poi, giornata dopo giornata, la copriva con
l'intonaco fresco e ci dipingeva sopra. A lavoro finito del disegno non restava niente da
vedere, e reggeva tutto.

Nel luglio del 1944 una granata incendiò il tetto del Camposanto di Pisa, e il piombo fuso colò
sugli affreschi. Per salvarli i restauratori li staccarono dal muro, e sotto trovarono le
sinopie, intatte dopo sei secoli. Oggi hanno un museo loro, dall'altra parte della piazza.

Anche la nostra macchina ha qualcosa sotto che non abbiamo mai guardato. Al capitolo 10 lo si
è detto senza giri di parole: la ricorsione del nostro linguaggio riposa sulla ricorsione di
Racket. In questo capitolo stacchiamo l'affresco.

@section{Chi ricorda le moltiplicazioni}

Si torni al disegno del capitolo 2, il fattoriale che si gonfia e si sgonfia. Nella discesa
ogni riga lascia una moltiplicazione in sospeso, e qualcuno deve ricordarle tutte finché non si
tocca il fondo. Chi?

Nella macchina del capitolo 10 la risposta sta in una riga che pare innocua, il ramo delle
combinazioni:

@racketblock[(m-apply (m-eval (car expr) env)
                      (map (lambda (e) (m-eval e env))
                           (cdr expr)))]

Per valutare @racket[(* n (factorial (- n 1)))], @racket[m-eval] chiama sé stessa sull'ultimo
argomento, e intanto aspetta: quando la chiamata tornerà, dovrà ancora finire il @racket[map] e
poi chiamare @racket[m-apply]. Quell'attesa non è scritta in nessuna struttura dati nostra. La
tiene Racket, da qualche parte, per conto nostro.

Una macchina di ferro non ha un «da qualche parte». Ha poche caselle di dimensione fissa, i
@emph{registri}, una memoria in cui scrivere, e un'istruzione per saltare a un altro punto del
programma. Non sa aspettare. Se vogliamo sapere su che cosa poggia la ricorsione, dobbiamo
riscriverla in modo che nessuno aspetti niente.

@section{Dire che cosa resta da fare}

Il primo passo è dare un nome a ciò che è in sospeso. Quando @racket[factorial] chiama sé
stessa, ciò che resta da fare è «prendi il risultato e moltiplicalo per @italic{n}». Una cosa
che aspetta un valore per farne qualcosa è una procedura di un argomento. Passiamola
esplicitamente.

@esempio[(define (fact-k n k)
           (if (= n 1)
               (k 1)
               (fact-k (- n 1)
                       (lambda (value) (k (* n value))))))
         (fact-k 6 (lambda (value) value))]

@racket[fact-k] riceve, oltre al numero, il @emph{resto del calcolo}: che cosa fare del
risultato quando ci sarà. Arrivata a 1 non restituisce 1: lo consegna a @racket[k]. Negli altri
casi chiama sé stessa con un resto più lungo: «moltiplica per @italic{n}, e poi fa' ciò che
restava prima». Chi la chiama da fuori le dà il resto più semplice che c'è: restituisci il
valore e basta.

Questo resto ha un nome, @emph{continuazione}, e scrivere un programma così si dice scriverlo
nello stile del passaggio di continuazioni.

Si guardi ora dove stanno le chiamate. Quella a @racket[fact-k] è l'ultima cosa che
@racket[fact-k] fa. Quella a @racket[k], dentro la @racket[lambda], è l'ultima cosa che la
@racket[lambda] fa. Sono tutte chiamate in coda: per il capitolo 2, nessuna consuma memoria, e
nessuno aspetta nessuno. Le moltiplicazioni in sospeso non sono sparite. Hanno cambiato posto:
prima le ricordava Racket, ora stanno dentro @racket[k], che cresce a ogni giro.

@section{Il resto del calcolo è un dato}

Una @racket[lambda] però è una scatola chiusa: non si stampa, non si può guardare dentro.
Apriamola.

Al capitolo 8 si è visto di che cosa è fatta una procedura: un testo, e l'ambiente in cui è
nata. Le @racket[lambda] che @racket[fact-k] fabbrica hanno tutte lo stesso testo; cambia solo
ciò che ricordano, cioè un numero @italic{n} e la continuazione precedente. Allora il testo si
può scrivere una volta sola, da un'altra parte, e della continuazione basta tenere i numeri:
una lista. La continuazione iniziale, quella che non ha niente da fare, è la lista vuota.

@esempio[(define (fact-down n stack)
           (if (= n 1)
               (fact-up 1 stack)
               (fact-down (- n 1) (cons n stack))))
         (define (fact-up value stack)
           (if (null? stack)
               value
               (fact-up (* (car stack) value) (cdr stack))))
         (fact-down 6 '())]

@racket[fact-down] scende, e a ogni passo mette da parte un numero. @racket[fact-up] è il
testo che stava nelle @racket[lambda]: prende il primo numero messo da parte, moltiplica, e
prosegue con gli altri. Quando @racket[fact-down] tocca il fondo, la lista è questa, e la
risalita si può far partire a mano:

@esempio[(fact-up 1 '(2 3 4 5 6))]

Quella lista è la @emph{pila}, in inglese @emph{stack}: si aggiunge in cima e si toglie dalla
cima. È il disegno del capitolo 2 visto di lato. La colonna di moltiplicazioni aperte che là
cresceva verso destra, qui è una lista che cresce di un elemento per riga, e poi cala.

Ora ogni cosa è alla portata del ferro. Ci sono tre registri, @racket[n], @racket[value] e
@racket[stack], e due cicli. Una chiamata in coda che passa degli argomenti non è altro che
«scrivi i registri e salta»: Guy Steele, che con Sussman inventò Scheme, lo scrisse nel 1977 in
un articolo dal titolo @italic{Lambda: the ultimate GOTO}. La ricorsione è diventata un ciclo e
una memoria in cui si scrive e si legge. Non poggia su nient'altro.

Il passaggio dalle @racket[lambda] alla lista lo descrisse John Reynolds nel 1972. È una
barriera di astrazione del capitolo 4 percorsa al contrario: là una coppia diventava una
procedura, qui una procedura diventa un dato.

@section{La macchina, senza prestiti}

Facciamo lo stesso alla pagina del capitolo 10. La nuova macchina ha un argomento in più, la
pila @racket[k], e tre procedure invece di due:

@itemlist[
  @item{@racket[c-eval] guarda l'espressione. Se il valore è subito disponibile lo consegna
        alla pila. Se prima bisogna valutare una parte, mette sulla pila un biglietto con ciò
        che resterà da fare, e passa alla parte;}
  @item{@racket[c-continue] riceve un valore, toglie il biglietto in cima alla pila e fa ciò
        che dice;}
  @item{@racket[c-apply] applica una procedura, come sempre.}]

Un biglietto è una lista con il cartiglio, come al capitolo 7. Ne servono di tre specie, una
per ogni punto in cui @racket[m-eval] chiamava sé stessa e poi aveva ancora da fare: la domanda
di un @racket[if], l'espressione di un @racket[define], le parti di una combinazione.

Ci mettiamo dentro anche un contatore, che ricorda quanto è stata alta la pila.

@esempio[(define deepest 0)
         (define (c-eval expr env k)
           (set! deepest (max deepest (length k)))
           (cond [(self-evaluating? expr) (c-continue k expr)]
                 [(symbol? expr) (c-continue k (lookup expr env))]
                 [(tagged? expr 'quote) (c-continue k (cadr expr))]
                 [(tagged? expr 'if)
                  (c-eval (cadr expr)
                          env
                          (cons (list 'if-rest (caddr expr) (cadddr expr) env)
                                k))]
                 [(tagged? expr 'lambda)
                  (c-continue k (make-procedure (cadr expr) (caddr expr) env))]
                 [(tagged? expr 'define)
                  (c-eval (caddr expr)
                          env
                          (cons (list 'define-rest (cadr expr) env)
                                k))]
                 [(pair? expr)
                  (c-eval (car expr)
                          env
                          (cons (list 'parts-rest (cdr expr) '() env)
                                k))]
                 [else (error "non so valutare" expr)]))]

Nessun ramo aspetta. Dove @racket[m-eval] diceva «valuta la domanda, e poi scegli»,
@racket[c-eval] dice «valuta la domanda», e il «poi scegli» lo scrive su un biglietto
@racket['if-rest], con i due rami e l'ambiente. Per una combinazione il biglietto
@racket['parts-rest] porta le parti ancora da valutare e quelle già fatte, che all'inizio non
ci sono.

@esempio[(define (c-continue k value)
           (if (null? k)
               value
               (let ([ticket (car k)]
                     [rest (cdr k)])
                 (cond [(tagged? ticket 'if-rest)
                        (c-eval (if value (cadr ticket) (caddr ticket))
                                (cadddr ticket)
                                rest)]
                       [(tagged? ticket 'define-rest)
                        (c-continue rest
                                    (define-variable! (cadr ticket)
                                                      value
                                                      (caddr ticket)))]
                       [(tagged? ticket 'parts-rest)
                        (let ([todo (cadr ticket)]
                              [done (cons value (caddr ticket))]
                              [env (cadddr ticket)])
                          (if (null? todo)
                              (let ([all (reverse done)])
                                (c-apply (car all) (cdr all) rest))
                              (c-eval (car todo)
                                      env
                                      (cons (list 'parts-rest (cdr todo) done env)
                                            rest))))]))))
         (define (c-apply proc args k)
           (cond [(procedure? proc)
                  (c-continue k (apply proc args))]
                 [(tagged? proc 'procedure)
                  (c-eval (procedure-body proc)
                          (extend-env (procedure-parameters proc)
                                      args
                                      (procedure-env proc))
                          k)]
                 [else (error "non è una procedura" proc)]))]

Con la pila vuota il calcolo è finito, e il valore è la risposta. Altrimenti il biglietto in
cima dice come proseguire. Quello di una combinazione è il più lungo: aggiunge il valore
arrivato alle parti fatte; se ne restano da valutare passa alla prossima, rimettendo sulla pila
un biglietto aggiornato; se sono finite, la prima è la procedura e le altre gli argomenti. Era
il @racket[map] del capitolo 10, e la sua ricorsione nascosta ora è scritta.

Si controlli una cosa, riga per riga: ogni chiamata fra queste tre procedure è in coda. Sono
tre punti di un programma che si saltano addosso, con cinque registri: l'espressione,
l'ambiente, la pila, il valore, e la procedura con i suoi argomenti. Di Racket usiamo ancora i
numeri, le coppie e la memoria. La ricorsione no.

@esempio[(define c-env
           (extend-env primitive-names primitive-values '()))
         (define (c-run expr)
           (c-eval expr c-env '()))
         (c-run '(* (+ 1 2) (+ 3 4)))
         (c-run '(define factorial
                   (lambda (n)
                     (if (= n 1)
                         1
                         (* n (factorial (- n 1)))))))
         (c-run '(factorial 6))]

@section{Quanto è alta la pila}

Il contatore serve a questo. Azzeriamolo prima di un calcolo, e leggiamolo dopo.

@esempio[(define (height-of expr)
           (set! deepest 0)
           (c-run expr)
           deepest)
         (height-of '(factorial 5))
         (height-of '(factorial 10))
         (height-of '(factorial 20))]

La pila cresce con @italic{n}, un biglietto in più per ogni chiamata: è il processo ricorsivo
lineare del capitolo 2, misurato. Ora l'altro fattoriale, quello che tiene il prodotto parziale.

@esempio[(c-run '(define fact-iter
                   (lambda (product counter max-count)
                     (if (> counter max-count)
                         product
                         (fact-iter (* counter product)
                                    (+ counter 1)
                                    max-count)))))
         (c-run '(fact-iter 1 1 20))
         (height-of '(fact-iter 1 1 5))
         (height-of '(fact-iter 1 1 10))
         (height-of '(fact-iter 1 1 20))]

Ferma. Al capitolo 2 era una promessa di Scheme, da prendere sulla parola: una chiamata in coda
non consuma memoria. Qui si vede da dove viene, e sono due righe. In @racket[c-continue] il
biglietto di un @racket[if] viene tolto dalla pila @emph{prima} di valutare il ramo scelto. E
in @racket[c-apply] il corpo della procedura riceve @racket[k] così com'è: applicare una
procedura non mette niente sulla pila. Sulla pila ci va soltanto ciò che resta da fare
@emph{dopo}, e dopo una chiamata in coda non resta niente.

Una macchina che a ogni chiamata mette da parte un biglietto «torna qui», che ci sia qualcosa
da fare al ritorno o no, perde questa proprietà. È la scelta di Python, di Go e di quasi tutti
gli altri, ed è la riga «chiamata in coda garantita» della tavola del capitolo scorso. Non è
una proprietà profonda dei linguaggi. È una riga della macchina.

@section{Fermarsi, e riprendere}

Avere il resto del calcolo in mano come dato permette una cosa che con la macchina del capitolo
10 non si poteva nemmeno pensare: fermare un calcolo a metà, metterlo in un cassetto, e
riprenderlo più tardi.

Diamo al nostro linguaggio una procedura @racket[ask], per fare una domanda a chi sta fuori. La
macchina non sa rispondere. Quindi non risponde: si ferma, e restituisce la domanda insieme
alla pila. Basta un ramo in @racket[c-apply].

@esempio[(define (c-apply proc args k)
           (cond [(eq? proc 'ask)
                  (list 'asking (car args) k)]
                 [(procedure? proc)
                  (c-continue k (apply proc args))]
                 [(tagged? proc 'procedure)
                  (c-eval (procedure-body proc)
                          (extend-env (procedure-parameters proc)
                                      args
                                      (procedure-env proc))
                          k)]
                 [else (error "non è una procedura" proc)]))
         (define-variable! 'ask 'ask c-env)]

@esempio[(define paused
           (c-run '(* 2 (+ 1 (ask "quanti anni hai?")))))
         (cadr paused)
         (map car (caddr paused))]

Il calcolo non è finito e non è fallito: è sospeso. Ciò che abbiamo in mano è una domanda, e
una pila con due biglietti: resta da fare una somma, e poi una moltiplicazione. Chi conosce la
risposta la consegna alla pila, e il calcolo riparte da dove era.

@esempio[(c-continue (caddr paused) 20)
         (c-continue (caddr paused) 30)]

Due volte, con due risposte. La pila è una lista come le altre: consegnarle un valore non la
consuma.

Manca solo qualcuno che risponda finché ci sono domande. Lo chiamiamo il mondo, ed è una
procedura da una domanda a una risposta.

@esempio[(define (serve result world)
           (if (tagged? result 'asking)
               (serve (c-continue (caddr result)
                                  (world (cadr result)))
                      world)
               result))
         (define area '(* (ask "larghezza") (ask "altezza")))
         (serve (c-run area)
                (lambda (question)
                  (if (equal? question "larghezza") 3 4)))
         (serve (c-run area)
                (lambda (question) 10))]

Lo stesso programma, due mondi. E si noti chi fa che cosa. La macchina calcola finché può, e
non tocca mai niente fuori di sé: quando le serve qualcosa lo dice, e si ferma. @racket[serve]
non calcola niente: porta le domande al mondo e le risposte alla pila. Chi vuole provare il
programma senza disturbare nessuno gli dà un mondo finto, come il secondo.

Questa divisione, un calcolo che chiede e qualcuno fuori che risponde, è il modo in cui
bottega parla con tutto ciò che non è bottega. La ritroveremo al capitolo 17, con i tipi a dire
che cosa si può chiedere e che cosa torna.

@section[#:tag "registri-controluce"]{In controluce: le due regole, e una terza}

Eval e apply ci sono ancora, e si chiamano ancora a vicenda. Ma fra loro ora c'è una terza
regola, che prima non si vedeva perché la eseguiva Racket in silenzio: @emph{continua}. Ogni
punto in cui la vecchia macchina aspettava è diventato una specie di biglietto.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{nella macchina del capitolo 10}              @bold{qui})
        (list "valuta la domanda, e poi scegli il ramo"          "il biglietto if-rest")
        (list "valuta l'espressione, e poi scrivi nel registro"  "il biglietto define-rest")
        (list "il map sulle parti, e poi apply"                  "il biglietto parts-rest")
        (list "restituire un valore a chi aspetta"               "c-continue")
        (list "chi aspetta"                                      "la pila k"))]

Al capitolo 10 si diceva che la pagina non spiegava il linguaggio a partire da qualcosa di più
semplice. Questa lo fa un po' di più: spiega la ricorsione con una lista e tre cicli. Usa
ancora @racket[if] per fare @racket[if], ma un @racket[if] che non lascia niente in sospeso, e
quello un processore lo ha: è un salto condizionato.

Dei due passaggi promessi al capitolo scorso, questo era quello verso il basso. Manca un pezzo
che non costruiamo: unire questa macchina con l'@racket[analyze] del capitolo 11, cioè leggere
il programma una volta sola e scrivere, al posto delle @racket[lambda], la lista delle
istruzioni che @racket[c-eval] eseguirebbe. È un compilatore, e SICP gli dedica le ultime
cento pagine. Chi è arrivato fin qui può leggerle.

@section{Altrove}

@bold{La pila che si vede.} Quando un programma Python si ferma per un errore stampa un
elenco di righe, «in questa funzione, chiamata da quest'altra, chiamata da…». È la pila,
letta dalla cima: l'elenco di chi stava aspettando. E poiché Python mette un biglietto a ogni
chiamata, anche in coda, una ricorsione profonda la esaurisce: di norma dopo mille chiamate
l'interprete si rifiuta di proseguire.

@bold{Fermarsi e riprendere} altrove è una forma speciale. In JavaScript e in Python una
funzione può contenere @tt{yield}:

@verbatim{
function* area() {
  const w = yield "larghezza";
  const h = yield "altezza";
  return w * h;
}
const calc = area();
calc.next();        // { value: "larghezza", done: false }
calc.next(3);       // { value: "altezza",   done: false }
calc.next(4);       // { value: 12,          done: true  }
}

È il nostro @racket[ask], con @tt{next} al posto di @racket[c-continue]. Su questo meccanismo
è costruito @tt{await}, con cui un programma aspetta la rete senza tenere ferma la macchina.
C'è una differenza: quel calcolo sospeso si può riprendere una volta sola. Il nostro è una
lista, e lo abbiamo ripreso due volte.

@bold{La pila come dato del programma.} Scheme fa un passo in più, e consegna la continuazione
al programma stesso, come procedura.

@esempio[(+ 1 (call-with-current-continuation
               (lambda (k) (* 100 (k 10)))))]

@racket[k] è «aggiungi 1 e restituisci». Chiamarla butta via ciò che si stava facendo, la
moltiplicazione per cento, e prosegue da lì. Con questo solo strumento si costruiscono le
eccezioni, i generatori, il ritorno anticipato da un ciclo: tutte cose che negli altri
linguaggi sono forme speciali distinte.

@bold{Una pila per ciascuno.} In Go ogni attività concorrente, una @emph{goroutine}, ha la sua
pila, che nasce di pochi kilobyte e viene allungata quando serve. Per questo se ne possono
avere centinaia di migliaia: una pila, lo si è visto, è soltanto memoria in cui stanno dei
biglietti.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva @racket[fib-k], Fibonacci nello stile del passaggio di continuazioni. Qui le
        chiamate ricorsive sono due: che cosa deve ricordare la continuazione della prima?}

  @item{Si faccia a @racket[fib-k] ciò che si è fatto a @racket[fact-k]: le @racket[lambda]
        diventano biglietti in una lista. Quante specie di biglietto servono?}

  @item{Si aggiunga @racket[let] a @racket[c-eval], come forma derivata, con la
        @racket[let->application] del capitolo 10. Serve un biglietto nuovo?}

  @item{Si definisca nella macchina una procedura che calcola la lunghezza di una lista, prima
        con un processo ricorsivo e poi con uno iterativo, e si misuri l'altezza della pila
        nei due casi per liste di lunghezza diversa. (Le liste si scrivono con
        @racket[quote].)}

  @item{Si cambi @racket[c-apply] in modo che a ogni applicazione di una procedura composta
        metta sulla pila un biglietto @racket['return], che @racket[c-continue] toglie senza
        fare altro. Si misuri di nuovo @racket[fact-iter]. È la macchina di Python.}

  @item{Con la macchina dell'esercizio precedente, si scriva una procedura che, data una
        pila, restituisce l'elenco dei biglietti @racket['return] che contiene. Perché la
        nostra macchina, quella senza questi biglietti, non potrebbe dare a chi cerca un
        errore un elenco altrettanto utile? È la ragione che Python dichiara per la sua
        scelta.}

  @item{Si aggiunga una forma @racket[(try expr fallback)]: se durante la valutazione di
        @racket[expr] viene chiamata la procedura @racket[fail], il valore dell'intera forma
        è quello di @racket[fallback]. (Un biglietto che fa da segno, e una ricerca nella
        pila.)}

  @item{Più difficile: si dia al linguaggio @racket[call-with-current-continuation]. Che cosa
        diventa la pila, perché @racket[c-apply] la possa applicare a un argomento?}

  @item{Si scriva un mondo per @racket[serve] che, oltre a rispondere, tiene l'elenco di tutte
        le domande che gli sono state fatte. Poi si scriva un programma che fa una seconda
        domanda soltanto se la risposta alla prima supera un certo numero. Guardando il solo
        testo del programma, si può dire quante domande farà?}]

Gli esercizi 4 e 5 vengono da SICP (5.26–5.28), e la macchina di questo capitolo è una
riduzione del suo valutatore a controllo esplicito (5.4).

@section[#:style 'unnumbered #:tag "fine-parte-5"]{Fine della quinta parte}

Siamo scesi di un piano, e sotto la ricorsione abbiamo trovato una lista. Ne risaliamo con una
cosa che prima non avevamo: il resto di un calcolo si può tenere in mano, guardare, mettere da
parte, consegnare a qualcun altro.

Ci servirà. Ma prima c'è l'altro passaggio rimasto, quello che non traduce il programma e non
lo esegue: lo legge, e dice che cosa se ne può sapere. L'ultimo esercizio ne dà la misura. Di
un programma che chiede al mondo e poi decide, quante domande farà non lo si sa leggendolo; di
uno che non decide sulle risposte, sì. Quanto si può sapere prima dipende da come il programma
è fatto, e ci sono linguaggi costruiti perché si possa sapere molto.
