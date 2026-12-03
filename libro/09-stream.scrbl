#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "stream"]{Stream}

A Padova, nella cappella degli Scrovegni, Giotto dipinse la vita di Maria e quella di Cristo in
una quarantina di riquadri, uno accanto all'altro lungo le pareti. Chi entra non vede una
storia che scorre: la vede tutta, ferma, e può andare con gli occhi dalla nascita alla morte e
tornare indietro. Il tempo è stato disteso nello spazio. Nessun riquadro cambia; cambia la
posizione di chi guarda.

Ma la parete non fu dipinta così, tutta insieme. L'affresco vuole l'intonaco fresco, e
l'intonaco asciuga in un giorno: ogni mattina se ne stendeva solo quanto si sarebbe riusciti a
dipingere entro sera. Quelle porzioni si chiamano @italic{giornate}, e i restauratori le
contano ancora, seguendo le giunture. Della storia intera c'era il disegno; dell'opera, ogni
giorno, soltanto il pezzo che serviva.

Questo capitolo tiene insieme le due cose. Tratteremo il tempo come Giotto, distendendolo in
una sequenza che non cambia; e la costruiremo come i suoi muratori, una giornata alla volta,
solo quando qualcuno guarda.

@section{Il tempo disteso}

Il conto in banca del capitolo scorso aveva un saldo che cambiava. Si può raccontare la stessa
vicenda senza che niente cambi: invece del saldo @emph{di adesso}, si considera la fila di
tutti i saldi, uno per ogni momento.

@esempio[(define (balances start withdrawals)
           (if (null? withdrawals)
               (list start)
               (cons start
                     (balances (- start (car withdrawals))
                               (cdr withdrawals)))))
         (balances 100 '(25 25 15))]

Sono gli stessi numeri che il conto restituiva, prelievo dopo prelievo. Ma qui non c'è nessun
@racket[set!], e @racket[balances] è una funzione nel senso della matematica: stessi prelievi,
stessa storia, sempre. Il tempo non è sparito. Si è trasferito dalla macchina al dato: ciò che
là era «prima» e «dopo», qui è «più a sinistra» e «più a destra» in una lista.

È un modo di pensare vecchio quanto la fisica, che di una palla lanciata non descrive la
posizione che cambia, ma la traiettoria, tutta insieme, come una curva. Promette di ridarci ciò
che l'assegnamento aveva tolto. Ha un solo difetto, ed è serio: con le liste costa troppo.

@section{Il prezzo delle liste}

Al capitolo 5 abbiamo composto filiere di gesti, e si era avvertito che fra un gesto e l'altro
si costruisce ogni volta una lista intera. Misuriamo. Ci serve un predicato che riconosca i
numeri primi, e, con l'attrezzo del capitolo scorso, un contatore di quante volte lo si
interroga.

@esempio[(define (prime? n)
           (define (try d)
             (cond [(> (square d) n) #t]
                   [(= 0 (remainder n d)) #f]
                   [else (try (+ d 1))]))
           (and (> n 1) (try 2)))
         (define tests 0)
         (define (counted-prime? n)
           (set! tests (+ tests 1))
           (prime? n))]

Ora una domanda modesta: qual è il secondo numero primo dopo diecimila?

@esempio[(car (cdr (filter counted-prime?
                           (enumerate-interval 10000 100000))))
         tests]

La risposta è giusta, e per averla sono stati enumerati novantamila numeri e interrogati tutti,
uno per uno. Ne servivano dieci: da 10000 a 10009. Il garzone che enumera ha riempito il
magazzino prima che quello al setaccio toccasse il primo pezzo, e il setaccio ha vagliato tutto
prima che qualcuno dicesse che di pezzi ne bastavano due.

Non è un difetto della filiera, che è chiara e resta chiara. È un difetto dell'ordine in cui il
lavoro viene fatto. Bisogna che ogni pezzo percorra tutta la strada prima che parta il
successivo, e che non parta se nessuno lo chiede.

@section{Rimandare}

Ci serve un modo di dire: questo calcolo non farlo adesso. Lo abbiamo dal capitolo 3, e non ce
n'eravamo accorti.

@esempio[(define later (lambda () (/ 1 0)))]

Nessun errore. La divisione per zero è lì, scritta, ma sta nel corpo di una @racket[lambda], e
il corpo di una @racket[lambda] non viene valutato finché qualcuno non la applica. Una
procedura senza parametri è un calcolo messo in un cassetto. Per tirarlo fuori la si chiama.

@esempio[(define promise (lambda () (+ 2 3)))
         promise
         (promise)]

Al capitolo 6 avevamo una coppia di attrezzi, @racket[quote] che ferma un'espressione ed
@racket[eval] che la fa ripartire. Questa è una coppia sorella: avvolgere in una
@racket[lambda] ferma un calcolo, applicarla lo fa ripartire. Là si rimandava per poter
guardare dentro; qui si rimanda per non fare un lavoro che forse nessuno vorrà. Un calcolo
avvolto così lo chiameremo @emph{promessa}.

@section{Una lista con il resto promesso}

Uno @emph{stream} è una lista in cui il resto non c'è ancora: al suo posto c'è la promessa di
calcolarlo. Il primo elemento è lì, subito; per avere gli altri bisogna chiedere.

@esempio[(define (stream-car s) (car s))
         (define (stream-cdr s) ((cdr s)))
         (define (stream-null? s) (null? s))]

@racket[stream-cdr] ha due parentesi dove @racket[cdr] ne aveva una: prende la promessa, e la
chiama. Tutta la differenza fra liste e stream sta in quella parentesi in più, e nella
@racket[lambda] che le corrisponde quando lo stream si costruisce.

@esempio[(define (stream-interval low high)
           (if (> low high)
               '()
               (cons low
                     (lambda () (stream-interval (+ low 1) high)))))
         (stream-interval 10000 100000)]

Si confronti con @racket[enumerate-interval]: è la stessa procedura, con una @racket[lambda]
davanti alla chiamata ricorsiva. E si guardi la risposta di Racket: un numero, e una procedura.
Dei novantamila elementi ne esiste uno. Gli altri sono un'intenzione.

I gesti della filiera si riscrivono allo stesso modo, ciascuno uguale al suo gemello sulle
liste salvo quella @racket[lambda].

@esempio[(define (stream-map f s)
           (if (stream-null? s)
               '()
               (cons (f (stream-car s))
                     (lambda () (stream-map f (stream-cdr s))))))
         (define (stream-filter keep? s)
           (cond [(stream-null? s) '()]
                 [(keep? (stream-car s))
                  (cons (stream-car s)
                        (lambda () (stream-filter keep? (stream-cdr s))))]
                 [else (stream-filter keep? (stream-cdr s))]))
         (define (stream-ref s n)
           (if (= n 0)
               (stream-car s)
               (stream-ref (stream-cdr s) (- n 1))))]

E una procedura per guardare: i primi @italic{n} elementi di uno stream, come lista. (Il caso
@racket[(= n 1)] serve a non chiedere allo stream un elemento più del necessario.)

@esempio[(define (take s n)
           (cond [(= n 0) '()]
                 [(stream-null? s) '()]
                 [(= n 1) (list (stream-car s))]
                 [else (cons (stream-car s)
                             (take (stream-cdr s) (- n 1)))]))
         (take (stream-map square (stream-interval 1 1000000)) 5)]

Ora la domanda di prima, con il contatore azzerato.

@esempio[(set! tests 0)
         (stream-car
          (stream-cdr
           (stream-filter counted-prime?
                          (stream-interval 10000 100000))))
         tests]

Dieci interrogazioni invece di novantamila e una. Il programma si legge come quello sulle
liste: enumera, setaccia, prendi il secondo. Ma il lavoro è avvenuto nell'ordine opposto. Chi
sta in fondo ha chiesto un elemento; il setaccio, per darglielo, ne ha chiesto uno
all'enumeratore, e poi un altro, finché non ne è passato uno buono. Nessuno ha fatto niente che
non gli fosse stato chiesto. È la giornata dell'affresco: si stende l'intonaco che serve oggi.

@section{Senza fine}

Se il resto è solo promesso, non c'è ragione che debba finire.

@esempio[(define (integers-from n)
           (cons n (lambda () (integers-from (+ n 1)))))
         (define naturals (integers-from 0))
         (take naturals 10)
         (stream-ref naturals 5000)]

@racket[integers-from] è una ricorsione senza caso base: non si ferma mai, e non c'è niente che
la fermi. Scritta con le liste girerebbe per sempre. Qui torna subito, perché la chiamata a sé
stessa sta in un cassetto. @racket[naturals] è, a tutti gli effetti, la sequenza di tutti i
numeri naturali: un oggetto infinito, tenuto in una coppia.

E sugli stream infiniti i gesti funzionano come sugli altri.

@esempio[(define primes (stream-filter prime? (integers-from 2)))
         (take primes 12)
         (stream-ref primes 1000)]

@racket[primes] è lo stream di tutti i numeri primi. Non abbiamo dovuto decidere in anticipo
quanti ce ne servissero: abbiamo descritto la sequenza, e poi ne abbiamo preso quanto volevamo.
Chi produce e chi consuma non hanno dovuto accordarsi su dove fermarsi, e questa è una libertà
che le liste non danno.

I conigli di Leonardo, tutti:

@esempio[(define (fib-from a b)
           (cons a (lambda () (fib-from b (+ a b)))))
         (take (fib-from 0 1) 15)]

E un procedimento che ha ventidue secoli. Eratostene, bibliotecario ad Alessandria e primo a
misurare la circonferenza della Terra, trovava i numeri primi così: si scrivono i numeri da 2
in poi; il primo è primo, e si cancellano tutti i suoi multipli; il primo dei rimasti è primo,
e si cancellano i suoi multipli; e avanti. Da allora lo si chiama @italic{crivello}, che è il setaccio del
capitolo 5 con il nome antico.

@esempio[(define (sieve s)
           (cons (stream-car s)
                 (lambda ()
                   (sieve (stream-filter
                           (lambda (x)
                             (not (= 0 (remainder x (stream-car s)))))
                           (stream-cdr s))))))
         (take (sieve (integers-from 2)) 12)]

Ogni primo trovato aggiunge un setaccio in fondo alla filiera, e la filiera si allunga da sé
man mano che si procede. Eratostene lavorava su una tavoletta, e doveva decidere prima fin dove
scrivere. Noi no.

@section{Il conto, senza pentimenti}

Torniamo al punto di partenza con gli attrezzi nuovi. La storia di un conto è uno stream di
saldi, calcolato da uno stream di prelievi.

@esempio[(define (stream-balances balance withdrawals)
           (cons balance
                 (lambda ()
                   (stream-balances (- balance (stream-car withdrawals))
                                    (stream-cdr withdrawals)))))
         (take (stream-balances 100 (integers-from 1)) 8)]

I prelievi qui sono 1, 2, 3 e così via, senza fine; potrebbero essere ciò che un utente batte
alla tastiera, che è uno stream anche quello, di cui non si conosce il seguito. Il conto
risponde a ciascuno con un saldo, come quello del capitolo 8. Ma non c'è stato né un
@racket[set!], né un posto che cambia valore, né una distinzione fra Anna e Carla di cui
preoccuparsi. Chi ha il vecchio stream ha ancora, intatta, tutta la storia.

Lo stesso comportamento, visto da due parti. Da dentro, un oggetto con uno stato che cambia;
da fuori e da lontano, una funzione fra due sequenze che non cambiano. Nessuna delle due
descrizioni è quella vera. Sono due modi di mettere il tempo: nella macchina, o nel dato.

@section{Ricordare}

Le nostre promesse hanno un difetto: ogni volta che le si chiama, rifanno il calcolo.

@esempio[(define computed 0)
         (define slow
           (lambda ()
             (set! computed (+ computed 1))
             (* 6 7)))
         (slow)
         (slow)
         computed]

Per uno stream che si percorre una volta sola non importa. Ma se lo si percorre due volte, o se
uno stream è definito a partire da sé stesso, il lavoro si moltiplica. Il rimedio è che una
promessa, mantenuta una volta, ricordi il risultato.

@esempio[(define (memo thunk)
           (let ([done? #f]
                 [value #f])
             (lambda ()
               (if done?
                   value
                   (begin (set! value (thunk))
                          (set! done? #t)
                          value)))))
         (set! computed 0)
         (define fast (memo slow))
         (fast)
         (fast)
         computed]

Qui c'è una cosa da guardare bene. @racket[memo] usa @racket[set!], due volte: è olio, non
affresco. Eppure chi sta fuori non può accorgersene. @racket[(fast)] risponde 42 la prima
volta, la seconda e la centesima; l'unica differenza è quanto ci mette. È un pentimento che
nessun raggio rivela. L'assegnamento fa danni quando lo si può @emph{osservare}; chiuso dentro
una barriera che lo nasconde del tutto, è soltanto un modo di risparmiare fatica.

Scheme offre tutto questo già fatto. Ha una forma speciale, @tt{delay}, che avvolge
un'espressione in una promessa con la memoria, e una procedura, @tt{force}, che la riscuote;
SICP vi costruisce sopra @tt{cons-stream}, che è il nostro @racket[cons] con la
@racket[lambda] sottintesa. Racket ha le promesse in una libreria e gli stream in un'altra. Noi
abbiamo scritto la @racket[lambda] a mano ogni volta, perché si vedesse che sotto non c'è
altro.

@section{Dove le due vie litigano}

Sarebbe bello tenere tutto: gli stream per l'eleganza, l'assegnamento per la comodità. Si può,
ma stanno male insieme. Ecco uno stream il cui gesto, di nascosto, conta.

@esempio[(define seen 0)
         (define noisy
           (stream-map (lambda (x) (set! seen (+ seen 1)) x)
                       (integers-from 0)))
         seen
         (take noisy 5)
         seen
         (take noisy 5)
         seen]

Uno, cinque, nove. Per prevedere questi numeri bisogna sapere che @racket[stream-map] calcola
subito il primo elemento e rimanda gli altri; che @racket[take] ne riscuote quattro; che senza
memoria la seconda passata li rifà. In altre parole bisogna conoscere, di ogni procedura,
@emph{quando} fa ciò che fa. Era esattamente ciò che volevamo non dover sapere.

In un mondo dove i calcoli avvengono quando capita, un effetto avviene quando capita. Per
questo i linguaggi che rimandano tutto, per principio, hanno finito per vietare gli effetti,
per principio: non per rigore, ma perché non c'era altro modo di capirci qualcosa.

@section[#:tag "stream-controluce"]{In controluce: chi decide quando}

Questo capitolo non ha aggiunto niente alla macchina. Ha usato una proprietà che c'era dal
capitolo 3: @bold{eval}, davanti a una @racket[lambda], non ne valuta il corpo. Tutti gli
stream stanno in quella riga.

Ma ha messo in luce una cosa che finora era rimasta sullo sfondo: @emph{chi decide quando un
calcolo avviene}. La regola di eval dice «si valutano tutte le parti, poi si applica»: subito,
tutte. Le eccezioni sono le forme speciali. @racket[if] valuta un ramo solo. @racket[lambda]
non valuta il corpo. @racket[quote] non valuta niente. Le forme speciali sono, né più né meno,
i punti in cui il linguaggio decide del tempo.

Per questo un @tt{cons-stream} che nasconda la @racket[lambda] non si può scrivere come
procedura: una procedura riceverebbe il resto dello stream già calcolato. È l'esercizio 4 del
primo capitolo, quello di @racket[new-if], che ritorna. Allora sembrava una pignoleria. Era la
prima apparizione di questo capitolo.

E si ricordi, sempre dal primo capitolo, l'altra strada che avevamo intravisto e lasciato:
l'@emph{ordine normale}, in cui gli argomenti non si valutano prima di applicare, ma soltanto
quando servono. Uno stream è l'ordine normale applicato a un argomento solo, il secondo di
@racket[cons], e ottenuto a mano. Viene da chiedersi che cosa succederebbe se fosse la macchina
a farlo, sempre, per tutti gli argomenti. Basterebbe cambiare una cosa in @bold{apply}: invece
di ricevere i valori degli argomenti, ricevere le promesse. Ogni lista sarebbe uno stream senza
che nessuno scriva una @racket[lambda], e @racket[new-if] funzionerebbe.

È ciò che faremo al capitolo 11, e sarà una modifica di poche righe. Per poterla fare bisogna
però avere la macchina fra le mani, e scritta da noi. Ne abbiamo ormai tutti i pezzi: il
@racket[map] sugli argomenti, lo scheletro di @racket[calc], i cartigli, il registro dei nomi.
Il prossimo capitolo li monta.

@section{Altrove}

@bold{Python} ha gli stream nel linguaggio, sotto il nome di generatori.

@verbatim{
def integers_from(n):
    while True:
        yield n
        n += 1

from itertools import islice
list(islice(integers_from(0), 10))     # [0, 1, ..., 9]
}

@tt{yield} consegna un elemento e mette la funzione in pausa finché non le si chiede il
successivo: è la nostra promessa, con una sintassi. C'è però una differenza che il capitolo 8
permette di dire con esattezza. Un generatore è un oggetto con uno stato: ogni elemento chiesto
lo consuma, e chi lo percorre una seconda volta lo trova vuoto. I nostri stream sono valori: si
possono percorrere quante volte si vuole, e due parti del programma possono tenerne lo stesso
senza disturbarsi. Il generatore è lo stream dipinto a olio.

@bold{La shell.} Le pipe di Unix, che al capitolo 5 somigliavano alle filiere di liste, in
realtà sono stream.

@verbatim{
yes | head -3
}

@tt{yes} scrive «y» all'infinito; @tt{head} ne legge tre righe e chiude; e tutto si ferma,
perché nessuno chiede più niente. Chi ha progettato le pipe aveva capito che il consumatore
deve poter comandare.

@bold{Haskell} è il linguaggio in cui tutto questo non è una tecnica ma la regola: ogni
argomento è una promessa, ogni lista è uno stream.

@verbatim{
take 10 [0..]                          -- [0,1,2,3,4,5,6,7,8,9]
primes = sieve [2..]
  where sieve (p:xs) = p : sieve [x | x <- xs, x `mod` p /= 0]
}

È il crivello di poco fa, senza una sola @racket[lambda] di servizio. Ed è, per la ragione
detta nel paragrafo sui litigi, un linguaggio senza assegnamento.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Senza provarlo: quante volte viene chiamato @racket[prime?] per calcolare
        @racket[(stream-ref primes 3)]? Poi lo si verifichi con il contatore.}

  @item{Si scriva @racket[add-streams], che dati due stream ne restituisce uno con le somme
        elemento per elemento. Poi si consideri questa definizione, in cui uno stream compare
        nella propria definizione:
        @racketblock[
          (define ones (cons 1 (lambda () ones)))]
        Che cos'è @racket[ones]? Usando @racket[ones] e @racket[add-streams], si definisca lo
        stream dei naturali senza @racket[integers-from].}

  @item{Si scriva @racket[partial-sums], che dato uno stream @italic{s} restituisce lo stream
        @italic{s}@subscript{0}, @italic{s}@subscript{0} + @italic{s}@subscript{1},
        @italic{s}@subscript{0} + @italic{s}@subscript{1} + @italic{s}@subscript{2}, … Lo si
        applichi alla serie di Leibniz del capitolo 3 e si guardi quanto lentamente si
        avvicina a π.}

  @item{La radice quadrata del primo capitolo procedeva per tentativi. Si scriva
        @racket[sqrt-stream], lo stream di tutti i tentativi successivi per la radice di
        @italic{x}, usando @racket[improve]. Poi @racket[stream-limit], che percorre uno stream
        finché due elementi consecutivi distano meno di una tolleranza, e restituisce il
        secondo. Che cosa si è separato, rispetto a @racket[sqrt-iter]?}

  @item{Si riscrivano @racket[stream-interval] e @racket[stream-map] in modo che le promesse
        abbiano memoria, usando @racket[memo]. Poi si rifaccia l'esperimento di
        @racket[noisy]: che numeri escono ora?}

  @item{Si spieghi con il modello ad ambienti perché @racket[cons-stream] non può essere una
        procedura. Che cosa succederebbe a
        @racket[(define (integers-from n) (cons-stream n (integers-from (+ n 1))))]?}

  @item{Chi conosce Python scriva un generatore dei naturali, ne prenda i primi cinque due
        volte di seguito dallo stesso oggetto, e confronti con
        @racket[(take naturals 5)] valutato due volte.}]

Gli esercizi 2, 3 e 4 vengono da SICP (3.53–3.55, 3.63–3.64).

@section[#:style 'unnumbered #:tag "fine-parte-3"]{Fine della terza parte}

Abbiamo fatto entrare il tempo due volte. La prima dalla porta dell'assegnamento, come cosa che
accade alla macchina; la seconda dalla finestra, come posizione in una sequenza. La prima via è
comoda e si paga in chiarezza. La seconda è chiara e chiede disciplina. Nessuno ha ancora
trovato il modo di avere tutte e due le cose senza residui, e buona parte della storia dei
linguaggi di programmazione è la storia dei tentativi.

Per tutto questo tempo le due regole, eval e apply, sono rimaste sullo sfondo, nominate in
fondo a ogni capitolo come si nomina un parente lontano. Le abbiamo eseguite con la matita,
viste in faccia al prompt, imitate in sette righe. È ora di scriverle.
