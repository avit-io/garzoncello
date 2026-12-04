#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "induzione"]{L'induzione}

Cennino Cennini apre il suo libro dicendo chi è, e lo dice in un modo solo: nominando il
maestro. Ha imparato l'arte in dodici anni da Agnolo Gaddi. Agnolo l'aveva imparata da Taddeo,
suo padre. Taddeo era stato tenuto a battesimo da Giotto, e ne era stato discepolo per
ventiquattro anni. E Giotto, aggiunge Cennino, è colui che mutò l'arte del dipingere di greco
in latino.

Cennino non sostiene di aver visto dipingere Giotto: era morto da decenni. Sostiene due cose
più piccole. Che Giotto aveva l'arte, e che in quelle botteghe chi stava accanto a un maestro
per abbastanza anni la riceveva. Da queste due segue che l'aveva Taddeo, poi Agnolo, poi lui; e
sarebbe seguito per il centesimo della fila come per il terzo, senza che nessuno dovesse
andare a controllare uno per uno.

Un primo, e un passo che porta da ciascuno al successivo. È il modo di dimostrare una cosa
per tutti, e in questo capitolo lo diamo al giudice.

@section{Che cosa è rimasto in sospeso}

Al capitolo 15 avevamo scritto una proposizione vera e non eravamo riusciti a dimostrarla:
sommare zero a un numero lo lascia com'è, per ogni numero. @racket[refl] calcolava i due lati
con @racket[m-eval], e @racket[m-eval] davanti a un nome senza valore si ferma con un errore.

Servono due cose, e sono le due strade dette allora. Un calcolo che davanti a un'incognita non
si arrende, e va avanti fin dove può. E un modo di dimostrare per tutti i numeri avendo
ragionato su due casi soltanto.

Per tutte e due occorre sapere di che cosa è fatto un numero. Finora i numeri erano quelli di
Racket, e ce li siamo trovati pronti. Qui ce li costruiamo, come al capitolo 4 ci eravamo
costruiti le coppie.

@section{Un numero è un dato}

Un naturale è @racket[zero], oppure il successore di un altro naturale: @racket[(add1 k)]. Non
c'è altro. Tre è il successore del successore del successore di zero.

@esempio[(define (nat n)
           (if (= n 0)
               'zero
               (list 'add1 (nat (- n 1)))))
         (nat 3)]

Sono liste con il cartiglio, come le figure del capitolo 7, e le specie sono due. Scrivere i
numeri così è scomodo, e @racket[nat] serve a non farlo a mano. Ma ha un pregio che le cifre
non hanno: di un numero scritto in questo modo si vede come è stato fatto, e chi deve
ragionare su @emph{tutti} i numeri ha due casi da guardare.

La somma si definisce guardando il primo addendo. Zero più @italic{b} è @italic{b}. Il
successore di @italic{k}, più @italic{b}, è il successore di @italic{k} più @italic{b}.

Scriviamo la procedura che calcola. Le espressioni sono dati, come al capitolo 6:
@racket[zero], @racket[(add1 e)], @racket[(plus a b)], e i nomi. La chiamiamo @racket[norm],
perché porta un'espressione alla sua forma più semplice.

@esempio[(define (norm e)
           (cond [(tagged? e 'add1)
                  (list 'add1 (norm (cadr e)))]
                 [(tagged? e 'plus)
                  (norm-plus (norm (cadr e)) (norm (caddr e)))]
                 [else e]))
         (define (norm-plus a b)
           (cond [(eq? a 'zero) b]
                 [(tagged? a 'add1)
                  (list 'add1 (norm-plus (cadr a) b))]
                 [else (list 'plus a b)]))]

@esempio[(norm (list 'plus (nat 2) (nat 1)))]

Due più uno fa tre. Fin qui è una macchina come le altre, più piccola. La differenza sta
nelle due righe con @racket[else].

@section{Calcolare con un'incognita}

La prima dice che un nome resta com'è: non c'è un ambiente dove cercarlo, e nessuno se ne
lamenta. Un nome è un numero che non si conosce. La seconda dice che cosa fare quando il primo
addendo non è né zero né un successore: si lascia la somma dov'è, scritta.

@esempio[(norm '(plus zero n))
         (norm (list 'plus (nat 2) 'n))
         (norm '(plus n zero))]

Le tre risposte vanno lette piano, perché contengono tutto il capitolo.

Zero più @italic{n} fa @italic{n}, e la macchina lo sa senza sapere chi è @italic{n}: è la
prima riga della definizione. Due più @italic{n} è il successore del successore di
@italic{n}: i due @racket[add1] sono stati tolti dal primo addendo e messi fuori, e poi la
macchina si è fermata, perché ciò che resta è @italic{n} e di lui non sa niente.

@italic{n} più zero resta @italic{n} più zero. La somma guarda il primo addendo, il primo
addendo è un'incognita, e non c'è una riga della definizione che si possa applicare. Il
calcolo è @emph{bloccato}.

Ora il giudice. Una dimostrazione di un'uguaglianza, per cominciare, è @racket[refl], e vale
quando i due lati, calcolati, sono la stessa espressione.

@esempio[(define (prove proof goal hyps)
           (let ([a (norm (cadr goal))]
                 [b (norm (caddr goal))])
             (cond [(eq? proof 'refl)
                    (if (equal? a b)
                        #t
                        (error "refl: non sono la stessa cosa:" a b))]
                   [else (error "non è una dimostrazione:" proof)])))
         (define (theorem goal proof)
           (prove proof goal '()))]

@esempio[(theorem '(Equal (plus zero n) n) 'refl)
         (eval:error (theorem '(Equal (plus n zero) n) 'refl))]

La prima è una proposizione su tutti i numeri, dimostrata calcolando. Al capitolo 15 non
sarebbe passata. La seconda è altrettanto vera, e non passa.

Che due proposizioni così simili abbiano una sorte così diversa è un fatto con cui chi usa
questi linguaggi impara a convivere. Ci sono due uguaglianze. Una il giudice la vede da sé,
calcolando, e dipende da come le definizioni sono scritte: se la somma guardasse il secondo
addendo, le due sorti si scambierebbero. L'altra è l'uguaglianza che si dimostra. @racket[refl]
porta dalla prima alla seconda, e per ciò che la prima non vede serve altro.

@section{Un primo, e un passo}

Di @italic{n} il giudice non sa chi è, ma sa di che cosa è fatto: è @racket[zero], oppure è
@racket[(add1 k)] per qualche @italic{k}. Proviamo a mettere nell'enunciato l'uno e l'altro, e
guardiamo che cosa fa il calcolo.

@esempio[(norm '(plus zero zero))
         (norm '(plus (add1 k) zero))]

Con zero si sblocca del tutto, e l'uguaglianza con zero è evidente. Con @racket[(add1 k)] si
sblocca di un passo: il successore esce, e dentro resta @italic{k} più zero. Bisogna
dimostrare che @racket[(add1 (plus k zero))] è uguale ad @racket[(add1 k)].

Dentro quei due @racket[add1] c'è la proposizione di partenza, con @italic{k} al posto di
@italic{n}. Se la sapessimo già per @italic{k}, avremmo finito: due cose uguali restano uguali
quando a tutte e due si mette davanti un successore.

L'induzione è il permesso di saperla già per @italic{k}. Diamo al giudice tre forme nuove.

@itemlist[
  @item{@racket[(induction n base k ih step)] dimostra una proposizione ragionando su
        @racket[n]. @racket[base] deve dimostrarla con @racket[zero] al posto di @racket[n].
        @racket[step] deve dimostrarla con @racket[(add1 k)], e mentre lo fa può usare, sotto
        il nome @racket[ih], la proposizione con @racket[k].}
  @item{Un nome è un'ipotesi: vale se dice ciò che c'è da dimostrare.}
  @item{@racket[(cong p)] dimostra che due successori sono uguali, se @racket[p] dimostra
        che è uguale ciò che sta dentro.}]

Per mettere un'espressione al posto di un nome c'è @racket[subst], dal capitolo 15. Le ipotesi
stanno in una lista di coppie, nome e proposizione.

@esempio[(define (hypothesis name hyps)
           (cond [(null? hyps) (error "nessuna ipotesi con questo nome:" name)]
                 [(eq? (car (car hyps)) name) (cdr (car hyps))]
                 [else (hypothesis name (cdr hyps))]))
         (define (prove proof goal hyps)
           (let ([a (norm (cadr goal))]
                 [b (norm (caddr goal))])
             (cond [(eq? proof 'refl)
                    (if (equal? a b)
                        #t
                        (error "refl: non sono la stessa cosa:" a b))]
                   [(symbol? proof)
                    (let ([h (hypothesis proof hyps)])
                      (if (and (equal? (norm (cadr h)) a)
                               (equal? (norm (caddr h)) b))
                          #t
                          (error "l'ipotesi dice un'altra cosa:" h)))]
                   [(tagged? proof 'cong)
                    (if (and (tagged? a 'add1) (tagged? b 'add1))
                        (prove (cadr proof)
                               (list 'Equal (cadr a) (cadr b))
                               hyps)
                        (error "cong: non sono due successori:" a b))]
                   [(tagged? proof 'induction)
                    (let ([n (list-ref proof 1)]
                          [base (list-ref proof 2)]
                          [k (list-ref proof 3)]
                          [ih (list-ref proof 4)]
                          [step (list-ref proof 5)])
                      (and (prove base (subst goal n 'zero) hyps)
                           (prove step
                                  (subst goal n (list 'add1 k))
                                  (cons (cons ih (subst goal n k)) hyps))))]
                   [else (error "non è una dimostrazione:" proof)])))]

Il ramo dell'induzione è corto, e fa tre sostituzioni nello stesso enunciato: con
@racket[zero] per la base, con @racket[(add1 k)] per il passo, con @racket[k] per l'ipotesi
che il passo riceve.

@esempio[(theorem '(Equal (plus n zero) n)
                  '(induction n refl k ih (cong ih)))]

Dimostrata, per ogni @italic{n}. È la proposizione che al capitolo 15 avevamo lasciato lì.

Un giudice si misura da ciò che rifiuta. Ecco due dimostrazioni sbagliate della stessa cosa:
una che nel passo spera di cavarsela calcolando, una che usa l'ipotesi senza metterci davanti
il successore.

@esempio[(eval:error (theorem '(Equal (plus n zero) n)
                              '(induction n refl k ih refl)))
         (eval:error (theorem '(Equal (plus n zero) n)
                              '(induction n refl k ih ih)))]

Il primo messaggio mostra il punto esatto in cui il calcolo si blocca. Il secondo dice che
l'ipotesi parla di @italic{k}, e ciò che c'era da dimostrare parlava del suo successore.

@section{Su che cosa ragionare}

Una seconda proposizione, con due incognite: @italic{n} più il successore di @italic{m} è il
successore di @italic{n} più @italic{m}. La definizione della somma dice questo del primo
addendo; del secondo no, e va dimostrato.

@esempio[(theorem '(Equal (plus n (add1 m)) (add1 (plus n m)))
                  '(induction n refl k ih (cong ih)))]

La dimostrazione è la stessa di prima, lettera per lettera, e non è un caso: la somma scende
nel primo addendo, e la dimostrazione scende con lei. Chi prova a ragionare sull'altro si
ferma alla base.

@esempio[(eval:error (theorem '(Equal (plus n (add1 m)) (add1 (plus n m)))
                              '(induction m refl k ih (cong ih))))]

Mettere zero al posto di @italic{m} non sblocca niente, perché la somma non guarda lì. È la
regola pratica di chi dimostra con questi strumenti, e vale ben oltre la somma: si ragiona
sull'argomento che la definizione smonta.

@section{La dimostrazione è un programma}

Al capitolo 15 si era detto che una proposizione universale è una freccia con il nome: una
procedura che, dato un numero, restituisce la prova per quel numero. Se è così, la nostra
dimostrazione per induzione si deve poter @emph{chiamare}. Lo si fa in poche righe: la prova
per zero è la base, e la prova per il successore di @italic{k} è il passo, con la prova per
@italic{k} messa al posto dell'ipotesi.

@esempio[(define (proof-for proof number)
           (let ([base (list-ref proof 2)]
                 [ih (list-ref proof 4)]
                 [step (list-ref proof 5)])
             (if (= number 0)
                 base
                 (subst step ih (proof-for proof (- number 1))))))
         (define plus-zero '(induction n refl k ih (cong ih)))
         (proof-for plus-zero 0)
         (proof-for plus-zero 3)]

La prova per tre è fatta di tre @racket[cong] intorno a un @racket[refl], senza induzione e
senza ipotesi. Il giudice la accetta per ciò che è.

@esempio[(theorem (list 'Equal (list 'plus (nat 3) 'zero) (nat 3))
                  (proof-for plus-zero 3))]

Si guardi @racket[proof-for]: un valore per zero, e un passo che dal risultato per
@italic{k} dà quello per il successivo. È @racket[repeat], la ripetizione che al capitolo 16
avevamo restituito al linguaggio dopo avergli tolto la ricorsione. Lì il risultato era un
numero. Qui è una prova, e di una proposizione diversa a ogni giro: la prova per tre non è la
prova per due. È la sola differenza, e basta a farne un'altra cosa.

Per questo l'induzione non riapre la falla del capitolo 15. Là @racket[lie] dimostrava che uno
è uguale a due chiamando sé stessa senza mai scendere. Qui l'ipotesi è concessa soltanto per
@italic{k} mentre si dimostra per @racket[(add1 k)], cioè per un pezzo di ciò su cui si
ragiona. Si scende, e il fondo è in vista. La condizione che rende totale un programma è la
stessa che rende onesta una dimostrazione.

@section{A bottega}

Ecco di nuovo la pagina che al capitolo 15 si era potuta soltanto guardare.

@racketblock[(claim +-zero (Π ((n Nat)) (≡ (+ n 0) n)))
             (define (+-zero n)
               (match n
                 (zero     refl)
                 ((add1 k) (cong add1 (+-zero k)))))]

Adesso si riconosce ogni parola. I due casi di @racket[match] sono la base e il passo.
@racket[cong add1] è il nostro @racket[cong], che qui dice anche quale procedura mette davanti
ai due lati. E dove noi scrivevamo @racket[ih] c'è @racket[(+-zero k)]: l'ipotesi non ha un
nome speciale, perché è la dimostrazione stessa chiamata su @racket[k]. In bottega non c'è una
forma apposta per l'induzione. C'è la ricorsione, e il giudice controlla che scenda, come al
capitolo 16.

La forma apposta, chi la vuole, se la scrive, e il suo tipo merita di essere letto riga per
riga.

@racketblock[(claim ind-Nat (Π ((n Nat) (mot (→ Nat Type)))
                              (→ (mot zero)
                                 (Π ((k Nat)) (→ (mot k) (mot (add1 k))))
                                 (mot n))))
             (define (ind-Nat n mot base passo)
               (match n
                 (zero base)
                 ((add1 k) (passo k (ind-Nat k mot base passo)))))]

@racket[mot] è ciò che si vuole dimostrare, scritto come una procedura che per ogni numero dà
un tipo: è il nostro enunciato, con il buco dove va @italic{n}, e le tre sostituzioni di
@racket[prove] sono qui tre applicazioni. Servono una prova di @racket[(mot zero)] e un passo
che per ogni @italic{k} porta da @racket[(mot k)] a @racket[(mot (add1 k))]; se ne ricava
@racket[(mot n)]. Il corpo è @racket[proof-for]. Questo tipo è il principio di induzione, e
questa procedura ne è la dimostrazione.

Un'ultima cosa va detta sulla riga che dichiara i numeri. In bottega @racket[Nat] non è dato
dal linguaggio: sta nella libreria, dichiarato con @racket[data] come le figure del capitolo
7, con i suoi due costruttori. Lo stesso vale per l'uguaglianza, che ha un costruttore solo,
@racket[refl]. E con la stessa parola si dichiarano tipi che dipendono da valori:

@racketblock[(data Vec : (→ Type Nat Type)
               (vnil  : (Vec A zero))
               (vcons : (→ A (Vec A n) (Vec A (add1 n)))))]

Un @racket[(Vec String 3)] è una lista di tre testi, e la lunghezza sta nel tipo: chiedere il
primo elemento di una lista vuota è un programma che non si riesce a scrivere, come la
divisione per zero del capitolo 15. Su un tipo così si ragiona allo stesso modo che sui
numeri: un caso per costruttore, e nel caso che contiene un pezzo più piccolo la chiamata
ricorsiva è l'ipotesi.

@section[#:tag "induzione-controluce"]{In controluce: la stessa forma, quattro volte}

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{}                   @bold{per zero}            @bold{per il successore di k}                @bold{che cosa esce})
        (list "il processo del capitolo 2" "il caso che si ferma"  "la chiamata su un numero più piccolo"       "un valore")
        (list @racket[repeat]           "il valore di partenza"    "il passo, dal risultato fin lì"             "un valore, di un tipo solo")
        (list "l'induzione"             "la base"                  "il passo, dall'ipotesi"                     "una prova, diversa per ogni numero")
        (list "il dato"                 @racket[zero]              @racket[(add1 k)]                            "il numero stesso"))]

L'ultima riga spiega le altre. Un naturale si fa in due modi, e ogni cosa che si voglia dire
di tutti i naturali va detta per quei due. Chi dichiara un tipo di dati elencandone i
costruttori dichiara, insieme, come si ricorre su di lui e come si dimostra su di lui. Al
capitolo 7 mettevamo i cartigli per sapere a quale procedura mandare un dato. Erano già
questo: l'elenco dei casi a cui chiunque deve rispondere.

Ed è il percorso del libro, guardato dalla fine. Al primo capitolo valutare era sostituire. Al
sesto il programma è diventato un dato, e al decimo qualcuno lo ha letto e lo ha eseguito. Al
quattordicesimo qualcuno lo ha letto e lo ha giudicato. Qui sostituire, calcolare e giudicare
sono lo stesso gesto: il giudice calcola dentro i tipi, anche dove non conosce i valori, e
accetta come dimostrazione un programma che scende nella struttura di un dato.

@section{Altrove}

@bold{L'aritmetica.} Che un numero sia zero o il successore di un altro, e che l'induzione sia
il modo di ragionare su tutti, lo scrisse Giuseppe Peano nel 1889, in un libretto in latino di
poche pagine. Che dichiarare i casi di un tipo dia insieme la ricorsione e l'induzione è
l'idea di Per Martin-Löf, negli anni Settanta, e la teoria dei tipi che porta il suo nome è
quella di questi ultimi capitoli.

@bold{Gli assistenti alla dimostrazione.} Rocq, che per trent'anni si è chiamato Coq, Lean,
Agda, Idris: sono linguaggi fatti così, e più grandi. In Lean si sta riscrivendo una parte
larga della matematica che si insegna all'università, un teorema alla volta, ciascuno
controllato da un giudice. Con Rocq è stato scritto e dimostrato corretto un compilatore del
C. Quando si dice che un programma è stato @emph{verificato}, di solito vuol dire questo.

@bold{Le prove a campione.} Nei linguaggi di tutti i giorni la cosa più vicina sono le prove
per proprietà: si dichiara che sommare zero non cambia un numero, e una libreria lo controlla
su qualche centinaio di numeri presi a caso. Trova molti errori e costa poco. Ma è Cennino che
va a interrogare cento pittori: della fila intera non sa niente.

@bold{I tipi di tutti i giorni.} Senza arrivare fin qui, molto di questo è già passato nei
linguaggi comuni. L'obbligo di rispondere a ogni caso è in Rust, in Swift, in Kotlin. I tipi
che dicono «un valore oppure niente» hanno tolto di mezzo una famiglia intera di errori.
Ciascuno di questi è un pezzo dei capitoli dal 14 in poi, preso da solo.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si chieda a @racket[norm] quanto fa @racket[(plus (plus n zero) zero)], e si dimostri
        che è uguale a @racket[n]. Basta la dimostrazione che c'è già?}

  @item{Si aggiunga a @racket[norm] il doppio, @racket[(double a)]: il doppio di zero è zero,
        il doppio del successore di @italic{k} è il successore del successore del doppio di
        @italic{k}. Si dimostri che il doppio di @italic{n} è @italic{n} più @italic{n}. Servirà
        una proposizione già dimostrata in questo capitolo, e un modo di usarla: lo si veda
        all'esercizio 4.}

  @item{L'associatività: @racket[(plus (plus a b) c)] è uguale a
        @racket[(plus a (plus b c))]. Su quale delle tre incognite si ragiona? La si trovi
        prima di provare.}

  @item{Al giudice mancano tre mosse: @racket[(sym p)], che gira un'uguaglianza;
        @racket[(trans p q)], che ne mette in fila due; e un modo di usare una proposizione
        già dimostrata mettendo delle espressioni al posto delle sue incognite. Le si
        aggiunga. @racket[trans] obbliga a una scelta: da dove viene l'espressione di mezzo?}

  @item{Più difficile: con le mosse dell'esercizio 4, si dimostri che la somma è commutativa.
        Servono tutte e due le proposizioni di questo capitolo, ed è il motivo per cui le
        abbiamo dimostrate.}

  @item{@racket[prove] non controlla che il nome scelto per @italic{k} sia nuovo, né che
        @italic{n} non compaia in un'ipotesi già presa, come può accadere con un'induzione
        dentro un'altra. Si dica perché le due cose contano, e le si controlli.}

  @item{Si dichiarino le liste allo stesso modo dei numeri, vuota oppure un elemento davanti
        a una lista, e si scriva @racket[append] dentro @racket[norm]. Che forma ha
        l'induzione su una lista? Si dimostri che accodare la lista vuota non cambia niente:
        è @racket[plus-zero], con un altro nome.}

  @item{Si scriva @racket[proof-for] usando la @racket[repeat-from] del capitolo 16. Poi si
        scriva, in Racket, la @racket[ind-Nat] di bottega senza il motivo, e la si confronti
        con tutte e due.}]

L'eliminatore dei naturali e il nome «motivo» vengono da @italic{The Little Typer}, di
Friedman e Christiansen. Le due uguaglianze sono di Martin-Löf.

@section[#:style 'unnumbered #:tag "congedo"]{Congedo}

Il libro finisce davanti a una porta. Bottega è un linguaggio totale con tipi dipendenti,
scritto in Racket: un file comincia con @tt{#lang bottega}, e ciò che contiene viene giudicato
mentre lo si compila, con le regole di questi ultimi capitoli. Ha un libro suo, nove capitoli
che sono nove programmi, nella cartella @tt{book} del
@hyperlink["https://github.com/avit-io/bottega"]{repository}. Comincia da dove qui si è
arrivati: che cosa vuol dire un tipo, come si usa un valore, la ricorsione e la totalità, i
tipi che dipendono da valori, l'uguaglianza, l'esistenza, l'oppure e il nulla, le prove come
programmi.

Chi lo apre troverà cose che qui non ci sono, e una in particolare: i nostri giudici stanno in
una pagina perché ne lasciano fuori molto. Il nostro @racket[norm] conosce una procedura sola,
il nostro @racket[prove] un tipo solo. Un giudice vero deve calcolare con le incognite dentro
qualunque programma, comprese le procedure, e confrontare tipi che contengono altri tipi. Non
è un'altra idea. È questa, portata fino in fondo, ed è un buon lavoro per chi ha finito un
apprendistato.

Il garzoncello di Cennino, dopo gli anni passati a macinare, non riceveva un diploma. Un
giorno gli davano una parete. Chi è arrivato qui ha macinato le espressioni e gli ambienti, ha
costruito una macchina, l'ha aperta, le ha messo davanti un giudice e ha visto il giudice
ragionare. Sa di che cosa sono fatti i colori.
