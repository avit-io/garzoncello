#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "giudizi"]{I tipi come giudizi}

Nel 1485 il priore dello Spedale degli Innocenti, a Firenze, commissionò a Domenico
Ghirlandaio una tavola con l'Adorazione dei Magi. Il contratto esiste ancora. Dice che cosa
sarà dipinto, entro quando, per quanti fiorini. E dice che l'azzurro dovrà essere oltremare,
del valore di circa quattro fiorini l'oncia.

Quella clausola non è pedanteria. L'oltremare si faceva con il lapislazzuli e costava più
dell'oro; l'azzurro della Magna gli somigliava, costava una frazione, e con gli anni diventava
verde. A tavola finita nessuno avrebbe più potuto distinguerli. Così la cosa si decideva prima,
sulla carta, quando rimediare non costava niente.

Al capitolo 7 abbiamo imparato a leggere il cartiglio sul barattolo nel momento in cui lo si
apre. In questo capitolo impariamo a scrivere il contratto: a dire di un programma, prima che
parta, che cosa consegnerà.

@section{L'errore che aspetta}

Racket legge le etichette mentre gira, e soltanto dove passa.

@esempio[(define (risky x)
           (if (> x 0)
               x
               (+ x "uno")))
         (risky 5)
         (risky 12)]

In questa procedura c'è un errore, e si vede a occhio: un numero sommato a un testo. Racket
l'ha accettata, e la esegue senza un lamento finché le si danno numeri positivi. L'errore
aspetta nel ramo che nessuno ha ancora preso.

@esempio[(eval:error (risky -1))]

I predicati del capitolo 7, @racket[number?], @racket[string?], rispondono sì o no a proposito
di un @emph{valore}, e un valore c'è soltanto dopo che qualcosa è stato eseguito. Per sapere
prima, serve una domanda di un altro genere: una che si fa a un'@emph{espressione}.

@section{Un'affermazione su un testo}

Di @racket[(+ 1 2)] si può dire «vale 3», e per dirlo bisogna calcolare. Ma si può dire anche
una cosa più debole: «quando avrà un valore, sarà un numero». Per questa non serve calcolare:
basta sapere che @racket[+] prende due numeri e ne dà uno, e che 1 e 2 sono numeri.

Un'affermazione così ha tre parti, e chi studia i linguaggi la scrive in una riga:

@verbatim{
  Γ ⊢ e : T
}

Si legge: «nel contesto Γ, l'espressione @italic{e} ha tipo @italic{T}». Si chiama
@emph{giudizio}. L'espressione è un pezzo di testo. Il tipo è ciò che se ne afferma. Il
contesto, la gamma maiuscola, dice che cosa si sa dei nomi che l'espressione usa: senza sapere
che cos'è @racket[x], di @racket[(+ x 1)] non si può dire niente.

Il contesto lo conosciamo già. È l'ambiente del capitolo 8, con una sola differenza: accanto a
ogni nome non c'è il suo valore, c'è il suo tipo. E allora viene un sospetto. Se un giudizio è
fatto di un'espressione e di qualcosa che somiglia a un ambiente, forse chi lo stabilisce
somiglia a @racket[m-eval].

@section{Un valutatore che non calcola}

I tipi saranno dati, come tutto: tre simboli, @racket['Num], @racket['Str] e @racket['Bool],
e per le procedure una lista con il cartiglio, @racket['(-> (Num Num) Bool)]: «prende due
numeri, dà un sì o un no».

@esempio[(define (arrow-parameters type) (cadr type))
         (define (arrow-result type) (caddr type))]

Scriviamo due procedure, perché di giudizi ne servono due. @racket[type-of] riceve
un'espressione e @emph{trova} il suo tipo. @racket[check] riceve un'espressione e un tipo, e
@emph{controlla} che l'espressione lo abbia. Si chiamano a vicenda, come eval e apply.

@esempio[(define (type-of expr ctx)
           (cond [(number? expr) 'Num]
                 [(string? expr) 'Str]
                 [(boolean? expr) 'Bool]
                 [(symbol? expr) (lookup expr ctx)]
                 [(tagged? expr 'if)
                  (check (cadr expr) 'Bool ctx)
                  (check (cadddr expr)
                         (type-of (caddr expr) ctx)
                         ctx)]
                 [(tagged? expr 'lambda)
                  (error "una lambda di cui nessuno ha detto il tipo" expr)]
                 [(pair? expr)
                  (let ([type (type-of (car expr) ctx)])
                    (if (tagged? type '->)
                        (check-all (cdr expr)
                                   (arrow-parameters type)
                                   (arrow-result type)
                                   ctx)
                        (error "non è una procedura" (car expr) type)))]
                 [else (error "non so giudicare" expr)]))
         (define (check-all exprs types result ctx)
           (cond [(and (null? exprs) (null? types)) result]
                 [(or (null? exprs) (null? types))
                  (error "il numero degli argomenti non torna")]
                 [else
                  (check (car exprs) (car types) ctx)
                  (check-all (cdr exprs) (cdr types) result ctx)]))]

Si legga accanto alla pagina del capitolo 10. I primi rami sono gli stessi: una costante ha il
suo tipo scritto in faccia, e un nome ha il tipo che dice il contesto. @racket[lookup] è
proprio quella di allora, non una copia.

Poi le differenze, che sono il capitolo.

@bold{@racket[if].} @racket[m-eval] valutava la domanda e poi @emph{uno} dei due rami. Qui la
domanda deve avere tipo @racket['Bool], e poi si guardano @emph{tutti e due} i rami: si trova
il tipo del primo, e si controlla che il secondo abbia lo stesso. Non sapendo quale ramo verrà
preso, il solo modo di dire qualcosa dell'intero @racket[if] è che i due siano d'accordo.

@bold{Le combinazioni.} @racket[m-eval] valutava l'operatore e gli argomenti e passava tutto
ad apply, che apriva un registro ed entrava nel corpo della procedura. Qui si trova il tipo
dell'operatore, che deve essere una freccia; si controlla ogni argomento contro il parametro
che gli spetta; e il tipo dell'intera combinazione è il risultato della freccia. Nel corpo
della procedura @emph{non si entra}. Della procedura basta il contratto.

@bold{@racket[lambda].} @racket[type-of] davanti a una @racket[lambda] si rifiuta. Per dire
che tipo ha @racket[(lambda (x) x)] bisognerebbe sapere che cos'è @racket[x], e nel testo non
c'è scritto. Ma se qualcuno il tipo lo ha già detto, controllare è facile. È il mestiere
dell'altra procedura.

@esempio[(define (check expr type ctx)
           (cond [(tagged? expr 'lambda)
                  (if (and (tagged? type '->)
                           (= (length (cadr expr))
                              (length (arrow-parameters type))))
                      (check (caddr expr)
                             (arrow-result type)
                             (extend-env (cadr expr)
                                         (arrow-parameters type)
                                         ctx))
                      (error "questa lambda non ha il tipo" type))
                  type]
                 [(tagged? expr 'if)
                  (check (cadr expr) 'Bool ctx)
                  (check (caddr expr) type ctx)
                  (check (cadddr expr) type ctx)]
                 [(equal? (type-of expr ctx) type) type]
                 [else
                  (error "atteso e trovato" type (type-of expr ctx) expr)]))]

Una @racket[lambda] ha un tipo a freccia se, messi nel contesto i parametri con i tipi che la
freccia dichiara, il corpo ha il tipo del risultato. È la regola di apply del capitolo 8,
aprire un registro e valutare lì il corpo, con i tipi al posto dei valori; e
@racket[extend-env] è ancora quella. Un @racket[if] ha un tipo se lo hanno tutti e due i rami:
sapendo che cosa ci si aspetta, lo si chiede a ciascuno, e un errore indica il ramo che non lo
mantiene. Per ogni altra espressione controllare vuol dire trovare il tipo e confrontarlo con
quello atteso. I tipi sono liste e simboli: per confrontarli basta
@racket[equal?].

Manca il contesto di partenza, con i contratti delle primitive, e un modo comodo di chiedere.

@esempio[(define t-ctx
           (extend-env '(+ - * / = < >)
                       (list '(-> (Num Num) Num) '(-> (Num Num) Num)
                             '(-> (Num Num) Num) '(-> (Num Num) Num)
                             '(-> (Num Num) Bool) '(-> (Num Num) Bool)
                             '(-> (Num Num) Bool))
                       '()))
         (type-of '(+ 1 2) t-ctx)
         (type-of '(< (* 2 3) (+ 1 2)) t-ctx)
         (eval:error (type-of '(+ 1 "due") t-ctx))]

Nessuna somma è stata fatta. E ora il corpo di @racket[risky], con un numero al posto di
@racket[x]: per la macchina del capitolo 10 è un programma che va benissimo.

@esempio[(m-eval '(if (> 5 0) 5 (+ 5 "uno")) the-env)
         (eval:error (type-of '(if (> 5 0) 5 (+ 5 "uno")) t-ctx))]

Il controllore ha trovato l'errore nel ramo che la macchina non ha preso, perché lui i rami li
guarda tutti. È il «prima» del capitolo 11: come @racket[analyze], visita l'intero testo una
volta, e non esegue niente.

@section{Dichiarare, e poi definire}

Per dare un nome a una procedura bisogna dirne il tipo. E c'è una ragione in più per dirlo
@emph{prima} di definirla: il corpo del fattoriale nomina il fattoriale. Per controllarlo
bisogna già sapere che tipo ha.

Aggiungiamo al linguaggio una forma, @racket[claim], che dichiara il tipo di un nome. Poi
@racket[define] controlla che l'espressione mantenga la dichiarazione.

@esempio[(define (judge form)
           (cond [(tagged? form 'claim)
                  (define-variable! (cadr form) (caddr form) t-ctx)]
                 [(tagged? form 'define)
                  (check (caddr form)
                         (lookup (cadr form) t-ctx)
                         t-ctx)]
                 [else (type-of form t-ctx)]))]

@esempio[(judge '(claim factorial (-> (Num) Num)))
         (judge '(define factorial
                   (lambda (n)
                     (if (= n 1)
                         1
                         (* n (factorial (- n 1)))))))
         (judge '(factorial 20))
         (eval:error (judge '(factorial "venti")))
         (eval:error (judge '(+ 1 (factorial 5 6))))]

Si guardi la @racket[lambda]: è scritta come al capitolo 10, senza un tipo accanto al
parametro. Non serve, perché arriva dalla dichiarazione. @racket[check] ha ricevuto
@racket['(-> (Num) Num)], ha messo @racket[n] nel contesto come numero, e ha controllato il
corpo. E per giudicare @racket[(factorial 20)] non ha calcolato nessun fattoriale: ha letto la
freccia.

Una definizione che non mantiene la dichiarazione è rifiutata, e nel contesto non entra niente
di sbagliato.

@esempio[(judge '(claim broken (-> (Num) Num)))
         (eval:error (judge '(define broken
                               (lambda (n)
                                 (if (= n 1) "uno" n)))))]

Le procedure che ricevono procedure non chiedono niente di nuovo. Un parametro può avere un
tipo a freccia, e una @racket[lambda] passata come argomento viene controllata contro quel
parametro: è @racket[check-all] che chiama @racket[check].

@esempio[(judge '(claim twice (-> ((-> (Num) Num) Num) Num)))
         (judge '(define twice
                   (lambda (f x) (f (f x)))))
         (judge '(twice (lambda (x) (* x x)) 3))
         (eval:error (judge '(twice (lambda (x) (< x 3)) 3)))]

I due giudizi si dividono il lavoro così. Dove il tipo sta scritto, in un nome, in una
costante, nel risultato di una freccia, lo si @emph{trova}. Dove non sta scritto ma qualcuno
lo aspetta, lo si @emph{controlla}. Le dichiarazioni servono solo sui nomi, dove chi legge le
vorrebbe comunque. Bottega funziona in questo modo, e la coppia @racket[claim] e
@racket[define] è la sua.

@section{Le regole, come si scrivono}

Ogni ramo di @racket[type-of] è una regola, e chi studia i linguaggi le scrive una sotto
l'altra con una riga in mezzo. Sopra la riga sta ciò che bisogna avere già stabilito; sotto,
ciò che se ne conclude.

@verbatim{
  Γ ⊢ f : A → B      Γ ⊢ a : A
  ─────────────────────────────
         Γ ⊢ (f a) : B
}

«Se @italic{f} ha tipo da @italic{A} a @italic{B}, e @italic{a} ha tipo @italic{A}, allora
@italic{(f a)} ha tipo @italic{B}.» È il ramo delle combinazioni. E questa è la
@racket[lambda]:

@verbatim{
     Γ, x : A ⊢ body : B
  ──────────────────────────
  Γ ⊢ (lambda (x) body) : A → B
}

«Se, aggiunto al contesto che @italic{x} ha tipo @italic{A}, il corpo ha tipo @italic{B}…»
La virgola è @racket[extend-env].

Scritte così, le regole somigliano a quelle di una logica, con premesse e conclusione. Non è
una somiglianza di facciata. Stabilire un giudizio vuol dire costruire un albero di regole che
finisce nelle costanti e nei nomi, e quell'albero è una @emph{dimostrazione} del giudizio. Il
nostro controllore la percorre senza conservarla: ogni chiamata ricorsiva è un ramo. Per questo
il capitolo parla di giudizi e non di etichette. Un'etichetta si legge. Un giudizio si
dimostra, e dopo vale per ogni esecuzione che verrà.

@section{Che cosa promette, e che cosa rifiuta}

Un sistema di tipi vale per ciò che promette. Il nostro promette questo: un programma che
passa il controllo, eseguito, non arriverà mai a sommare un numero con un testo, né ad
applicare qualcosa che non è una procedura, né a darle il numero sbagliato di argomenti. Robin
Milner lo disse nel 1978 in una frase rimasta: i programmi ben tipati non possono andare
storti. Per una macchina vera è un teorema, e si dimostra sulle regole, una alla volta.

La promessa ha un prezzo, e conviene vederlo subito.

@esempio[(m-eval '(if (< 1 2) 1 "uno") the-env)
         (eval:error (judge '(if (< 1 2) 1 "uno")))]

Questo programma non va storto: risponde 1, sempre. Il controllore lo rifiuta lo stesso,
perché non calcola la domanda e quindi non sa che il secondo ramo è morto. Per non accettare
mai un programma sbagliato ne rifiuta alcuni giusti. Ogni sistema di tipi fa questo scambio, e
buona parte della ricerca sui tipi serve a rifiutarne di meno.

E poi c'è ciò che la promessa non copre.

@esempio[(judge '(/ 1 0))
         (judge '(claim forever (-> (Num) Num)))
         (judge '(define forever
                   (lambda (n) (forever n))))
         (judge '(forever 1))]

Una divisione per zero ha tipo @racket['Num]. E così @racket[(forever 1)], che non restituirà
mai niente. Il controllore non si è sbagliato: bisogna leggere bene che cosa afferma.
«@italic{e} ha tipo @racket['Num]» vuol dire «@emph{se} @italic{e} arriva a un valore, quel
valore è un numero». Che ci arrivi, non lo dice.

Sono due buchi diversi, e ciascuno ha il suo capitolo. Il primo si chiude con tipi che dicono
di più: non «un numero», ma «un numero diverso da zero». Per farlo un tipo deve poter parlare
di un valore, ed è il capitolo 15. Il secondo si chiude togliendo al linguaggio la possibilità
di scrivere @racket[forever], ed è il 16.

@section[#:tag "giudizi-controluce"]{In controluce: la stessa pagina, con altri valori}

@racket[type-of] è @racket[m-eval] con i tipi al posto dei valori. Messe accanto:

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{}                  @bold{m-eval}                              @bold{type-of e check})
        (list "restituisce"            "un valore"                                "un tipo")
        (list "dei nomi sa"            "il valore, dall'ambiente"                 "il tipo, dal contesto")
        (list "di un if guarda"        "la domanda, poi un ramo"                  "la domanda, e tutti e due i rami")
        (list "di una procedura usa"   "il corpo, a ogni chiamata"                "il contratto; il corpo una volta sola")
        (list "può non finire"         "sì"                                       "no")
        (list "quando lavora"          "mentre il programma gira"                 "prima"))]

L'ultima colonna ha una riga che merita una sosta. Il controllore finisce sempre, anche su
@racket[forever], perché non segue le chiamate: scende nel testo, e il testo è finito. È una
ricorsione sulla @emph{struttura} dell'espressione, in cui ogni chiamata riceve un pezzo più
piccolo di quello di prima. Al capitolo 2 si era detto che una definizione ricorsiva non è un
circolo vizioso se ogni volta chiede qualcosa di più piccolo. Qui «più piccolo» si vede a
occhio, senza conoscere i numeri in gioco. Ce ne ricorderemo.

E c'è un debito del capitolo 11 che si salda. Là @racket[analyze] separava il capire dal
calcolare, e si era detto che il «prima» è il momento in cui un programma si può rifiutare.
Un linguaggio tipato è questo: una macchina che davanti a eval ha messo @racket[judge], e non
esegue ciò che @racket[judge] non ha accettato.

@section{Altrove}

@bold{Dichiarare tutto, o niente.} @bold{Go} chiede il tipo di ogni parametro e di ogni
risultato, scritto accanto. @bold{Haskell} non chiede niente: ricava i tipi dall'uso, con il
procedimento di Milner di cui si è detto al capitolo 12, e una @racket[lambda] senza
dichiarazione non lo ferma. Le dichiarazioni si scrivono lo stesso, sopra ogni definizione,
perché servono a chi legge:

@verbatim{
factorial :: Integer -> Integer
factorial n = if n == 1 then 1 else n * factorial (n - 1)
}

È il nostro @racket[claim], con un'altra grafia.

@bold{Tipi aggiunti dopo.} @bold{Python} e @bold{JavaScript} sono nati senza, e i tipi sono
arrivati da fuori: le annotazioni di Python, che un programma a parte controlla e l'interprete
ignora, e TypeScript, che è JavaScript con i tipi e viene tradotto in JavaScript togliendoli.
Tutti e due hanno un tipo che vuol dire «qualunque cosa», per poter tipare un pezzo di
programma alla volta. È comodo, e buca la promessa: dove passa quel tipo, il controllore
tace. I progettisti di TypeScript lo dichiarano: la promessa di Milner non è fra i loro
obiettivi.

@bold{Racket} ha un dialetto tipato, e lo si sceglie con la prima riga del file:

@verbatim{
#lang typed/racket
(: factorial (-> Integer Integer))
(define (factorial n)
  (if (= n 1) 1 (* n (factorial (- n 1)))))
}

@bold{Il tipo che mente.} In Java, e in molti linguaggi venuti dopo, un nome dichiarato come
testo può contenere un testo oppure @tt{null}, cioè niente; e usare quel niente come un testo
ferma il programma mentre gira. Il tipo dice una cosa e ne ammette un'altra. Tony Hoare, che
introdusse il riferimento nullo nel 1965, lo chiamò molti anni dopo il suo errore da un
miliardo di dollari. È un buco dello stesso genere della nostra divisione per zero, e si
chiude allo stesso modo: con un tipo che dica la verità.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si aggiungano al contesto due primitive sui testi, una che ne unisce due e una che ne
        dà la lunghezza, e si giudichi un'espressione che le usa insieme.}

  @item{Si aggiunga @racket[let] a @racket[type-of]. Serve dichiarare il tipo dei nomi che
        introduce? Si confronti con la @racket[let->application] del capitolo 10: giudicare la
        forma tradotta funzionerebbe?}

  @item{I messaggi d'errore di @racket[check] dicono che cosa non torna, ma non dove. Si
        faccia in modo che un errore dentro una definizione dica il nome che si stava
        definendo.}

  @item{Si aggiunga il tipo delle coppie, @racket['(Pair Num Str)], con @racket[cons],
        @racket[car] e @racket[cdr]. Queste tre non possono stare nel contesto con una freccia
        sola: perché? Le si tratti come forme a parte.}

  @item{Con le coppie dell'esercizio precedente, che tipo ha una lista? Si provi con
        @racket['(List Num)], e si dica che tipo deve avere la lista vuota. È il punto in cui
        @racket[check] lavora meglio di @racket[type-of].}

  @item{Si scriva @racket[run], che riceve una lista di forme, le giudica tutte, e soltanto se
        nessuna è rifiutata le esegue con @racket[m-eval]. Che cosa deve fare di una forma
        @racket[claim] quando esegue?}

  @item{Si trovi un programma, diverso da quello del testo, che la macchina esegue senza
        errori e il controllore rifiuta. Poi si provi a immaginare una regola in più che lo
        accetterebbe, e un programma sbagliato che quella regola lascerebbe passare.}

  @item{Più difficile: si faccia in modo che @racket[type-of] accetti una @racket[lambda] di
        un solo parametro quando sta al posto dell'operatore, come in
        @racket[((lambda (x) (* x x)) 3)]. Da dove può venire il tipo di @racket[x]?}

  @item{Si rilegga la regola di @racket[if] pensando a @racket[forever]. Il controllore
        accetta @racket[(if (< 1 2) 1 (forever 1))]. Dovrebbe? Si dica quale delle due
        promesse del capitolo è in gioco.}]

La divisione fra trovare un tipo e controllarlo si chiama, fuori da qui, tipaggio
bidirezionale; la coppia @racket[claim] e @racket[define] viene da @italic{The Little Typer},
di Daniel Friedman e David Christiansen, che è il libro da leggere dopo questo.
