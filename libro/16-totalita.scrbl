#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "totalita"]{La totalità}

Una volta, per costruire una cupola, si alzava prima una grande armatura di legno, la centina;
ci si posavano sopra le pietre; e solo quando l'ultima chiudeva il cerchio la cupola si
reggeva, e il legno si poteva togliere. Fino a quel momento stava su perché qualcos'altro la
teneva.

Per Santa Maria del Fiore non si poteva. Il vuoto da coprire era largo più di quaranta metri,
a cinquanta da terra, e in tutta la Toscana non c'era legname per una centina così. Filippo
Brunelleschi propose di farne a meno. La cupola salì dal 1420 al 1436 un anello di mattoni
alla volta, con i mattoni disposti a spina di pesce in modo che ogni anello, appena chiuso, si
reggesse da solo. In qualunque giorno di quei sedici anni si fosse fermato il cantiere, ciò che
c'era sarebbe rimasto in piedi.

Una definizione ricorsiva è una costruzione che si appoggia a sé stessa. In questo capitolo
chiediamo ai nostri programmi quello che Brunelleschi chiese ai suoi muratori: appoggiarsi
soltanto a ciò che è già chiuso.

@section{Due ragioni, e una terza}

Il capitolo scorso ha lasciato due conti aperti.

Il primo è @racket[lie]: una procedura che chiama sé stessa senza mai finire, e che il
controllore accetta come dimostrazione che uno è uguale a due. Se i tipi sono proposizioni, un
programma che non finisce dimostra qualunque cosa.

Il secondo è il giudice. Da quando @racket[refl] calcola, per accettare un programma bisogna
eseguirne dei pezzi; e se un pezzo non finisce, non finisce il controllo.

Ce n'è un terzo, che riguarda dove stiamo andando. Fra poco i nostri programmi smetteranno
di agire: calcoleranno un @emph{piano}, cioè un dato che descrive ciò che andrà fatto, e quel
piano verrà letto, e su di esso si dimostreranno delle proprietà, prima che parta qualcosa. Perché questo
abbia senso, il calcolo del piano deve finire. Sempre, non quasi sempre.

Un linguaggio in cui ogni programma arriva a un valore si dice @emph{totale}.

@section{Non si può chiedere al giudice}

La prima idea è lasciare il linguaggio com'è e insegnare al controllore a riconoscere i
programmi che non finiscono. Sarebbe la soluzione migliore. Non esiste, e si sa dal 1936.

Supponiamo che qualcuno ci dia una procedura @racket[halts?], che riceve una procedura senza
argomenti e risponde, sempre e senza sbagliare, se chiamarla finirebbe. Allora possiamo
scrivere questa:

@racketblock[(define (contrary)
               (if (halts? contrary)
                   (forever 1)
                   'done))]

@racket[contrary] finisce? Se @racket[halts?] dice di sì, @racket[contrary] prende il primo
ramo e non finisce. Se dice di no, prende il secondo e finisce subito. Qualunque cosa risponda,
@racket[halts?] ha sbagliato; quindi nessuno può scriverla. È il teorema di Alan Turing, e
l'argomento è tutto qui: un programma che fa il contrario di ciò che il giudice prevede di
lui.

Non resta che lo scambio del capitolo 14, fatto in grande. Non potendo accettare
@emph{esattamente} i programmi che finiscono, si accettano soltanto quelli che finiscono
@emph{in modo evidente}, e si rifiutano gli altri, compresi alcuni che sarebbero finiti.

@section{Togliere}

Cominciamo dal modo più brutale di rendere evidente che un programma finisce: impedirgli di
nominarsi.

Nel nostro @racket[judge], una dichiarazione mette subito il nome nel contesto, e per questo
il corpo di una definizione può usare il nome che sta definendo. Separiamo le due cose. Le
dichiarazioni vanno in un registro a parte, e un nome entra nel contesto soltanto quando la
sua definizione è stata accettata. È l'esercizio 4 del capitolo scorso, e ripara anche l'altro
guaio che segnalava.

Il contesto vecchio, poi, contiene @racket[lie] e @racket[anything]. Lo buttiamo.

@esempio[(define t-ctx
           (extend-env '(+ - * / = < >)
                       (list '(-> (Num Num) Num) '(-> (Num Num) Num)
                             '(-> (Num Num) Num) '(-> (Num Num) Num)
                             '(-> (Num Num) Bool) '(-> (Num Num) Bool)
                             '(-> (Num Num) Bool))
                       '()))
         (define claims (extend-env '() '() '()))
         (define (judge form)
           (cond [(tagged? form 'claim)
                  (define-variable! (cadr form) (caddr form) claims)]
                 [(tagged? form 'define)
                  (define-variable! (cadr form)
                                    (check (caddr form)
                                           (lookup (cadr form) claims)
                                           t-ctx)
                                    t-ctx)]
                 [else (type-of form t-ctx)]))]

Nel ramo di @racket[define], l'espressione viene controllata in @racket[t-ctx], dove il suo
nome non c'è ancora. Riproviamo la dimostrazione di troppo.

@esempio[(run '(claim whatever (-> (A) B)))
         (eval:error (run '(define whatever
                             (lambda (x) (whatever x)))))]

Rifiutata: dentro il proprio corpo @racket[whatever] è un nome sconosciuto. La logica è
riparata.

C'è un altro modo di girare in tondo che non passa da un nome: una procedura applicata a sé
stessa, @racket[(x x)]. Senza tipi ci si costruisce un ciclo in una riga. Con i tipi non si
riesce nemmeno a cominciare.

@esempio[(run '(claim self (-> ((-> (A) A)) A)))
         (eval:error (run '(define self
                             (lambda (x) (x x)))))]

Per applicare @racket[x] a sé stessa, @racket[x] dovrebbe avere un tipo a freccia il cui
parametro è quella stessa freccia: un tipo che contiene sé stesso. I nostri tipi sono liste
finite, e non ce n'è uno.

Così ogni definizione può usare soltanto ciò che è stato definito prima di lei, e che è già
chiuso. In un linguaggio fatto in questo modo ogni programma finisce. Si dimostra, e non è una
dimostrazione breve; qui basti l'immagine della cupola.

Naturalmente abbiamo buttato via anche questo.

@esempio[(run '(claim factorial (-> (Num) Num)))
         (eval:error (run '(define factorial
                             (lambda (n)
                               (if (= n 1)
                                   1
                                   (* n (factorial (- n 1))))))))]

@section{Che cosa non andava nel fattoriale}

Prima di rimpiangerlo, lo si guardi bene. È la prima procedura ricorsiva del libro, sta al
capitolo 2, e da allora l'abbiamo chiamata con sei, con venti, con trenta. Mai con zero.

Con zero non finisce. Chiede il fattoriale di −1, poi di −2, e la domanda @racket[(= n 1)]
non diventa mai vera. Lo stesso con un numero e mezzo. Al capitolo 2 si diceva che la
definizione non è un circolo vizioso «perché ogni volta chiede il fattoriale di un numero più
piccolo, e a 1 si ferma». La prima metà è vera. La seconda è vera soltanto partendo da un
intero positivo, e questo il testo non lo dice da nessuna parte.

Un giudice che avesse accettato quel fattoriale avrebbe sbagliato. «Più piccolo» non basta:
si può scendere per sempre. Serve scendere verso un fondo, e che il fondo si veda.

@section{Restituire: una ripetizione che finisce}

Nei linguaggi di tutti i giorni i cicli sono di due specie. C'è quello che gira finché una
condizione resta vera, e quando smetterà lo sa soltanto lui. E c'è quello che gira un numero di
volte fissato prima di cominciare: per ogni @italic{k} da zero fin sotto @italic{n}. Il
secondo finisce sempre, qualunque cosa si faccia a ogni giro, purché ogni giro finisca.

Diamo al linguaggio questo secondo ciclo, come primitiva. @racket[repeat] riceve un numero
@italic{n}, un valore di partenza e un passo. Il passo riceve il numero del giro e il
risultato raggiunto fin lì, e restituisce il risultato nuovo.

@esempio[(define (repeat-from k n result step)
           (if (< k n)
               (repeat-from (+ k 1)
                            n
                            (m-apply step (list k result))
                            step)
               result))
         (define-variable! 'repeat
                           (lambda (n start step)
                             (repeat-from 0 n start step))
                           the-env)
         (define-variable! 'repeat
                           '(-> (Num Num (-> (Num Num) Num)) Num)
                           t-ctx)]

La scriviamo in Racket, fuori dal linguaggio, con una ricorsione che si vede finire:
@racket[k] sale di uno alla volta e @racket[n] sta fermo. Con @racket[n] negativo non fa
nessun giro, con due e mezzo ne fa tre. Non c'è un numero che la metta in difficoltà. E il
passo è una procedura del nostro linguaggio, che per ciò che si è detto finisce.

Ecco il fattoriale, di nuovo.

@esempio[(run '(define factorial
                 (lambda (n)
                   (repeat n 1 (lambda (k result) (* (+ k 1) result))))))
         (run '(factorial 5))
         (run '(factorial 20))
         (run '(factorial 0))
         (run '(factorial -3))]

Non nomina sé stesso, e risponde a tutto. Si noti che è il processo @emph{iterativo} del
capitolo 2, quello con il prodotto parziale e il contatore: @racket[repeat] ne ha preso lo
scheletro, e a noi ha lasciato da scrivere il passo.

E ora il giudice può calcolare tranquillo.

@esempio[(run '(claim sum-to (-> (Num) Num)))
         (run '(define sum-to
                 (lambda (n)
                   (repeat n 0 (lambda (k result) (+ (+ k 1) result))))))
         (run '(claim gauss (Equal (sum-to 100) 5050)))
         (run '(define gauss refl))]

@section{Come fa bottega}

Bottega è meno severo di così. Lascia che una definizione chiami sé stessa, a una condizione
che il controllore verifica sul testo: la chiamata deve ricevere un @emph{pezzo} di ciò che
la procedura ha ricevuto.

@racketblock[(claim doppio (→ Nat Nat))
             (define (doppio n)
               (match n
                 (zero     zero)
                 ((add1 k) (add1 (add1 (doppio k))))))]

Un naturale, in bottega, non è un numero di macchina: è un dato fatto con due costruttori,
come quelli con il cartiglio del capitolo 7. È @racket[zero], oppure @racket[(add1 k)] per un
altro naturale @racket[k]. @racket[match] lo smonta, e nel secondo caso @racket[k] è ciò che
stava dentro. La chiamata @racket[(doppio k)] riceve dunque qualcosa di strettamente più
piccolo, e il fondo è in vista: di @racket[add1] da togliere ce n'è un numero finito, e sotto
l'ultimo c'è @racket[zero]. Si chiama ricorsione @emph{strutturale}. È la stessa per cui, al
capitolo 14, il nostro controllore finiva sempre: scendeva nel testo.

Una chiamata che non scende è rifiutata, con queste parole: @tt{recursion is not structural}.
Il fattoriale del capitolo 2, che passa @racket[(- n 1)], non scende in questo senso: una
sottrazione non è un pezzo di @racket[n].

Qui sta anche la seconda cosa che «totale» vuol dire. @racket[match] deve avere un caso per
ogni costruttore, e se ne manca uno il programma è rifiutato. È l'avviso che al capitolo 12 si
era visto in Haskell, diventato un obbligo. Una procedura totale non solo finisce: risponde
per ogni argomento che il suo tipo ammette. Anche @racket[(/ 1 0)] era un buco di questo
genere, un caso scoperto e non un ciclo, e la cura è stata quella del capitolo scorso:
stringere il tipo finché il caso scoperto non si può più scrivere.

Il nostro @racket[repeat] e la ricorsione strutturale sui naturali sono la stessa cosa vista
da due lati: un valore per zero, e un passo da @racket[k] al successivo. Chi ha @racket[match]
e la ricorsione strutturale si scrive @racket[repeat] in quattro righe. È il primo esercizio
di molti libri sui tipi dipendenti, e lì si chiama eliminatore dei naturali.

@section{Il carburante}

Resta da dire dei programmi che non si sa se finiscono. Eccone uno famoso, scritto in Racket.

@esempio[(define (collatz-steps n)
           (cond [(= n 1) 0]
                 [(even? n) (+ 1 (collatz-steps (/ n 2)))]
                 [else (+ 1 (collatz-steps (+ (* 3 n) 1)))]))
         (collatz-steps 6)
         (collatz-steps 27)]

Se il numero è pari lo si dimezza, se è dispari lo si triplica e si aggiunge uno, finché si
arriva a 1. Partendo da 27 ci vogliono centoundici passi, e si sale oltre novemila prima di
scendere. Che si arrivi a 1 da @emph{qualunque} numero è una congettura del 1937, che nessuno
ha dimostrato. Nessun giudice può accettare questa procedura come totale, perché nessuno sa se
lo è.

In un linguaggio totale la si scrive dicendo la verità: quanti passi si è disposti a fare.

@esempio[(define-variable! 'even? even? the-env)
         (define-variable! 'even? '(-> (Num) Bool) t-ctx)
         (run '(claim collatz (-> (Num Num) Num)))
         (run '(define collatz
                 (lambda (n fuel)
                   (repeat fuel
                           n
                           (lambda (k m)
                             (if (= m 1)
                                 1
                                 (if (even? m)
                                     (/ m 2)
                                     (+ (* 3 m) 1))))))))
         (run '(collatz 27 50))
         (run '(collatz 27 200))]

Il secondo argomento è il carburante. Con duecento passi si arriva a 1. Con cinquanta il
calcolo si ferma dov'è, e lo dice restituendo un numero che non è 1. Risponde sempre; solo che
fra le risposte possibili ce n'è una che vuol dire «non ci sono ancora arrivato».

Non è un trucco per aggirare la regola. È la regola, presa sul serio: ciò che il programma non
può promettere esce dal buio e compare nel risultato, dove chi chiama è obbligato a farci i
conti.

@section{Che cosa si perde}

@bold{Alcuni programmi giusti.} Il fattoriale del capitolo 2, per chi lo chiama soltanto con
interi positivi, andava bene. Si riscrive, come si è visto, e quasi sempre riscriverlo
costringe a dire che cosa accade nei casi a cui non si era pensato.

@bold{L'interprete di sé stessi.} La pagina del capitolo 10 non si può scrivere in un
linguaggio totale, se il linguaggio interpretato permette di non finire: @racket[m-eval]
davanti a un ciclo girerebbe con lui. Più in generale, nessun linguaggio totale sa interpretare
sé stesso: le due mani di Escher non si disegnano più. Per questo la nostra macchina resta in
Racket, e anche quella di bottega: il giudice e il linguaggio sono totali, ciò che li esegue
no.

@bold{I programmi che non devono finire.} Un servizio che risponde alle richieste, una shell
che aspetta la prossima riga: finire, per loro, è un guasto. Qui la risposta è già nel
capitolo 13. Là avevamo una macchina che calcola finché può e, quando le serve qualcosa da
fuori, si ferma e restituisce una domanda; e intorno un ciclo, @racket[serve], che porta le
domande al mondo e riprende. Se ogni tratto fra una domanda e la successiva finisce, la
macchina è totale, e ciò che può non finire è soltanto il dialogo. Il ciclo sta fuori, in un
posto solo, scritto una volta.

@section[#:tag "totalita-controluce"]{In controluce: il «se» che cade}

Per tre capitoli il giudizio «@italic{e} ha tipo @italic{T}» si è portato dietro una
condizione detta a mezza voce: @emph{se} @italic{e} arriva a un valore. In un linguaggio
totale la condizione cade.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{}                               @bold{con la ricorsione generale}        @bold{in un linguaggio totale})
        (list "e ha tipo T vuol dire"               "se e ha un valore, è un T"              "e ha un valore, ed è un T")
        (list "un programma di tipo P, letto come prova" "non dimostra niente"               "dimostra P")
        (list "il giudice che calcola"              "può non finire"                         "finisce")
        (list "sostituire un'espressione col suo valore" "può cambiare il programma"         "non cambia niente")
        (list "si può scrivere"                     "tutto ciò che si calcola"               "ciò che finisce in modo evidente"))]

La quarta riga chiude un cerchio aperto al primo capitolo. Là valutare era sostituire, e la
sostituzione è caduta al capitolo 8, quando i nomi hanno cominciato a cambiare valore. In un
linguaggio totale e senza assegnamento torna, e più forte di prima: ogni espressione ha un
valore, quindi la si può sostituire con quello, dovunque e in qualunque momento, senza
chiedersi in che ordine la macchina farà le cose. È per questo che un giudice può calcolare
dentro i tipi senza disturbare nessuno.

@section{Altrove}

Non poter scrivere un ciclo infinito sembra una stranezza da logici. Invece capita di
usare linguaggi totali tutti i giorni, e li si sceglie proprio per questo.

@bold{Le interrogazioni di una base di dati.} Una @tt{SELECT} di SQL, senza le estensioni
ricorsive, finisce sempre. È ciò che permette alla base di dati di guardare l'interrogazione
prima di eseguirla, stimarne il costo e scegliere in che ordine fare le cose.

@bold{I programmi caricati nel nucleo di Linux.} Con eBPF si può far eseguire del codice
proprio dentro il sistema operativo, dove un ciclo infinito fermerebbe la macchina. Prima di
caricarlo un verificatore lo legge, e rifiuta ogni programma di cui non riesce a vedere la
fine. È un giudice del genere di questo capitolo, messo a guardia del posto più delicato che
ci sia.

@bold{I linguaggi di configurazione.} Starlark, con cui si descrivono le costruzioni di
Bazel, è un Python a cui sono stati tolti la ricorsione e il @tt{while}. Dhall e CUE sono
totali per scelta dichiarata. La ragione è sempre la stessa: una configurazione viene letta da
strumenti che non possono permettersi di aspettare.

@bold{I linguaggi per dimostrare.} Agda, Lean e Rocq controllano che ogni ricorsione scenda, e
quando non lo vedono da soli chiedono a chi scrive una dimostrazione che scende. Lean permette
di marcare una definizione come parziale: si può eseguire, ma dentro una dimostrazione non
vale.

Nel 2004 David Turner, che aveva progettato alcuni dei linguaggi da cui discende Haskell,
scrisse un articolo per sostenere che la totalità dovrebbe essere la regola e non
l'eccezione. I programmi che hanno davvero bisogno di non finire, diceva, sono pochissimi, e
sono fatti come il nostro @racket[serve].

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva con @racket[repeat] l'elevamento a potenza, e si dimostri con @racket[refl]
        che due alla decima fa 1024.}

  @item{Si provi a definire @racket[repeat] dentro il linguaggio, con @racket[claim] e
        @racket[define], invece che in Racket. In quale punto il giudice si oppone?}

  @item{Si chiami il fattoriale del capitolo 2, in Racket, con una frazione. Poi si dica
        quale tipo, fra quelli del capitolo scorso, renderebbe quel fattoriale accettabile, e
        che cosa dovrebbe saper vedere il giudice per accettarlo.}

  @item{Si scriva una procedura che cerca il più piccolo numero, sotto un limite dato, il cui
        quadrato supera mille. Che cosa restituisce se sotto il limite non ce n'è nessuno?}

  @item{@racket[collatz] restituisce un numero, e chi chiama deve ricordarsi che 1 vuol dire
        «arrivato». Con le coppie dell'esercizio 4 del capitolo 14, si faccia in modo che
        restituisca anche quanti passi ha fatto.}

  @item{Il tipo di @racket[repeat] obbliga il risultato a essere un numero. Si scriva il tipo
        che dovrebbe avere per restituire una cosa qualunque, purché la stessa a ogni giro.
        Che cosa manca ai nostri tipi per dirlo?}

  @item{Più difficile: la successione di Fibonacci con @racket[repeat]. A ogni giro servono
        gli ultimi due numeri, e il risultato ne porta uno solo. (È un altro modo di arrivare
        all'esercizio precedente.)}

  @item{Gli stream del capitolo 9 non finiscono mai, eppure non ci hanno mai dato fastidio. Si
        dica che cosa, di uno stream, finisce sempre. È la stessa distinzione che c'è fra la
        macchina del capitolo 13 e @racket[serve].}

  @item{Si rilegga l'argomento su @racket[halts?]. Perché non funziona contro il giudice di
        questo capitolo? Che cosa risponde il nostro giudice a proposito di
        @racket[contrary]?}]

@racket[repeat] è, ridotto ai numeri, il @tt{rec-Nat} di @italic{The Little Typer}. L'articolo
di Turner è @italic{Total Functional Programming}.

@section[#:style 'unnumbered #:tag "fine-parte-6"]{Fine della sesta parte}

Abbiamo messo un giudice davanti alla macchina, gli abbiamo insegnato a leggere i tipi come
proposizioni, e abbiamo tolto al linguaggio ciò che rendeva vane le sue sentenze. Quello che
resta è piccolo: un linguaggio in cui ogni programma finisce, risponde a ogni caso, e ha il
tipo che dichiara.

È anche un linguaggio che non sa fare niente. Non legge un file, non lancia un processo, non
aspetta una risposta: calcola valori, e basta. Tutto ciò che al capitolo 8 avevamo fatto
entrare con l'assegnamento è rimasto fuori dalla porta.

Lo si fa rientrare senza riaprirla. Un programma che non può agire può sempre calcolare la
@emph{descrizione} di un'azione, e consegnarla a qualcuno che agisca al suo posto. Abbiamo già
visto che forma ha: una domanda, e il resto del calcolo.
