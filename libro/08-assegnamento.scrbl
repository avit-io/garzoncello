#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "assegnamento"]{Assegnamento}

I restauratori chiamano @italic{pentimento} il segno di un ripensamento del pittore: una mano
che prima stava più in alto, un cappello poi tolto, un cane cancellato che col tempo riaffiora
sotto il colore fattosi trasparente. L'affresco quasi non ne ammette: l'intonaco asciuga in un
giorno, e ciò che si è dipinto resta com'è. La pittura a olio sì. Si dipinge sopra, e ciò che
c'era prima non c'è più, salvo per chi guarda con i raggi giusti.

I sette capitoli fin qui sono stati affresco: ogni nome ha ricevuto un valore una volta, e l'ha
tenuto. Ora passiamo all'olio. Daremo al linguaggio il modo di dipingere sopra, cioè di
cambiare il valore di un nome, e vedremo che è insieme una comodità grande e la fine di una
certa innocenza. Con il pentimento entra nel quadro il tempo: c'è un prima e un dopo, e la
stessa domanda, fatta in due momenti, può avere due risposte.

@section{Un conto in banca}

Un conto ha un saldo. Si preleva, e il saldo scende; se non basta, la banca rifiuta.

@esempio[(define balance 100)
         (define (withdraw amount)
           (if (>= balance amount)
               (begin (set! balance (- balance amount))
                      balance)
               "fondi insufficienti"))
         (withdraw 25)
         (withdraw 25)
         (withdraw 60)
         (withdraw 15)]

Si guardino la terza e la quarta riga. È la stessa espressione, @racket[(withdraw 25)], e ha
dato due valori diversi. In sette capitoli non era mai successo, e non poteva succedere.

Le novità sono due. @racket[set!] è la forma speciale che cambia il valore di un nome già
definito: @racket[(set! balance 75)] non crea niente, dipinge sopra. Il punto esclamativo è
un'usanza di Scheme per avvertire chi legge: qui si modifica qualcosa.

@racket[begin] valuta più espressioni una dopo l'altra e restituisce il valore dell'ultima.
Viene da chiedersi perché non ci sia servito prima. La risposta è che prima non avrebbe avuto
senso: valutare un'espressione e buttarne via il valore, in un mondo dove valutare non lascia
tracce, è non fare niente. Mettere le cose @emph{in sequenza} serve soltanto quando almeno una
di esse cambia qualcosa. La sequenza è figlia dell'assegnamento.

@section{Stato racchiuso}

Quel @racket[balance] sta sul banco, alla portata di tutti. Qualunque procedura può cambiarlo,
anche per sbaglio, e di conti ce n'è uno solo. Sappiamo già come si nasconde un nome: lo si
mette dentro.

@esempio[(define (make-withdraw balance)
           (lambda (amount)
             (if (>= balance amount)
                 (begin (set! balance (- balance amount))
                        balance)
                 "fondi insufficienti")))
         (define w1 (make-withdraw 100))
         (define w2 (make-withdraw 100))
         (w1 50)
         (w2 70)
         (w1 40)]

@racket[make-withdraw] fabbrica conti. Ognuno è una chiusura con il proprio @racket[balance], e
i due non si disturbano: @racket[w1] è sceso a 10 mentre @racket[w2] è fermo a 30. Fuori da
quelle due procedure, nessuno può toccare i saldi, e nemmeno leggerli.

Con lo scambio di messaggi del capitolo scorso si ottiene un conto intero.

@esempio[(define (make-account balance)
           (define (withdraw amount)
             (if (>= balance amount)
                 (begin (set! balance (- balance amount))
                        balance)
                 "fondi insufficienti"))
           (define (deposit amount)
             (set! balance (+ balance amount))
             balance)
           (lambda (message amount)
             (cond [(eq? message 'withdraw) (withdraw amount)]
                   [(eq? message 'deposit) (deposit amount)]
                   [else (error "richiesta sconosciuta" message)])))
         (define acc (make-account 100))
         (acc 'withdraw 30)
         (acc 'deposit 50)
         (acc 'withdraw 200)]

(Il corpo di una procedura può contenere più espressioni in fila, come quello di
@racket[deposit]: c'è un @racket[begin] sottinteso.)

Al capitolo 7 avevamo detto che un oggetto è «uno stato racchiuso e un modo di rispondere ai
messaggi», ma lo stato, allora, non cambiava. Ora cambia, e l'oggetto è completo: ha una storia.

@section{Che cosa si guadagna}

Al capitolo 2 si è affermato, sulla parola, che la @racket[fib] ad albero per calcolare il
trentesimo numero fa 2 692 537 chiamate. Controlliamo. Basta un contatore, e una riga in più
nella procedura.

@esempio[(define calls 0)
         (define (slow-fib n)
           (set! calls (+ calls 1))
           (cond [(= n 0) 0]
                 [(= n 1) 1]
                 [else (+ (slow-fib (- n 1))
                          (slow-fib (- n 2)))]))
         (slow-fib 30)
         calls]

Tornava. Ma si provi a immaginare lo stesso conteggio senza @racket[set!]. La procedura
dovrebbe ricevere il contatore come argomento e restituirlo aggiornato insieme al risultato, e
così ogni sua chiamata, e ogni procedura che la chiama: una modifica di una riga diventerebbe
una modifica di tutto il programma. Con l'assegnamento, chi conta e chi calcola non devono
sapere l'uno dell'altro.

Questo è il guadagno, ed è reale: lo stato permette a una parte del programma di ricordare
qualcosa senza che tutte le altre debbano portarglielo. Il mondo è fatto di cose che durano e
cambiano, conti, magazzini, partite; con l'assegnamento un programma può avere pezzi che
somigliano a quelle cose.

@section{Che cosa si perde}

Si perde il modello di sostituzione, e con lui parecchio altro.

Proviamo ad applicarlo. Per valutare @racket[((make-withdraw 100) 25)] si mette 100 al posto di
@racket[balance] nel corpo:

@verbatim{
(if (>= 100 25)
    (begin (set! 100 (- 100 25))
           100)
    "fondi insufficienti")
}

@tt{(set! 100 75)} non vuol dire niente; e anche chiudendo un occhio, il risultato sarebbe 100,
che è sbagliato. Il modello non si è guastato in un dettaglio: è crollato il suo presupposto.
Sostituire un nome con il suo valore ha senso se il nome @emph{è} il suo valore, una volta per
tutte. Un nome che si può riassegnare non è un valore: è un @emph{posto} dove sta un valore, e
di un posto bisogna sapere, oltre a che cosa contiene, @emph{quando} lo si guarda.

Le conseguenze si toccano con mano. A scuola si impara che una cosa sommata a sé stessa è il
doppio di quella cosa.

@esempio[(define w (make-withdraw 100))
         (+ (w 10) (w 10))
         (define w (make-withdraw 100))
         (* 2 (w 10))]

Non più. Due espressioni che «dovrebbero» essere uguali non lo sono, perché @racket[(w 10)]
non è una quantità: è un evento, e accade ogni volta che lo si scrive. La proprietà perduta ha
un nome, @emph{trasparenza referenziale}: poter mettere una cosa al posto di un'altra uguale
senza cambiare il risultato. È ciò che rende possibile ragionare su un programma con l'algebra.
Dove c'è assegnamento, per sapere che cosa fa un pezzo di programma non basta leggerlo: bisogna
sapere che cosa è accaduto prima.

Si perde anche un'idea che pareva ovvia, quella di @emph{uguale}.

@esempio[(define anna (make-withdraw 100))
         (define bruno (make-withdraw 100))
         (define carla anna)
         (anna 30)
         (bruno 30)
         (carla 30)]

Anna e Bruno hanno due conti nati identici, e restano due conti: ciascuno scende per conto suo.
Carla non ha un conto suo: ha un altro nome per quello di Anna, e il suo prelievo lo trova già
diminuito. Finché niente cambiava, la differenza fra «due cose uguali» e «la stessa cosa con
due nomi» non si poteva nemmeno osservare, e infatti non ce ne siamo mai curati. Ora è la
differenza fra un programma giusto e uno sbagliato, e non sta scritta in nessuna riga: sta
nella storia di come i nomi sono stati dati.

Infine conta l'ordine. In @racket[(+ (w 10) (w 10))] è indifferente quale dei due prelievi
avvenga prima, ma basta poco perché non lo sia (l'esercizio 4 lo mostra), e allora il valore di
un'espressione dipende dall'ordine in cui la macchina ne valuta le parti: una cosa a cui, fin
qui, non avevamo dovuto pensare mai.

Niente di tutto questo significa che l'assegnamento sia da evitare. Significa che ha un
prezzo, e che lo si paga in capacità di ragionare. Chi programma bene lo usa come il pittore
usa il pentimento: dove serve, e sapendo che cosa copre.

@section{Il modello ad ambienti}

Serve un modello nuovo, in cui i nomi siano posti. Lo avevamo intravisto al primo capitolo,
come un registro con i nomi a sinistra e i valori a destra. Era troppo semplice: un registro
solo non spiega come @racket[w1] e @racket[w2] possano avere ciascuno il proprio
@racket[balance].

I registri sono molti, e ognuno, tranne il primo, rimanda a un altro. Un registro con il suo
rimando si chiama @emph{ambiente}. Le regole sono quattro.

@itemlist[#:style 'ordered
  @item{@bold{Un nome} si cerca nel registro in cui ci si trova. Se non c'è, si segue il
        rimando e si cerca nel successivo, e così via fino al registro globale. Il primo che si
        incontra è quello buono.}
  @item{@bold{Una @racket[lambda]}, quando viene valutata, produce una procedura fatta di tre
        cose: i parametri, il corpo, e l'ambiente in cui la @racket[lambda] è stata valutata.}
  @item{@bold{Applicare} una procedura vuol dire aprire un registro nuovo, scrivervi i
        parametri con accanto gli argomenti, e farlo rimandare all'ambiente che la procedura si
        porta dietro. Il corpo si valuta lì.}
  @item{@bold{@racket[define]} scrive una riga nuova nel registro in cui ci si trova.
        @bold{@racket[set!]} cerca il nome come dice la regola 1, e ne cambia il valore dove lo
        trova.}]

Rivediamo i due conti. @racket[(make-withdraw 100)] apre un registro con dentro
@racket[balance: 100]; lì dentro viene valutata la @racket[lambda], che dunque nasce con quel
registro attaccato. La seconda chiamata ne apre un altro. Dopo i tre prelievi di prima, la
situazione è questa.

@verbatim{
             ┌────────────────────────────────────────────┐
  globale    │ make-withdraw: ...     w1: ●       w2: ●   │
             └────────────────────────▲───────────▲───────┘
                                      │           │
                         ┌────────────┴──┐   ┌────┴──────────┐
                         │ balance: 10   │   │ balance: 30   │
                         └───────────────┘   └───────────────┘
                          il registro         il registro
                          di w1               di w2
}

Quando si chiama @racket[(w1 40)], la regola 3 apre un registro con @racket[amount: 40] che
rimanda a quello di @racket[w1]. Il corpo cerca @racket[balance]: non è nel registro nuovo,
segue il rimando, lo trova, e @racket[set!] lo cambia lì. Il registro di @racket[w2] non è
sulla strada, e non viene toccato.

Con questo modello si pagano tre debiti in una volta.

Al capitolo 3 ci si era chiesti dove @racket[add5] trovasse @racket[n], visto che
@racket[adder] aveva finito da un pezzo. La sostituzione rispondeva: il 5 è scritto nel corpo.
La risposta vera è la regola 2: la procedura si porta dietro il registro in cui è nata, e quel
registro vive finché c'è qualcuno che vi rimanda. Una @emph{chiusura} è questo, una procedura
con il suo ambiente.

Al capitolo 2 si era detto che una procedura interna «vede» i nomi di quella che la contiene, e
lo si era chiamato visibilità lessicale. È la regola 3: il registro nuovo rimanda all'ambiente
dove la procedura è stata @emph{definita}, non a quello di chi la chiama. La differenza si
vede bene qui.

@esempio[(define rate 10)
         (define (fee amount) (* amount rate))
         (define (bill rate) (fee 100))
         (bill 99)]

@racket[bill] ha un parametro che si chiama @racket[rate] e vale 99, e chiama @racket[fee].
Quale @racket[rate] vede @racket[fee]? Quello del luogo in cui è stata scritta, il globale: 10.
Se il registro di @racket[fee] rimandasse a quello di chi la chiama, vedrebbe 99, e una
procedura cambierebbe comportamento secondo il nome che un estraneo ha dato ai propri
parametri. Quest'altra regola esiste, si chiama @emph{visibilità dinamica}, e i primi Lisp
l'avevano, più per incidente che per scelta. Fu Scheme, nel 1975, a fare della regola
lessicale la norma; oggi la seguono quasi tutti i linguaggi.

E al capitolo 6 si era avvertito che @racket[eval], dentro un file, chiede in quale ambiente
valutare. Ora si capisce che non potrebbe farne a meno: un'espressione come
@racket[(* amount rate)], da sola, non ha un valore. Lo ha in un ambiente.

@section{Dati che cambiano}

Se i nomi possono cambiare valore, viene naturale chiedere lo stesso alle coppie. In Scheme si
può: @tt{set-car!} e @tt{set-cdr!} modificano una coppia esistente, e SICP ne fa largo uso.
Racket ha fatto una scelta diversa, e istruttiva: le sue coppie non si possono modificare. Chi
vuole coppie che cambiano deve chiederle a parte, e portano un altro nome.

@esempio[(define m (mcons 1 2))
         (mcar m)
         (set-mcar! m 10)
         (mcar m)]

La ragione della scelta sta in ciò che abbiamo appena visto. Al capitolo 5 si era detto che due
liste possono avere la stessa coda, e che «finché nessuno modifica niente, condividere è gratis
e senza pericolo». Ecco il pericolo.

@esempio[(define n m)
         (set-mcar! n 99)
         (mcar m)]

Abbiamo cambiato @racket[n], e @racket[m] è cambiata, perché erano la stessa coppia con due
nomi: Anna e Carla. Con liste lunghe e condivise in molti punti, una modifica in un posto
riaffiora in posti che nessuno si aspetta. Rendere le coppie immutabili, salvo richiesta,
toglie di mezzo l'intera famiglia di sorprese.

Chiudiamo intanto il conto aperto al capitolo 7, dove per allungare la tabella delle figure
avevamo ridefinito @racket[table] di sfuggita. Ora si può fare apertamente.

@esempio[(define (put! op type proc)
           (set! table (cons (list op type proc) table)))
         (put! 'area 'triangle
               (lambda (t) (/ (* (car t) (cadr t)) 2)))
         (area (attach-tag 'triangle (list 3 4)))]

@section[#:tag "assegnamento-controluce"]{In controluce: il pezzo che mancava}

Alla fine del capitolo 6 avevamo l'elenco dei cinque rami di @bold{eval}, e ne sapevamo
scrivere quattro. Mancava il registro dei nomi. Eccolo, e con lui le due regole prendono la
forma che terranno.

@itemlist[
  @item{@bold{eval} riceve due cose: un'espressione @emph{e un ambiente}. Un nome lo cerca
        nell'ambiente. Una @racket[lambda] diventa una procedura che ricorda quell'ambiente.
        Una combinazione si valuta parte per parte, nello stesso ambiente, e passa ad apply.}
  @item{@bold{apply} riceve una procedura e gli argomenti. Estende l'ambiente della procedura
        con un registro nuovo, parametri e argomenti, e chiede a eval di valutarvi il corpo.}]

Si confronti con il primo capitolo. Là apply valutava il corpo «con gli argomenti al posto dei
parametri». Ora lo valuta «in un registro dove i parametri valgono gli argomenti». È la stessa
frase, detta in un modo che regge anche quando i valori cambiano. La sostituzione era questo
modello, visto da lontano, in un mondo dove non serviva distinguere.

Un ambiente, poi, è un dato, e sappiamo di che specie: una lista di registri, ciascuno una
lista di coppie nome–valore. È l'esercizio 6 del capitolo sul codice. Scriviamone la ricerca,
che è la regola 1.

@esempio[(define (lookup-in-frame name frame)
           (cond [(null? frame) #f]
                 [(eq? name (car (car frame))) (car frame)]
                 [else (lookup-in-frame name (cdr frame))]))
         (define (lookup name env)
           (if (null? env)
               (error "nome senza valore" name)
               (let ([binding (lookup-in-frame name (car env))])
                 (if binding
                     (cdr binding)
                     (lookup name (cdr env))))))]

@esempio[(define global-frame (list (cons 'rate 10) (cons 'x 1)))
         (define inner-frame (list (cons 'x 99) (cons 'amount 40)))
         (define env (list inner-frame global-frame))
         (lookup 'amount env)
         (lookup 'x env)
         (lookup 'rate env)]

@racket[x] sta in tutti e due i registri, e vince quello più vicino; @racket[rate] non è nel
primo, e lo si trova seguendo il rimando. Una dozzina di righe, e sono già un pezzo della macchina del
capitolo 10: quando la costruiremo, questa procedura ci sarà quasi identica.

@section{Altrove}

Per quasi tutti i linguaggi, questo capitolo è il primo. @tt{x = x + 1} si insegna alla prima
lezione, e ciò che per noi ha occupato sette capitoli, calcolare senza cambiare niente, è lì
l'argomento avanzato. È un'inversione che vale la pena notare: non perché un ordine sia giusto
e l'altro sbagliato, ma perché chi impara prima l'assegnamento tende a non vederne più il
prezzo.

@bold{Python} e le chiusure. Una funzione interna può leggere i nomi di quella che la contiene,
ma per riassegnarli deve dichiararlo:

@verbatim{
def make_withdraw(balance):
    def withdraw(amount):
        nonlocal balance          # senza questa riga: errore
        balance -= amount
        return balance
    return withdraw
}

E c'è una trappola famosa, in cui prima o poi cadono tutti.

@verbatim{
fs = [lambda: i for i in range(3)]
[f() for f in fs]                 # [2, 2, 2], non [0, 1, 2]
}

Con il modello ad ambienti non è un mistero. Le tre @tt{lambda} non hanno catturato tre valori:
rimandano tutte allo stesso registro, in cui c'è un solo @tt{i}, che il ciclo riassegna. Quando
finalmente le si chiama, @tt{i} vale 2 per tutte. Una chiusura cattura un posto, non ciò che il
posto conteneva in quel momento. JavaScript aveva lo stesso inciampo con @tt{var}, e ha
introdotto @tt{let} anche per questo.

@bold{Rust} prende sul serio il paragrafo su Anna e Carla, e ne fa una regola che il
compilatore controlla: di un dato si possono avere molti nomi che lo leggono, oppure uno solo
che lo modifica, mai le due cose insieme. Condividere va bene, cambiare va bene; è la somma che
fa danni.

@bold{Haskell} sceglie la via più drastica: l'assegnamento non c'è. Tutto il linguaggio è
affresco, e gli effetti sul mondo vengono descritti invece che eseguiti. È anche, in altro modo,
la strada di bottega, dove la valutazione è pura e produce un @emph{piano}, un dato che dice
che cosa fare, e solo dopo qualcuno lo esegue. Ci arriveremo all'ultimo capitolo; per ora basti
sapere che la domanda «dove metto il tempo?» ha più di una risposta, e che metterlo dappertutto
è soltanto la più antica.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva @racket[make-accumulator], che dato un valore iniziale restituisce una
        procedura; ogni volta che la si chiama con un numero, lo somma al totale e restituisce
        il totale.}

  @item{Si scriva @racket[make-monitored], che data una procedura @racket[f] di un argomento ne
        restituisce un'altra che fa lo stesso lavoro, ma conta le proprie chiamate; se le si
        passa il simbolo @racket['how-many-calls?] restituisce il conteggio. È il contatore del
        testo, senza toccare la procedura contata.}

  @item{Si modifichi @racket[make-account] in modo che il conto sia protetto da una parola
        d'ordine, un simbolo dato alla creazione e richiesto a ogni operazione.}

  @item{Si definisca una procedura @racket[f] tale che @racket[(+ (f 0) (f 1))] dia 0 se gli
        argomenti di @racket[+] vengono valutati da sinistra a destra, e 1 se da destra a
        sinistra. (Racket garantisce da sinistra a destra; lo standard di Scheme non garantisce
        nulla. Con l'assegnamento, è una differenza che si vede.)}

  @item{Si disegnino i registri dopo queste definizioni, e si dica che cosa rispondono le
        ultime due righe.
        @racketblock[
          (define (make-counter)
            (define count 0)
            (lambda ()
              (set! count (+ count 1))
              count))
          (define c1 (make-counter))
          (define c2 (make-counter))
          (c1)
          (c1)
          (c2)]}

  @item{Si traduca in Racket la trappola di Python: una lista di tre procedure senza argomenti
        ottenuta con @racket[(map (lambda (i) (lambda () i)) '(0 1 2))]. Chiamandole, che cosa
        rispondono? Perché qui non c'è la trappola? Si disegnino i registri.}

  @item{Si scriva @racket[extend-env], che dati una lista di nomi, una lista di valori e un
        ambiente restituisce l'ambiente allungato con un registro nuovo, in modo che
        @racketblock[
          (lookup 'y (extend-env '(x y) '(1 2) env))]
        valga 2. È la regola 3, ed è l'ultimo pezzo che serve ad apply.}]

Gli esercizi 1, 2, 3 e 4 vengono da SICP (3.1, 3.2, 3.3, 3.8).
