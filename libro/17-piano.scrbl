#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "piano"]{Il piano}

Prima di dipingere una parete il pittore la disegnava tutta, a grandezza vera, su grandi fogli
incollati l'uno all'altro: il cartone. Poi il disegno si riportava sull'intonaco, bucandone i
contorni e battendoci sopra un sacchetto di polvere di carbone. Il cartone era uno strumento,
e a lavoro finito si buttava.

Nel 1501 Leonardo, tornato a Firenze, espose in una stanza della Santissima Annunziata il
cartone di una Sant'Anna. Il dipinto non esisteva. Vasari racconta che per due giorni la gente
andò a vederlo, uomini e donne, giovani e vecchi, come si va alle feste solenni. Qualche anno
dopo lui e Michelangelo prepararono i cartoni di due battaglie per Palazzo Vecchio; nessuna
delle due fu mai dipinta, e per anni i pittori andarono a studiare quei fogli.

Un cartone si può guardare, discutere, correggere, quando sul muro non c'è ancora niente. In
questo capitolo i nostri programmi smettono di dipingere e cominciano a consegnare cartoni.

@section{Fare, e non poter guardare}

Ecco un programma che fa qualcosa. Per non lanciare davvero niente, fingiamo: al posto di
eseguire un comando ne scriviamo il nome, con @racket[displayln], che stampa una riga.

@esempio[(define (release-now)
           (displayln "go test ./...")
           (displayln "kubectl apply -f k8s/"))
         (release-now)]

Si immagini che quelle due righe partano davvero: prima le prove, poi la messa in opera. Di
questo programma vorremmo sapere due cose prima di lanciarlo. Che cosa farà? E le prove
vengono davvero prima?

Non c'è modo di chiederglielo. @racket[release-now] è una procedura, e di una procedura si può
fare una cosa sola: chiamarla. Chiamarla è agire. È la difficoltà del capitolo 8 nella sua
forma più semplice: quando un'azione sta dentro il calcolo, guardare il calcolo vuol dire
compiere l'azione.

E c'è il capitolo scorso. In un linguaggio totale e senza assegnamento @racket[displayln] non
esiste. Un programma calcola un valore, e basta.

@section{Descrivere}

La via d'uscita è nell'ultima frase. Se un programma può soltanto calcolare un valore, che il
valore sia la @emph{descrizione} di ciò che va fatto. Una descrizione è un dato, e i dati li
sappiamo fare dal capitolo 7: liste con il cartiglio.

@esempio[(define (process line) (list 'process line))
         (define (ask request) (list 'ask request))
         (define (then plan next) (list 'then plan next))]

@racket[(process "go test ./...")] descrive un processo da lanciare; non lancia niente. La
chiamiamo una @emph{richiesta}: una cosa che si può chiedere al mondo. @racket[ask] ne fa un
passo: «chiedi questo». @racket[then] mette due passi in fila.

@esempio[(define release
           (then (ask (process "go test ./..."))
                 (ask (process "kubectl apply -f k8s/"))))
         release]

@racket[release] non è una procedura. È un valore, e Racket lo stampa: una lista dentro
un'altra, scritta esattamente come l'abbiamo costruita. Lo chiamiamo un @emph{piano}.

A un piano si possono fare domande con procedure qualunque, perché è una lista. Questa ne
elenca le richieste, nell'ordine.

@esempio[(define (requests plan)
           (cond [(tagged? plan 'ask) (list (cadr plan))]
                 [(tagged? plan 'then)
                  (append (requests (cadr plan))
                          (requests (caddr plan)))]
                 [else '()]))
         (requests release)]

Alla prima domanda, che cosa farà, c'è una risposta, e ottenerla non ha fatto partire niente.
È il capitolo 6 che torna un'altra volta: un programma fermo è un dato, e di un dato si può
chiedere tutto.

@section{Chi esegue}

Un piano da solo non fa niente. Serve qualcuno che lo percorra e, a ogni richiesta, vada a
bussare al mondo.

Il mondo lo rappresentiamo come al capitolo 7: una tabella. Per ogni specie di richiesta, una
procedura che sa soddisfarla, e che chiamiamo @emph{gestore}. La risposta di un gestore dice
sempre com'è andata: @racket[(done value)] se è andata bene, @racket[(failed why)] se no.
Una specie di richiesta che nessuno gestisce è anch'essa un fallimento, non un errore della
macchina.

@esempio[(define (done value) (list 'done value))
         (define (failed why) (list 'failed why))
         (define (answer world request)
           (cond [(null? world)
                  (failed (list 'missing (car request)))]
                 [(eq? (car (car world)) (car request))
                  ((cdr (car world)) request)]
                 [else (answer (cdr world) request)]))]

E questo è chi esegue. Per ora conosce due forme.

@esempio[(define (perform plan world)
           (cond [(tagged? plan 'ask)
                  (answer world (cadr plan))]
                 [(tagged? plan 'then)
                  (let ([outcome (perform (cadr plan) world)])
                    (if (tagged? outcome 'done)
                        (perform (caddr plan) world)
                        outcome))]
                 [else (error "non è un piano" plan)]))]

Una richiesta va al mondo, e la sua risposta è l'esito. Di due passi in fila si esegue il
primo, e il secondo soltanto se il primo è riuscito; altrimenti l'esito del tutto è il
fallimento del primo. Tutto qui.

Ora un mondo. Il nostro finge ancora: il suo gestore dei processi scrive la riga invece di
lanciarla, e risponde che è andata bene.

@esempio[(define terminal
           (list (cons 'process
                       (lambda (request)
                         (displayln (cadr request))
                         (done "")))))
         (perform release terminal)]

E un mondo in cui le prove falliscono.

@esempio[(define bad-day
           (list (cons 'process
                       (lambda (request)
                         (if (equal? (cadr request) "go test ./...")
                             (failed (list 'exited 1 (cadr request)))
                             ((cdr (car terminal)) request))))))
         (perform release bad-day)]

Niente è stato scritto: la messa in opera non è partita. E il fallimento non è un'eccezione
che interrompe tutto e risale chissà dove. È un valore, che dice che cosa è fallito e come, e
chi ha chiamato @racket[perform] lo ha in mano.

Lo stesso piano, due mondi. Si riconoscerà il @racket[serve] del capitolo 13, e non a caso.
Sostituire il mondo finto con uno che lancia davvero i processi vuol dire cambiare un gestore.
Il piano resta la stessa lista.

@section{Quando serve la risposta}

Fin qui nessun passo guardava la risposta del precedente. Spesso serve: leggere un numero di
versione da un file, e poi usarlo. Ciò che viene dopo dipende da ciò che il mondo ha risposto,
e quindi non può essere un dato già scritto. Dev'essere qualcosa che aspetta la risposta: una
procedura.

@esempio[(define (ret value) (list 'ret value))
         (define (bind plan next) (list 'bind plan next))
         (define (file-text name) (list 'file-text name))
         (define tag-release
           (bind (ask (file-text "VERSION"))
                 (lambda (version)
                   (ask (process (string-append "git tag v" version))))))]

@racket[bind] tiene insieme un piano e il resto: una procedura che, ricevuta la risposta,
calcola il piano con cui proseguire. @racket[ret] è il piano che non chiede niente e risponde
con un valore già pronto.

«Una domanda, e il resto del calcolo.» È la continuazione del capitolo 13. Là la macchina,
arrivata a @racket[ask], si fermava e restituiva la domanda con la pila. Qui il programma non
viene nemmeno eseguito per essere fermato: costruisce direttamente la domanda con il suo
resto, e la consegna.

Aggiungiamo due forme che servono subito. @racket[branch] sceglie fra due piani secondo un sì
o un no del mondo. @racket[attempt] esegue un piano e ne consegna l'esito, riuscito o fallito
che sia, come un valore su cui proseguire.

@esempio[(define (branch test yes no) (list 'branch test yes no))
         (define (attempt plan) (list 'attempt plan))
         (define (perform plan world)
           (cond [(tagged? plan 'ret)
                  (done (cadr plan))]
                 [(tagged? plan 'ask)
                  (answer world (cadr plan))]
                 [(tagged? plan 'then)
                  (let ([outcome (perform (cadr plan) world)])
                    (if (tagged? outcome 'done)
                        (perform (caddr plan) world)
                        outcome))]
                 [(tagged? plan 'bind)
                  (let ([outcome (perform (cadr plan) world)])
                    (if (tagged? outcome 'done)
                        (perform ((caddr plan) (cadr outcome)) world)
                        outcome))]
                 [(tagged? plan 'branch)
                  (let ([outcome (perform (cadr plan) world)])
                    (if (tagged? outcome 'done)
                        (perform (if (cadr outcome)
                                     (caddr plan)
                                     (cadddr plan))
                                 world)
                        outcome))]
                 [(tagged? plan 'attempt)
                  (done (perform (cadr plan) world))]
                 [else (error "non è un piano" plan)]))]

Si guardi il ramo di @racket[bind], che è il cuore. @racket[perform] esegue il primo piano. Se
è riuscito, prende la risposta e la dà alla procedura: @racket[((caddr plan) (cadr outcome))].
Quella chiamata è un calcolo puro, che restituisce un piano nuovo; e @racket[perform] esegue
quello. Chi esegue chiama chi calcola, che gli rende qualcosa da eseguire. Sono eval e apply
che si chiamano a vicenda, come al capitolo 10, ma fra l'uno e l'altro adesso passa il mondo.

Per provare serve un mondo che sappia anche leggere i file. Lo facciamo a parte, e poi li
uniamo: una tabella più un'altra tabella è una tabella.

@esempio[(define files
           (list (cons 'file-text
                       (lambda (request)
                         (if (equal? (cadr request) "VERSION")
                             (done "1.4.2")
                             (failed (list 'missing (cadr request))))))))
         (perform tag-release (append terminal files))
         (perform tag-release terminal)]

Nel primo caso il piano ha fatto due richieste a due mondi diversi, e @racket[perform] ha
mandato ciascuna al suo gestore guardandone il cartiglio. Nel secondo nessuno sapeva leggere
i file, e l'esito lo dice.

@section{Il prezzo di bind}

Chiediamo a @racket[tag-release] ciò che abbiamo chiesto a @racket[release]: che cosa farai?
Bisogna insegnare a @racket[requests] le forme nuove. Per quasi tutte è facile.

@esempio[(define (requests plan)
           (cond [(tagged? plan 'ask) (list (cadr plan))]
                 [(tagged? plan 'then)
                  (append (requests (cadr plan))
                          (requests (caddr plan)))]
                 [(tagged? plan 'branch)
                  (append (requests (cadr plan))
                          (append (requests (caddr plan))
                                  (requests (cadddr plan))))]
                 [(tagged? plan 'attempt)
                  (requests (cadr plan))]
                 [(tagged? plan 'bind)
                  (append (requests (cadr plan))
                          (list 'unknown))]
                 [else '()]))
         (requests tag-release)]

Davanti a @racket[bind] si sa che cosa chiede il primo piano. Del resto non si sa niente: è
una @racket[lambda], e una @racket[lambda], si è detto al capitolo 13, è una scatola chiusa.
Per sapere che cosa c'è dentro bisognerebbe darle una risposta, e la risposta non c'è finché
il mondo non l'ha data.

Con @racket[branch] è diverso.

@esempio[(define (file-exists name) (list 'file-exists name))
         (define careful
           (branch (ask (file-exists "go.mod"))
                   (ask (process "go test ./..."))
                   (ret "niente da provare")))
         (requests careful)]

Anche qui ciò che accadrà dipende dal mondo. Ma i due rami sono dati, scritti tutti e due nel
piano, e si possono leggere prima. Non sappiamo quale strada verrà presa; sappiamo quali
strade ci sono.

È una distinzione che pesa. Un piano fatto di @racket[then], @racket[branch] e
@racket[attempt] è leggibile per intero prima di partire. Un @racket[bind] ci mette dentro un
punto cieco. Chi scrive un piano ha quindi una ragione per usare lo strumento più debole che
gli basta: @racket[then] quando la risposta non serve, @racket[branch] quando serve soltanto
un sì o un no, @racket[bind] quando non se ne può fare a meno. Il prossimo capitolo è su ciò
che si guadagna a tenersi dalla parte leggibile.

@section{Con i tipi}

Il nostro piano è una lista con un cartiglio, e niente vieta di scriverne uno storto: un
@racket[branch] con un ramo solo, un @racket[bind] la cui procedura aspetta un numero e
riceve un testo. In un linguaggio con i tipi dei capitoli scorsi il piano si dichiara, e
quegli errori li trova il giudice. La dichiarazione avrebbe pressappoco questa forma. La
notazione è quella di bottega, che incontreremo per intero all'ultimo capitolo.

@racketblock[(data Cmd : (→ Type (Type 1))
               (ret     : (→ A (Cmd A)))
               (bind    : (∀ ((A Type)) (→ (Cmd A) (→ A (Cmd B)) (Cmd B))))
               (then    : (∀ ((A Type)) (→ (Cmd A) (Cmd B) (Cmd B))))
               (branch  : (→ (Cmd Bool) (Cmd A) (Cmd A) (Cmd A)))
               (attempt : (→ (Cmd A) (Cmd (Outcome A))))
               (ask     : (→ (Req A) (Cmd A))))]

@racket[data] dichiara un tipo elencandone i costruttori, che sono i nostri cartigli.
@racket[(Cmd A)] è il tipo di un piano che, eseguito, risponde con un @racket[A]. Le righe si
leggono con ciò che sappiamo dal capitolo 14, e dicono quello che il nostro @racket[perform]
dava per inteso:

@itemlist[
  @item{@racket[bind] prende un piano che risponde con un @racket[A] e una procedura da
        @racket[A] a un piano: la risposta dell'uno ha il tipo che l'altra aspetta;}
  @item{@racket[branch] vuole per prima cosa un piano che risponde sì o no, e due rami con la
        stessa risposta: è la regola di @racket[if];}
  @item{@racket[attempt] risponde con un @racket[Outcome], cioè @racket[done] o
        @racket[failed]: il fallimento è nel tipo;}
  @item{@racket[ask] prende una @racket[(Req A)], una richiesta la cui risposta è un
        @racket[A].}]

@racket[Req] è il tipo delle richieste, e va dichiarato allo stesso modo. Ogni sua riga
dice che cosa si consegna al mondo e di che tipo è ciò che torna: un processo dà la sua
uscita, un'osservazione dà un sì o un no. Chiedere una cosa che non è una richiesta, o usare
una risposta come se fosse di un altro tipo, non è un guasto a metà dell'esecuzione: è un
errore di tipo, e il piano non parte.

Poi c'è ciò che i tipi non dicono e il capitolo scorso sì. La procedura dentro un
@racket[bind] è scritta in un linguaggio totale: ricevuta una risposta, finisce, e restituisce
un piano. Calcolare un piano non tocca niente e termina sempre. Ciò che può non finire, o
fallire, è il mondo; e sta tutto da una parte sola, in chi esegue.

@section[#:tag "piano-controluce"]{In controluce: la macchina, divisa in due}

Nella pagina del capitolo 10 c'era una riga, in @racket[m-apply], che non abbiamo mai messo in
discussione: @racket[(apply proc args)], per le primitive. Lì la macchina usciva da sé e
faceva fare qualcosa a Racket. Finché le primitive erano @racket[+] e @racket[car], non
c'era niente da dire. Ma da quella stessa porta passa anche @racket[displayln], e chiunque
agisca: nel mezzo di una valutazione, in un momento che dipende dall'ordine in cui la macchina
visita le espressioni.

Il piano toglie quella porta dal mezzo e la mette in fondo.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{}                          @bold{la macchina del capitolo 10}          @bold{qui})
        (list "valutare"                       "calcola, e ogni tanto agisce"              "calcola un piano, e non agisce mai")
        (list "le primitive che agiscono"      "applicate durante la valutazione"          "richieste, scritte nel piano")
        (list "chi le esegue"                  "apply, nel mezzo"                          "perform, dopo, in un posto solo")
        (list "che cosa farà il programma"     "lo si sa eseguendolo"                      "lo si legge nel piano")
        (list "un errore del mondo"            "interrompe la macchina"                    "è un esito, un valore")
        (list "il mondo"                       "uno, quello vero"                          "una tabella, che si sceglie"))]

Eval e apply ci sono ancora tutti e due, e si chiamano ancora a vicenda. Ma eval è diventato
puro, e totale; apply è diventato piccolo, e non decide niente: percorre il piano e porta le
richieste a chi le sa soddisfare. Le decisioni, cioè l'ordine dei passi, i rami, che cosa fare
di un fallimento, stanno scritte nel piano, dove si vedono.

I momenti, che al capitolo 11 erano due, sono diventati tre: si @emph{controlla} il programma, e sono i tipi; si guarda il @emph{piano} che
calcola, senza eseguirlo; e lo si @emph{esegue}.

@section{Altrove}

@bold{Haskell} è il linguaggio in cui questa idea è diventata famosa. Al capitolo 11 si era
detto che ha tenuto l'ordine normale e ha rinunciato all'assegnamento, e ci si poteva chiedere
come faccia a scrivere su un file. Fa così: un valore di tipo @tt{IO a} non è un'azione, è la
descrizione di un'azione che risponde con un @tt{a}. Un programma intero è un solo grande
valore di quel tipo, e ad agire è chi lo riceve. L'operatore che lega un passo al seguente si
scrive @tt{>>=} e si legge @emph{bind}.

@bold{Guardare prima di fare} è un'abitudine di chi amministra macchine. @tt{make -n} stampa i
comandi che eseguirebbe. Terraform separa i due momenti con due comandi, che si chiamano
proprio @tt{plan} e @tt{apply}. Una base di dati, davanti a @tt{EXPLAIN}, mostra come
eseguirebbe un'interrogazione, e non la esegue.

@bold{Le interfacce.} In React una componente non disegna sullo schermo: restituisce la
descrizione di ciò che vorrebbe vedere, e una parte della libreria la confronta con quella di
prima e tocca lo schermo dove serve. In Elm la funzione che reagisce a un evento restituisce
lo stato nuovo insieme a un valore che descrive che cosa chiedere al mondo.

@bold{@tt{.then}.} In JavaScript una promessa è un calcolo che darà una risposta più tardi, e
@tt{p.then(f)} dice che cosa fare della risposta: è un @racket[bind]. La differenza è che la
promessa è già partita quando la si ha in mano. Un piano non è partito.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva un mondo che, invece di scrivere le righe, le raccoglie in una lista che
        si può leggere dopo. (Serve lo stato racchiuso del capitolo 8.) È un mondo che non
        tocca niente: a che cosa può servire?}

  @item{Si aggiunga la forma @racket[or-else]: esegue il primo piano, e se fallisce esegue il
        secondo. Poi la si riscriva usando soltanto @racket[attempt] e @racket[bind]. Che cosa
        si perde, con la seconda versione, davanti a @racket[requests]?}

  @item{@racket[then] si può scrivere con @racket[bind] e una procedura che ignora il proprio
        argomento. Lo si faccia, e si chieda a @racket[requests] che cosa farà
        @racket[release] scritto così. È il prezzo di @racket[bind], pagato senza motivo.}

  @item{Si aggiunga la forma @racket[fmap], che esegue un piano e trasforma la risposta con
        una procedura, senza chiedere altro al mondo. Che cosa dice @racket[requests] di un
        piano con @racket[fmap]? Perché, a differenza di @racket[bind], non c'è un punto
        cieco?}

  @item{Si scriva un piano che prova a fare una cosa fino a tre volte, fermandosi alla prima
        che riesce. È il carburante del capitolo scorso. Si può scrivere senza @racket[bind]?}

  @item{Un gestore può chiedere a una persona. Si scriva un mondo in cui la richiesta
        @racket[(confirm "procedo?")] viene soddisfatta da una procedura che risponde sempre
        sì, e uno in cui risponde sempre no; poi un piano che mette in opera soltanto dopo
        una conferma.}

  @item{Si scriva @racket[run-plan], che percorre un piano come @racket[perform] ma senza
        usare la ricorsione di Racket per ricordare che cosa resta da fare: con una pila, come
        al capitolo 13. Che cosa diventa possibile, avendola?}

  @item{I gestori di @racket[bad-day] e di @racket[terminal] decidono qualcosa? Si provi a
        scrivere un gestore che, ricevuta una richiesta, ne fa in realtà due. Perché un mondo
        fatto così toglierebbe valore a ciò che si legge nel piano?}]

Fuori da qui, una struttura come il nostro piano si chiama monade libera, e i gestori
interpreti o @emph{handler}. L'idea di tenere gli effetti fuori dal calcolo descrivendoli
viene, per la via di Haskell, da Eugenio Moggi e Philip Wadler, intorno al 1990.
