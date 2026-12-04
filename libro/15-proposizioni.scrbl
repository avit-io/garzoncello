#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "proposizioni"]{Proposizioni come tipi}

Il fiorino d'oro di Firenze pesava tre grammi e mezzo, e in tutta Europa lo si accettava senza
discutere. Ma l'oro è tenero: passando di mano una moneta si consuma, e c'era chi la aiutava
con una lima. Così chi riceveva un pagamento importante avrebbe dovuto pesare ogni pezzo.

I fiorentini trovarono di meglio. La Zecca pesava le monete una volta, le chiudeva in un
sacchetto di cuoio e ci metteva il proprio sigillo. Da quel momento il sacchetto girava
chiuso, e nessuno pesava più niente: bastava guardare che il sigillo fosse intatto. Si
chiamava fiorino di suggello.

Il sigillo è una prova che viaggia insieme alla cosa provata. Chi la riceve non rifà il
controllo, perché qualcuno l'ha fatto prima, una volta, e ne ha lasciato il segno. In questo
capitolo diamo ai tipi il modo di chiedere un sigillo.

@section{Il buco}

Il capitolo scorso si è chiuso su una divisione.

@esempio[(judge '(/ 1 0))]

Il controllore dice che è un numero, e la macchina, eseguendola, si ferma con un errore. Il
contratto di @racket[/] è @racket['(-> (Num Num) Num)], e zero è un numero. Vorremmo un
contratto più stretto: il secondo argomento è un numero @emph{maggiore di zero}. Ma «maggiore
di zero» non è una specie di cosa, come lo è «numero». È un fatto che riguarda un valore
preciso, e i nostri tipi dei valori non sanno parlare.

Per arrivarci facciamo un giro largo, che comincia da un'osservazione in apparenza estranea.

@section{Tipi di cui non si sa niente}

Il controllore confronta i tipi con @racket[equal?], e non gli importa che siano fra quelli
che conosce. Diamogliene di inventati.

@esempio[(judge '(claim same (-> (A) A)))
         (judge '(define same (lambda (x) x)))
         (judge '(claim use (-> ((-> (A) B) A) B)))
         (judge '(define use (lambda (f x) (f x))))
         (judge '(claim chain (-> ((-> (A) B) (-> (B) C) A) C)))
         (judge '(define chain (lambda (f g x) (g (f x)))))]

Tre contratti mantenuti senza sapere che cosa siano @racket[A], @racket[B] e @racket[C]. Ora
uno che sembra altrettanto innocente.

@esempio[(judge '(claim magic (-> (A) B)))
         (eval:error (judge '(define magic (lambda (x) x))))]

Non è un caso sfortunato. Si provi quanto si vuole: avendo in mano soltanto una cosa di tipo
@racket[A], non c'è modo di fabbricarne una di tipo @racket[B].

Si rileggano adesso le frecce come «se… allora», e le lettere come affermazioni qualunque.

@itemlist[
  @item{@racket[same]: se A, allora A.}
  @item{@racket[use]: se da A segue B, e vale A, allora vale B.}
  @item{@racket[chain]: se da A segue B, e da B segue C, allora da A segue C.}
  @item{@racket[magic]: se A, allora B. Qualunque cosa segue da qualunque altra.}]

Le prime tre sono leggi della logica, vecchie di più di duemila anni. La quarta è falsa. E il
controllore ha accettato le tre vere e rifiutato la falsa, senza che nessuno gli abbia
insegnato la logica.

Non è una coincidenza, e ha il nome di chi la notò, Haskell Curry negli anni Trenta e William
Howard nel 1969. Un tipo si può leggere come una @emph{proposizione}. Un programma di quel
tipo è una sua @emph{dimostrazione}. La freccia è l'implicazione, e si capisce perché: una
procedura da @racket[A] a @racket[B] è un modo di trasformare qualunque prova di @racket[A] in
una prova di @racket[B]. Una proposizione falsa è un tipo di cui nessuno riesce a scrivere un
valore.

Al capitolo scorso si è detto che un giudizio si dimostra. Ora si vede fin dove arriva la
cosa: il giudizio «@italic{e} ha tipo @italic{T}» dice anche «@italic{e} è una dimostrazione
di @italic{T}», e il controllore di tipi è un controllore di dimostrazioni.

@section{Ciò che vorremmo scrivere}

Le implicazioni fra lettere sono esercizi di logica. Una proposizione utile parla di qualcosa:
«due più due fa quattro», «questo numero è maggiore di zero». Scriviamo la prima come un tipo.

@racketblock['(Equal (+ 2 2) 4)]

Dentro il tipo ci sono due espressioni del nostro linguaggio. È questo il passo nuovo: un tipo
che contiene un pezzo di programma. E che cos'è una dimostrazione di una proposizione così? La
più semplice che si possa immaginare: si calcolano le due parti, e si guarda se è uscito lo
stesso valore. La chiamiamo @racket[refl], da riflessività: ogni cosa è uguale a sé stessa.

Con questo, il contratto della divisione sicura si può scrivere. Prende un dividendo, un
divisore, e una prova che il divisore è maggiore di zero:

@racketblock['(-> (Num (n : Num) (Equal (< 0 n) #t)) Num)]

Il tipo del terzo parametro nomina il valore del secondo. Per poterlo fare, la freccia ha
dovuto imparare una cosa: a dare un nome a un parametro, @racket[(n : Num)], in modo che ciò
che viene dopo possa parlarne. Un tipo che dipende da un valore si dice @emph{dipendente}, e
sono i tipi di questo genere a fare di un controllore qualcosa di più di un lettore di
etichette.

@section{Due rami nuovi}

Servono pochi attrezzi. Uno distingue un parametro con il nome da uno senza. Uno sostituisce,
dentro un tipo, un nome con un'espressione. È la sostituzione del primo capitolo, tornata
dopo tanto tempo, e fatta su un tipo invece che su un corpo.

@esempio[(define (named? param)
           (and (pair? param) (pair? (cdr param)) (eq? (cadr param) ':)))
         (define (param-type param)
           (if (named? param) (caddr param) param))
         (define (subst type name expr)
           (cond [(eq? type name) expr]
                 [(pair? type)
                  (cons (subst (car type) name expr)
                        (subst (cdr type) name expr))]
                 [else type]))
         (define (name-it type param expr)
           (if (named? param)
               (subst type (car param) expr)
               type))]

@racket[check-all], che controlla gli argomenti di una combinazione, ora fa una cosa in più.
Controllato un argomento, se il suo parametro aveva un nome lo sostituisce con l'argomento
stesso in tutto ciò che segue: nei tipi dei parametri successivi, e nel risultato.

@esempio[(define (check-all exprs params result ctx)
           (cond [(and (null? exprs) (null? params)) result]
                 [(or (null? exprs) (null? params))
                  (error "il numero degli argomenti non torna")]
                 [else
                  (check (car exprs) (param-type (car params)) ctx)
                  (check-all (cdr exprs)
                             (name-it (cdr params) (car params) (car exprs))
                             (name-it result (car params) (car exprs))
                             ctx)]))]

Davanti a @racket[(safe-div 10 2 refl)], arrivato al terzo argomento, il tipo che
@racket[check-all] gli chiede non è più @racket[(Equal (< 0 n) #t)]. È
@racket[(Equal (< 0 2) #t)].

In @racket[check] i rami nuovi sono due. Il primo è @racket[refl], che calcola. Il secondo è
la @racket[lambda], che ora mette i parametri nel contesto uno alla volta, e dà a ciascun nome
della freccia il nome che gli ha dato chi ha scritto la @racket[lambda].

@esempio[(define (check-lambda names params result body ctx)
           (cond [(and (null? names) (null? params))
                  (check body result ctx)]
                 [(or (null? names) (null? params))
                  (error "il numero dei parametri non torna")]
                 [else
                  (check-lambda (cdr names)
                                (name-it (cdr params) (car params) (car names))
                                (name-it result (car params) (car names))
                                body
                                (extend-env (list (car names))
                                            (list (param-type (car params)))
                                            ctx))]))
         (define (check expr type ctx)
           (cond [(eq? expr 'refl)
                  (if (and (tagged? type 'Equal)
                           (equal? (m-eval (cadr type) the-env)
                                   (m-eval (caddr type) the-env)))
                      type
                      (error "refl non dimostra" type))]
                 [(tagged? expr 'lambda)
                  (if (tagged? type '->)
                      (check-lambda (cadr expr)
                                    (arrow-parameters type)
                                    (arrow-result type)
                                    (caddr expr)
                                    ctx)
                      (error "questa lambda non ha il tipo" type))
                  type]
                 [(tagged? expr 'if)
                  (check (cadr expr) 'Bool ctx)
                  (check (caddr expr) type ctx)
                  (check (cadddr expr) type ctx)]
                 [(equal? (type-of expr ctx) type) type]
                 [else
                  (error "atteso e trovato" type (type-of expr ctx) expr)]))]

Si guardi il ramo di @racket[refl], perché lì è successo qualcosa. Dentro il controllore c'è
una chiamata a @racket[m-eval]. Per tutto il capitolo scorso le due macchine erano rimaste
separate, una che giudica e una che calcola. Ora chi giudica, per decidere, calcola.

@racket[type-of] non si tocca. E poiché da qui in poi i tipi contano davvero, mettiamo
@racket[judge] davanti alla macchina, come si era detto: una forma si esegue soltanto dopo che
è stata accettata.

@esempio[(define-variable! 'refl 'refl the-env)
         (define (run form)
           (cond [(tagged? form 'claim) (judge form)]
                 [else (judge form)
                       (m-eval form the-env)]))]

@section{Calcolare per dimostrare}

@esempio[(run '(claim four (Equal (+ 2 2) 4)))
         (run '(define four refl))
         (run '(claim five (Equal (+ 2 2) 5)))
         (eval:error (run '(define five refl)))]

La prima definizione è accettata: @racket[four] è il nome di una dimostrazione, come
@racket[factorial] è il nome di una procedura. La seconda è rifiutata, e non c'è altro modo di
scriverla, perché la proposizione è falsa.

Le espressioni dentro @racket[Equal] sono programmi qualunque. Il fattoriale del capitolo 10 è
ancora lì, nell'ambiente della macchina.

@esempio[(run '(claim fact-5 (Equal (factorial 5) 120)))
         (run '(define fact-5 refl))]

Al capitolo scorso, per giudicare @racket[(factorial 20)], il controllore non aveva calcolato
niente: gli bastava la freccia. Qui ha eseguito il fattoriale, cinque chiamate, durante il
controllo. È ciò che in altri linguaggi si chiama un test, con una differenza di sostanza: non
è un secondo programma da ricordarsi di lanciare. È una definizione fra le altre, e se smette
di essere vera il programma non passa.

Bottega ha @racket[refl], e ha una parola che si usa più spesso, @racket[auto]: «la
dimostrazione trovala tu, calcolando». Quando bottega rifiuta un programma dicendo che una
proposizione non si riduce a vero, sta facendo quello che ha fatto qui sopra con
@racket[five].

@section{La prova viaggia con il valore}

Ora la divisione.

@esempio[(run '(claim safe-div
                 (-> (Num (n : Num) (Equal (< 0 n) #t)) Num)))
         (run '(define safe-div
                 (lambda (a n ok) (/ a n))))
         (run '(safe-div 10 2 refl))
         (eval:error (run '(safe-div 10 0 refl)))]

Dividere per zero non è più un errore che capita mentre il programma gira: è un programma che
non si riesce a scrivere. Per chiamare @racket[safe-div] serve una prova di
@racket[(Equal (< 0 0) #t)], e non ce ne sono.

Si guardi anche il corpo di @racket[safe-div]: del terzo argomento non fa niente. La prova non
serve a calcolare. Serve a ottenere il permesso di chiamare, e una volta passato il controllo
ha finito il suo lavoro.

Fin qui il divisore era scritto nel testo. Che cosa succede quando è un parametro?

@esempio[(run '(claim share (-> (Num) Num)))
         (eval:error (run '(define share
                             (lambda (people)
                               (safe-div 100 people refl)))))]

@racket[refl] ha provato a calcolare @racket[(< 0 people)], e @racket[people] non ha un
valore: è un parametro, e ne avrà uno diverso a ogni chiamata. Il messaggio è quello di
@racket[lookup], ed è giusto così. Dentro @racket[share] nessuno sa se @racket[people] è
maggiore di zero, quindi nessuno lo può dimostrare.

Chi lo sa è chi chiama. Allora @racket[share] fa quello che fa @racket[safe-div]: chiede la
prova, e la passa avanti.

@esempio[(run '(claim share
                 (-> ((people : Num) (Equal (< 0 people) #t)) Num)))
         (run '(define share
                 (lambda (people ok)
                   (safe-div 100 people ok))))
         (run '(share 4 refl))
         (eval:error (run '(share 0 refl)))]

Dentro @racket[share] non c'è più @racket[refl], e niente viene calcolato: @racket[ok] ha
tipo @racket[(Equal (< 0 people) #t)] perché lo dice il contesto, ed è esattamente il tipo che
@racket[safe-div] chiede dopo che al posto di @racket[n] è stato messo @racket[people]. La
prova è passata di mano chiusa, come il sacchetto.

È così che un obbligo risale un programma. Ogni procedura che non sa dimostrare una cosa la
chiede a chi la chiama, finché si arriva a qualcuno che ha in mano un valore vero, e lì si
calcola una volta. Se la prova non c'è, il programma è rifiutato prima di partire, per quanto
lontano dalla divisione sia il punto in cui lo zero è stato scritto.

@section{Dove il calcolo non arriva}

@racket[refl] dimostra ciò che si può calcolare, e si può calcolare soltanto ciò che non ha
incognite. Ma le proposizioni che interessano di più hanno la forma «per ogni @italic{n}».
Per esempio: sommare zero a un numero lo lascia com'è.

@esempio[(run '(claim plus-zero
                 (-> ((n : Num)) (Equal (+ n 0) n))))
         (eval:error (run '(define plus-zero
                             (lambda (n) refl))))]

Il tipo si scrive, ed è giusto: una procedura che, dato un numero qualunque, restituisce la
prova per quel numero. Una proposizione universale è una freccia con il nome. Ma la
dimostrazione non può essere @racket[refl], perché @racket[n] non ha un valore.

Le strade sono due, e i linguaggi fatti per questo le percorrono tutte e due. La prima è
insegnare al controllore a calcolare anche con le incognite, fin dove si può. La seconda è
vecchia quanto l'aritmetica: dimostrare la cosa per zero, e mostrare come dalla prova per
@italic{k} si ottiene quella per @italic{k} + 1. Detto nella nostra lingua: una procedura
ricorsiva su @italic{n}, che per zero restituisce una prova e per gli altri chiama sé stessa
sul precedente. L'induzione è la ricorsione, guardata dal lato dei tipi.

Questa è la stessa proposizione, dimostrata in bottega:

@racketblock[(claim +-zero (Π ((n Nat)) (≡ (+ n 0) n)))
             (define (+-zero n)
               (match n
                 (zero     refl)
                 ((add1 k) (cong add1 (+-zero k)))))]

Non la costruiamo, ma ormai si legge. @racket[Π] è la nostra freccia con il nome, @racket[≡] è
@racket[Equal], @racket[Nat] sono i numeri naturali. Un naturale è zero oppure il successore
di un altro, e @racket[match] distingue i due casi. Per zero basta calcolare. Per
@racket[(add1 k)] si chiama @racket[+-zero] su @racket[k], che è più piccolo, e
@racket[cong] dice che due cose uguali restano uguali se a tutte e due si applica
@racket[add1]. Costruirla per intero chiede un libro, e c'è: @italic{The Little Typer}.

@subsection{Una dimostrazione di troppo}

Prima di chiudere, un esperimento. Nel capitolo scorso c'era una procedura che non finiva mai,
e il controllore la accettava. Rifacciamola con il tipo che prima era impossibile.

@esempio[(judge '(claim anything (-> (A) B)))
         (judge '(define anything
                   (lambda (x) (anything x))))]

Accettata. Avevamo detto che «se A, allora B» è falsa e che nessuno può scriverne un valore.
Eccone uno. E si può fare di peggio.

@esempio[(judge '(claim lie (-> (Num) (Equal 1 2))))
         (judge '(define lie
                   (lambda (n) (lie n))))
         (judge '(lie 0))]

Per il controllore @racket[(lie 0)] è una dimostrazione che uno è uguale a due. Non la
eseguiamo: non finirebbe. Ma il controllore non esegue le chiamate, legge la freccia, e la
freccia promette.

Al capitolo scorso una procedura che non finisce era un difetto sopportabile: il tipo diceva
«se arriva a un valore». Ora che i tipi sono proposizioni, quel «se» è una crepa in tutto
l'edificio. Una dimostrazione che non finisce dimostra qualunque cosa. Chi vuole una logica di
cui fidarsi deve togliere dal linguaggio la possibilità di scriverla, ed è il prossimo
capitolo.

@section[#:tag "proposizioni-controluce"]{In controluce: chi giudica, calcola}

Al capitolo 11 si era diviso il tempo in un prima e un dopo: prima si guarda il programma,
dopo lo si esegue. Il capitolo scorso ha messo nel prima un giudice. Questo ha fatto una cosa
che allora sarebbe parsa una confusione: ha messo il valutatore dentro il giudice.

@itemlist[
  @item{@racket[run] chiama @racket[judge], e poi @racket[m-eval]: non si esegue ciò che non è
        stato accettato.}
  @item{@racket[check], davanti a @racket[refl], chiama @racket[m-eval]: per accettare,
        qualche volta bisogna eseguire.}]

Il prima contiene un po' di dopo. Non tutto: soltanto le espressioni che stanno nei tipi, e
soltanto quando non hanno incognite. Ma basta a cambiare la natura del controllo. Con i tipi
del capitolo scorso il giudice finiva sempre, perché scendeva nel testo e basta. Questo
giudice non finisce più sempre: gli si dia da dimostrare @racket[(Equal (forever 1) 1)], e
resterà a calcolare per l'eternità.

Sono due ragioni per la stessa rinuncia. Una dimostrazione che non finisce dimostra il falso;
e un giudice che calcola programmi che non finiscono non finisce nemmeno lui.

@section{Altrove}

@bold{Valori nei tipi, ma pochi.} Quasi tutti i linguaggi tengono i valori fuori dai tipi, e
fanno qualche eccezione per le costanti. In Go e in Rust la lunghezza di un vettore fa parte
del suo tipo, purché sia scritta nel testo. In TypeScript una costante può essere un tipo:

@verbatim{
type Port = 8080 | 8081;
}

In nessuno dei tre un tipo può nominare un parametro, come il nostro @racket[(n : Num)].

@bold{Controllare mentre gira.} Dove i tipi non arrivano, si scrive il controllo nel corpo:

@verbatim{
def safe_div(a, n):
    assert n > 0
    return a / n
}

Funziona, con due differenze. Il controllo si ripete a ogni chiamata, e fallisce mentre il
programma gira, lontano dal punto in cui lo zero è nato. Con la prova nel tipo, il controllo
lo fa una volta chi conosce il valore, prima che parta qualcosa.

@bold{I linguaggi fatti per dimostrare.} Agda, Idris, Lean e Rocq, che fino a poco fa si
chiamava Coq, sono costruiti su questa idea. Ci si scrivono programmi con le loro
dimostrazioni: CompCert è un compilatore C di cui è dimostrato, in Rocq, che il codice
prodotto fa ciò che dice il sorgente. E ci si scrive matematica: il teorema dei quattro colori
è stato verificato così nel 2005, e intorno a Lean c'è una biblioteca di matematica
formalizzata a cui lavorano centinaia di persone.

@bold{Pie} è il linguaggio di @italic{The Little Typer}: piccolo, fatto per imparare, scritto
in Racket. Bottega ne ha preso la forma, @racket[claim] e @racket[define], e ci ha messo
sopra un mestiere: le proposizioni che vi si dimostrano parlano di ciò che un programma farà
al mondo.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si legga come proposizione il tipo @racket['(-> ((-> (A B) C) A B) C)], e se ne scriva
        la dimostrazione. Poi si faccia lo stesso con @racket['(-> (A B) A)].}

  @item{Al capitolo 4 una coppia teneva insieme due cose. Se @racket['(Pair A B)] è il tipo di
        una coppia, quale proposizione è? Che cosa dimostrano, lette così, @racket[car] e
        @racket[cdr]?}

  @item{@racket[judge] accetta @racket[(claim odd (Equal (+ 1 "due") 3))] senza battere
        ciglio: le espressioni dentro un tipo nessuno le giudica. Si faccia in modo che una
        dichiarazione sia rifiutata se le due parti di un @racket[Equal] non hanno un tipo, o
        non hanno lo stesso.}

  @item{Dopo @racket[(run '(claim five (Equal (+ 2 2) 5)))] la definizione è stata rifiutata,
        ma il nome @racket[five] è rimasto nel contesto con il suo tipo. Si scriva una forma
        che @racket[judge] accetta e che usa @racket[five] come prova di una cosa falsa. Poi
        si ripari @racket[judge]: un nome dichiarato non si può usare finché non è definito.}

  @item{Si scriva @racket[safe-ref], che prende un numero @racket[n], un indice @racket[i] e
        una prova che @racket[i] è minore di @racket[n]. Poi una procedura che la chiama
        passando avanti la prova ricevuta.}

  @item{@racket[check] confronta due tipi con @racket[equal?], cioè come testi. Si trovino due
        tipi che dicono la stessa cosa e che @racket[equal?] trova diversi. Che cosa dovrebbe
        fare il controllore prima di confrontarli? E quando non può farlo?}

  @item{@racket[subst] sostituisce un nome dovunque lo trovi. Si costruisca un tipo in cui
        questo è sbagliato, perché lo stesso nome viene dato a due parametri. È lo stesso
        inciampo delle macro del capitolo 12.}

  @item{Più difficile. In @racket[(if (< 0 people) (safe-div 100 people …) 0)] chi legge sa
        che nel primo ramo il divisore è maggiore di zero, ma non ha una prova da mettere al
        posto dei puntini. Si cambi la regola di @racket[if] in modo che ogni ramo riceva nel
        contesto una prova di ciò che la domanda ha stabilito, sotto un nome fissato.}]

La lettura dei tipi come proposizioni è nota come corrispondenza di Curry e Howard. I tipi
dipendenti, nella forma usata qui e in bottega, vengono dalla teoria dei tipi di Per
Martin-Löf.
