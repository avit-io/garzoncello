#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "teoremi"]{Teoremi su un piano}

Il pavimento a scacchi è la prima cosa che si impara a disegnare in prospettiva, ed è facile
sbagliarlo. Le righe che vanno in profondità convergono tutte a un punto, e fin lì ci
arrivano tutti. Il difficile sono le righe di traverso: a che distanza metterle, via via che
si allontanano. Per generazioni i pittori le avevano messe a occhio, stringendo ogni
intervallo di un terzo rispetto al precedente, e il pavimento veniva sbagliato senza che
nessuno potesse dire dove.

Leon Battista Alberti, nel @italic{De pictura} del 1435, diede la costruzione giusta. E diede
anche un modo di controllarla, che è la parte che qui interessa. Si tiri una riga per la
diagonale di una piastrella: se il pavimento è disegnato bene, quella stessa riga è la
diagonale di tutte le piastrelle che incontra. Se devia, c'è un errore.

Non serve costruire la stanza per saperlo. Lo si verifica sul disegno, con un righello, e ciò
che si è verificato vale per ogni stanza che da quel disegno verrà fatta. Il capitolo scorso
ci ha lasciato in mano un disegno. Questo capitolo è il righello.

@section{Una domanda rimasta}

Del programma che metteva in opera volevamo sapere due cose. Che cosa farà: e a questo
risponde @racket[requests]. E le prove vengono davvero prima della messa in opera?

Per @racket[release] basta un'occhiata: sono due passi in fila. Ma un piano vero ha dei rami,
e ogni passo può fallire. «Prima» allora non è una proprietà di una lista: è una proprietà di
tutti i modi in cui l'esecuzione può andare. Vanno elencati.

@section{Tutte le storie}

Chiamiamo @emph{storia} una delle esecuzioni possibili di un piano: l'elenco di ciò che è
stato chiesto al mondo, nell'ordine. Ogni voce dice anche com'è andata: @racket[(did request)]
se la richiesta è riuscita, @racket[(tried request)] se è fallita e il piano è andato avanti
lo stesso.

Per ogni forma del piano, le storie si ricavano da quelle delle sue parti.

@itemlist[
  @item{@racket[ask]: una storia, con quella richiesta riuscita.}
  @item{@racket[then]: ogni storia del primo, seguita da ogni storia del secondo.}
  @item{@racket[branch]: ogni storia della domanda, seguita da una storia del primo ramo
        oppure da una del secondo.}
  @item{@racket[attempt]: le storie del piano; e in più quelle in cui si è rotto a un certo
        punto, perché dopo un @racket[attempt] si prosegue comunque.}
  @item{@racket[bind]: non si sa.}]

Servono tre attrezzi sulle liste. Il primo dice se tutti gli elementi superano una prova. Il
secondo applica una procedura a ogni elemento e incolla i risultati; usa @racket[accumulate]
del capitolo 5. Il terzo accoda ogni storia di un gruppo a ogni storia di un altro.

@esempio[(define (all? good? items)
           (or (null? items)
               (and (good? (car items))
                    (all? good? (cdr items)))))
         (define (flatmap f items)
           (accumulate append '() (map f items)))
         (define (each-then firsts seconds)
           (flatmap (lambda (h)
                      (map (lambda (k) (append h k)) seconds))
                    firsts))]

Poi i modi in cui una storia può rompersi: a ogni passo riuscito, quel passo poteva invece
fallire, e allora è l'ultimo.

@esempio[(define (failures history)
           (cond [(null? history) '()]
                 [(tagged? (car history) 'did)
                  (cons (list (list 'tried (cadr (car history))))
                        (map (lambda (h) (cons (car history) h))
                             (failures (cdr history))))]
                 [else
                  (map (lambda (h) (cons (car history) h))
                       (failures (cdr history)))]))
         (failures '((did a) (did b)))]

Una storia di due passi si può rompere in due modi: al primo, o al secondo dopo che il primo
è riuscito.

@esempio[(define (histories plan)
           (cond [(tagged? plan 'ask)
                  (list (list (list 'did (cadr plan))))]
                 [(tagged? plan 'then)
                  (each-then (histories (cadr plan))
                             (histories (caddr plan)))]
                 [(tagged? plan 'branch)
                  (each-then (histories (cadr plan))
                             (append (histories (caddr plan))
                                     (histories (cadddr plan))))]
                 [(tagged? plan 'attempt)
                  (append (histories (cadr plan))
                          (flatmap failures (histories (cadr plan))))]
                 [(tagged? plan 'bind)
                  (list (list 'unknown))]
                 [else (list '())]))]

Fuori da un @racket[attempt] le storie rotte non si elencano, e non per dimenticanza: lì un
passo che fallisce ferma il piano, e ciò che è accaduto fin lì è l'inizio di una storia che
c'è già.

@esempio[(define tests (process "go test ./..."))
         (define deploy (process "kubectl apply -f k8s/"))
         (histories release)]

Una storia sola, come ci si aspettava. Si noti la forma di @racket[histories]: è la stessa di
@racket[perform], ramo per ramo. Ma @racket[perform] percorre @emph{una} strada, quella che il
mondo gli fa prendere. @racket[histories] le percorre tutte, e non chiede niente a nessuno.

@section{Prima}

Ora «prima» si può dire con precisione. Una richiesta ne precede un'altra, in un piano, se in
ogni storia, ogni volta che la seconda è riuscita, la prima era già riuscita.

@esempio[(define (in-order? earlier later history seen)
           (cond [(null? history) #t]
                 [(eq? (car history) 'unknown) #f]
                 [(equal? (car history) (list 'did earlier))
                  (in-order? earlier later (cdr history) #t)]
                 [(equal? (car history) (list 'did later))
                  (and seen
                       (in-order? earlier later (cdr history) seen))]
                 [else
                  (in-order? earlier later (cdr history) seen)]))
         (define (precedes? earlier later plan)
           (all? (lambda (history)
                   (in-order? earlier later history #f))
                 (histories plan)))
         (precedes? tests deploy release)
         (precedes? deploy tests release)]

@racket[in-order?] scorre una storia ricordando se la prima richiesta è già riuscita. Se
incontra la seconda senza averla vista, la storia non è in ordine. Una storia con un punto
cieco non è in ordine mai: di ciò che non si può leggere non si afferma niente.

Proviamolo su piani meno ovvi. Al capitolo scorso ne avevamo scritto uno prudente, che lancia
le prove soltanto se c'è qualcosa da provare. Mettiamogli in coda la messa in opera.

@esempio[(define careful-release
           (then (branch (ask (file-exists "go.mod"))
                         (ask tests)
                         (ret "niente da provare"))
                 (ask deploy)))
         (precedes? tests deploy careful-release)
         (histories careful-release)]

Falso, e le storie dicono perché. Sono due, e nella seconda il file non c'è, le prove non
partono, e si mette in opera lo stesso. Chi ha scritto il piano pensava a un progetto senza
niente da provare. Il piano dice un'altra cosa: se quel file sparisce, per un errore
qualunque, ciò che va in produzione non è stato provato da nessuno.

E questo è l'errore di chi ha fretta. Le prove ogni tanto falliscono per ragioni che non
c'entrano, e qualcuno le avvolge in un @racket[attempt] «per non bloccare tutto».

@esempio[(define hasty-release
           (then (attempt (ask tests))
                 (ask deploy)))
         (precedes? tests deploy hasty-release)
         (histories hasty-release)]

Anche qui due storie. Nella seconda le prove sono state @emph{tentate}, sono fallite, e la
messa in opera è partita. Le prove ci sono, vengono prima, e non contano niente.

Si pensi a come si troverebbero questi due errori senza il piano. Bisognerebbe eseguire il
programma in un mondo in cui il file manca, e in uno in cui le prove falliscono, e accorgersi
che in fondo qualcosa è partito. Sono proprio i casi che nessuno prova, perché sono quelli in
cui le cose vanno storte. @racket[histories] non ha bisogno che vadano storte: sa che
possono.

Infine un piano con @racket[bind].

@esempio[(precedes? tests deploy tag-release)]

Falso, anche se @racket[tag-release] non mette in opera niente. È una risposta prudente: dove
c'è un punto cieco non si promette. È il prezzo di @racket[bind], visto dal lato di chi
dimostra.

@section{Dal controllo al teorema}

Fin qui abbiamo chiamato @racket[precedes?] a mano, e una cosa che si chiama a mano prima o
poi ci si dimentica di chiamarla. Ma abbiamo un giudice, e dal capitolo 15 sa accettare una
definizione soltanto se una certa espressione, calcolata, dà il valore dichiarato. Mettiamo
nell'ambiente della macchina i piani e la procedura, e scriviamo la proprietà come un tipo.

@esempio[(define-variable! 'precedes? precedes? the-env)
         (define-variable! 'tests tests the-env)
         (define-variable! 'deploy deploy the-env)
         (define-variable! 'release release the-env)
         (define-variable! 'hasty-release hasty-release the-env)]

@esempio[(run '(claim tested-first
                 (Equal (precedes? tests deploy release) #t)))
         (run '(define tested-first refl))]

Accettata. @racket[tested-first] è una dimostrazione che in @racket[release] le prove
precedono la messa in opera, e sta nel programma accanto al piano di cui parla.

@esempio[(run '(claim hasty-tested-first
                 (Equal (precedes? tests deploy hasty-release) #t)))
         (eval:error (run '(define hasty-tested-first refl)))]

Rifiutata. E si badi a che cosa è successo, e a che cosa no. Non è partita una messa in opera
che poi è fallita. Non è partito niente: nessun processo, nessuna richiesta. Il programma che
contiene quel piano e quella dichiarazione non supera il controllo, come non lo superava
quello che sommava un numero a un testo.

Questo è lo stesso esempio, in bottega.

@racketblock[(claim release (Cmd Out))
             (define release
               (then (run (exec "go" (list "test" "./...")))
                     (run (exec "kubectl" (list "apply" "-f" "k8s/")))))

             (claim tested-first
               (Precedes (program? "go" "test") (program? "kubectl" "apply") release))
             (define tested-first auto)]

@racket[Precedes] è una proposizione, come @racket[Equal]. @racket[auto], lo si è detto, vuol
dire «la dimostrazione trovala tu, calcolando». Con i due passi scambiati il programma è
rifiutato alla riga della prova, e il messaggio dice che la proposizione, calcolata, non dà
vero.

@section{Perché basta calcolare}

Al capitolo 15 @racket[refl] si fermava davanti a «per ogni @italic{n}». Qui ha dimostrato una
proprietà di @emph{tutte} le esecuzioni di un piano. Come mai è bastato calcolare?

Perché le esecuzioni possibili di un piano senza @racket[bind] sono in numero finito, e stanno
scritte nel piano. Ogni @racket[branch] ne raddoppia al più il numero, ogni @racket[attempt]
ne aggiunge qualcuna; nessuna forma ne produce infinite. «Per ogni storia» è allora una
domanda su una lista, e a una lista si può chiedere tutto.

E si regge su ciò che si è costruito nei capitoli scorsi, pezzo per pezzo. Il piano è un dato,
perché calcolarlo non agisce. Il calcolo del piano finisce, perché il linguaggio è totale;
finisce @racket[histories], che scende nella struttura del piano; finisce @racket[precedes?].
Il giudice può eseguirli senza timore, e la sua risposta è una dimostrazione perché in un
linguaggio totale un programma del tipo giusto lo è.

Dove un piano dipende da qualcosa che non si conosce ancora, per esempio da quale cartella di
sorgenti gli verrà data, calcolare non basta più, e si torna alle due strade del capitolo 15.
Bottega percorre la prima: calcola con l'incognita fin dove può. E poiché le storie non
guardano dentro le descrizioni, ma soltanto in che ordine vengono chieste, di solito può fino
in fondo: lo stesso teorema vale «per ogni sorgente».

@section{Che cosa un teorema così non dice}

Conviene essere precisi su ciò che si è dimostrato, perché è meno di quanto il nome promette.

Si è dimostrato che in ogni storia la richiesta @racket[tests] riesce prima che
@racket[deploy] riesca. È una proprietà della @emph{forma} del piano. Non si è dimostrato:

@itemlist[
  @item{che @tt{go test} provi qualcosa. Una suite di prove vuota riesce sempre;}
  @item{che il gestore faccia ciò che la richiesta dice, e soltanto quello. Era l'ultimo
        esercizio del capitolo scorso;}
  @item{che dopo la messa in opera il servizio sia in piedi. Il comando può riuscire, e il
        servizio cadere un minuto dopo.}]

Il teorema parla del piano; del mondo non sa niente, e non finge di sapere. Per sapere com'è
il mondo c'è un modo solo, ed è andare a guardare: sarà l'argomento dell'ultimo capitolo.
Intanto si è guadagnato questo: gli errori di ordine, di rami dimenticati, di fallimenti
ignorati, che sono errori nostri e non del mondo, non arrivano più all'esecuzione.

@section[#:tag "teoremi-controluce"]{In controluce: un dato, e chi lo legge}

Si contino le procedure che in questi due capitoli hanno percorso un piano.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{chi}                 @bold{che cosa ne ricava}                    @bold{tocca il mondo})
        (list @racket[perform]           "un esito, per la strada che il mondo sceglie" "sì")
        (list @racket[requests]          "che cosa potrà essere chiesto"              "no")
        (list @racket[histories]         "tutte le strade possibili"                  "no")
        (list @racket[precedes?]         "una proprietà di tutte le strade"           "no"))]

Quattro letture dello stesso dato, e hanno tutte la forma di @racket[m-eval]: un ramo per
ogni specie di cosa, e una chiamata ricorsiva per ogni parte. È la forma che aveva anche
@racket[type-of], che leggeva un programma e ne ricavava un tipo.

Al capitolo 6 si era scoperto che un programma è un dato, e al 10 che chi ha il dato in mano
può scrivergli una macchina. Qui la stessa idea ha preso un'altra piega. Di macchine se ne
possono scrivere molte, e non tutte devono @emph{eseguire}. Una esegue, una elenca, una
dimostra. Finché le azioni stavano dentro le procedure, come in @racket[release-now], la sola
lettura possibile era la prima.

@section{Altrove}

@bold{Dimostrare su tutte le strade} è ciò che fa il compilatore di Rust quando controlla i
prestiti: per ogni percorso che l'esecuzione può prendere dentro una funzione, verifica che un
dato non venga usato dopo essere stato ceduto. Chi programma in Rust conosce bene il momento
in cui il compilatore indica un ramo a cui non aveva pensato. È lo stesso momento di
@racket[careful-release].

@bold{I modelli.} Per i sistemi fatti di molte macchine che si parlano c'è un mestiere a
parte, la verifica dei modelli. Si descrive il protocollo in un linguaggio apposta, e uno
strumento ne esplora tutti gli stati raggiungibili cercandone uno che viola una proprietà. Con
TLA+, di Leslie Lamport, sono stati trovati errori in protocolli già in produzione, che si
manifestavano soltanto dopo decine di passi in un ordine preciso. Il limite è che il modello è
un documento a parte, e niente garantisce che il programma gli somigli. Qui il piano di cui si
dimostra e il piano che si esegue sono lo stesso valore.

@bold{L'ordine dichiarato.} Nei sistemi che eseguono le prove e le messe in opera a ogni
modifica, l'ordine dei lavori si scrive di solito in un file di configurazione, dicendo di
ciascuno quali altri devono essere finiti prima:

@verbatim{
deploy:
  needs: [test]
}

Non è una dimostrazione, ma è un'idea che merita attenzione: l'ordine non è scritto come
sequenza di passi. È ricavato da ciò di cui ciascuno ha bisogno. È la prossima fermata.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si ripari @racket[careful-release] in modo che @racket[precedes?] risponda vero, senza
        togliere il @racket[branch]. Ci sono almeno due modi, e dicono due cose diverse su che
        cosa fare di un progetto senza prove.}

  @item{Si scriva @racket[never?], che dice se una richiesta non riesce in nessuna storia di
        un piano, e @racket[at-most-once?]. Si trovi per ciascuna un piano che la soddisfa e
        uno che no.}

  @item{Quante storie ha un piano fatto di dieci @racket[branch] in fila? E di dieci
        @racket[attempt]? Si verifichi con @racket[length]. Che cosa dice questo sul costo di
        una dimostrazione fatta calcolando?}

  @item{Si aggiunga a @racket[histories] la forma @racket[or-else] dell'esercizio 2 del
        capitolo scorso. In quali storie il secondo piano viene eseguito, e che cosa c'è prima
        di lui?}

  @item{@racket[hasty-release] è rifiutato perché le prove sono soltanto tentate. Si scriva un
        piano in cui un @racket[attempt] sta al posto giusto, per esempio intorno a una
        pulizia finale che può fallire senza danno, e si dimostri che l'ordine è rispettato.}

  @item{Si scriva una procedura che, dato un numero di versione, restituisce un piano che
        prova, etichetta e mette in opera, senza @racket[bind]. Si dimostri l'ordine per tre
        versioni diverse. Perché tre dimostrazioni non fanno un «per ogni versione»? Che cosa
        servirebbe al giudice per farne una sola?}

  @item{@racket[in-order?] risponde falso davanti a @racket['unknown]. Si provi a farlo
        rispondere vero, e si costruisca un piano sbagliato che a quel punto verrebbe
        accettato.}

  @item{Più difficile: una proprietà che riguarda i fallimenti. «Se la messa in opera
        fallisce, il ripristino viene tentato.» Che cosa manca alle nostre storie per poterla
        dire?}]

La definizione delle storie, con @racket[did] e @racket[tried], è quella di bottega,
semplificata.
