#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "codice"]{Il codice è dato}

Firenze ha un duomo. «Firenze» ha sette lettere. Le due frasi parlano di cose diverse, e chi
legge non le confonde mai: la prima usa una parola per indicare una città, la seconda mette la
parola fra virgolette e parla di lei. Togliendo le virgolette alla seconda si otterrebbe una
sciocchezza, una città di sette lettere.

Le virgolette sono un segno piccolo con un effetto enorme: fermano lo sguardo sulla parola,
prima che corra alla cosa. Nella lingua di tutti i giorni le usiamo senza pensarci. In questo
capitolo le diamo a Racket, sotto forma di un apostrofo, e ne viene la proprietà per cui Lisp è
Lisp. È un capitolo breve nelle idee e lungo nelle conseguenze; il titolo le dice già tutte.

@section{Usare e nominare}

Finora ogni nome che abbiamo scritto è stato @emph{usato}: Racket lo ha letto, ha cercato il suo
valore e ha proseguito con quello.

@esempio[(define a 1)
         (define b 2)
         (list a b)]

L'apostrofo dice: questo non valutarlo, dammi il nome stesso.

@esempio[(list 'a 'b)
         (list 'a b)
         'a]

Il valore di @racket['a] non è 1. È @racket[a], il nome, preso come oggetto. Un nome preso come
oggetto si chiama @emph{simbolo}, ed è un genere di valore che non avevamo: né un numero, né un
testo, né una procedura.

L'apostrofo è un'abbreviazione. La forma per esteso è @tt{(quote a)}, con la parentesi e
l'operazione in testa come ogni altra; @tt{'a} è lo stesso, scritto in fretta. Racket, quando
legge un apostrofo, lo sostituisce con la forma lunga prima ancora di cominciare a valutare.

@tt{quote} è una forma speciale, e fra tutte ha la regola più semplice: @emph{non valutare
ciò che segue; restituiscilo com'è}. Deve essere speciale per la solita ragione: una procedura
valuterebbe l'argomento prima di cominciare, e sarebbe già troppo tardi.

@section{Simboli}

Di un simbolo si può chiedere poco: se è un simbolo, e se è lo stesso di un altro.

@esempio[(symbol? 'apple)
         (symbol? 42)
         (eq? 'apple 'apple)
         (eq? 'apple 'pear)]

Sembra niente, ed è quanto basta. Un simbolo non serve per le sue lettere, come un testo; serve
perché lo si riconosce, come un'etichetta su un barattolo. Con @racket[eq?] si può cercare
un'etichetta in una lista:

@esempio[(define (memq item items)
           (cond [(null? items) #f]
                 [(eq? item (car items)) items]
                 [else (memq item (cdr items))]))
         (memq 'apple (list 'pear 'banana 'apple 'cherry))
         (memq 'plum (list 'pear 'banana 'apple 'cherry))]

Quando lo trova, @racket[memq] restituisce la lista da quel punto in poi; altrimenti il falso.

@section{Liste fra virgolette}

L'apostrofo si può mettere davanti a una parentesi intera, e allora ferma tutto ciò che c'è
dentro.

@esempio['(pear banana apple cherry)
         '(1 2 3)
         (car '(pear banana apple cherry))
         '((a b) c)
         '()
         (null? '())]

@racket['(1 2 3)] è la stessa lista che dà @racket[(list 1 2 3)], scritta con meno fatica. E
@racket['()] è la lista vuota: quel @racket[null] che usavamo al capitolo scorso non era che un
nome per lei.

Ora si può anche sciogliere un piccolo debito. Al capitolo 4 si era detto che Racket, al suo
prompt, antepone un apostrofo alle coppie e alle liste, e che qui gli avevamo chiesto di non
farlo. La ragione adesso si capisce: Racket ama rispondere scrivendo un valore nel modo in cui
lo si potrebbe ribattere, e una lista, per ribatterla senza che venga valutata, vuole
l'apostrofo. In queste pagine continuiamo a vederla nuda, come la scrive Scheme.

@section{Il passo}

Tutto è pronto, e il passo è uno solo. Si metta l'apostrofo davanti a una cosa che finora
avevamo sempre lasciato correre.

@esempio[(+ 2 3)
         '(+ 2 3)]

La prima è una somma, e vale 5. La seconda è una lista di tre elementi: un simbolo e due numeri.

@esempio[(define recipe '(+ 2 3))
         (length recipe)
         (car recipe)
         (cdr recipe)
         (symbol? (car recipe))]

Abbiamo in mano un programma, fermo. Non è un testo da decifrare lettera per lettera: è una
lista, e sulle liste sappiamo fare tutto. La possiamo smontare con @racket[car] e @racket[cdr],
come si è appena visto. La possiamo misurare, percorrere, trasformare con @racket[map]. E ne
possiamo costruire di nuove:

@esempio[(list '* 5 recipe)
         (cons '- (cdr recipe))
         (map (lambda (n) (list '* n n)) '(1 2 3))]

Sono programmi, scritti da un programma. Nessuno li ha battuti alla tastiera.

Lo si era annunciato al primo capitolo, quando la notazione con l'operazione in testa pareva
soltanto una stranezza: @emph{una combinazione è scritta come una lista}. Ora si vede che non
era un modo di dire. Il linguaggio in cui si scrivono i programmi e il linguaggio in cui si
scrivono i dati sono lo stesso, parentesi per parentesi. La parola dotta è
@emph{omoiconicità}: la stessa figura per le due cose.

Resta da chiudere il cerchio. L'apostrofo ferma la valutazione. Ci vuole chi la faccia
ripartire.

@esempio[recipe
         (eval recipe)
         (eval (list '* 5 recipe))]

Eccolo, finalmente, con il suo nome: @racket[eval]. È una procedura. Riceve un dato, una lista
che ha la forma di un'espressione, e restituisce il valore che quell'espressione avrebbe avuto
se l'avessimo scritta noi. @racket[quote] trasforma un programma in un dato; @racket[eval]
trasforma un dato in un programma. Sono le due porte della stessa stanza.

(Un'avvertenza pratica. Al prompt @racket[eval] funziona come si vede qui. Dentro un programma
scritto in un file, Racket chiede in più di dirgli in quale ambiente valutare; la ragione sarà
chiara al capitolo 8.)

@section{Un lavoro: la derivata, questa volta esatta}

Al capitolo 3 abbiamo scritto una @racket[deriv] che da una procedura ne ricavava un'altra, e
la derivata del cubo in 5 era venuta 75,00015: quasi giusta. Era il meglio che si potesse
fare, perché di una procedura si può solo chiedere quanto vale in un punto; dentro non la si
può guardare.

Un'espressione fra virgolette, invece, la si guarda dentro quanto si vuole. Proviamo a
derivarla come si fa a scuola, con le regole.

@itemlist[
  @item{La derivata di un numero è 0.}
  @item{La derivata di una variabile è 1 se è quella rispetto a cui si deriva, 0 altrimenti.}
  @item{La derivata di una somma è la somma delle derivate.}
  @item{La derivata di un prodotto @italic{u} · @italic{v} è
        @italic{u} · @italic{v}′ + @italic{u}′ · @italic{v}.}]

Sono quattro casi, e le ultime due regole sono ricorsive: una procedura con un @racket[cond] a
quattro rami. La scriviamo per desideri, come le frazioni, fingendo di avere già chi riconosce
una somma e chi ne estrae gli addendi.

@esempio[(define (deriv expr var)
           (cond [(number? expr) 0]
                 [(variable? expr)
                  (if (same-variable? expr var) 1 0)]
                 [(sum? expr)
                  (make-sum (deriv (addend expr) var)
                            (deriv (augend expr) var))]
                 [(product? expr)
                  (make-sum
                   (make-product (multiplier expr)
                                 (deriv (multiplicand expr) var))
                   (make-product (deriv (multiplier expr) var)
                                 (multiplicand expr)))]
                 [else (error "non so derivare" expr)]))]

Si rilegga accanto alle quattro regole: è una trascrizione. E non sa ancora niente di come sia
fatta un'espressione.

Ora i desideri. Una variabile è un simbolo. Una somma è una lista che comincia con il simbolo
@racket[+], un prodotto una che comincia con @racket[*]: cioè rappresentiamo le espressioni
dell'algebra @emph{come le scriverebbe Racket}. Non era obbligatorio, ma sarebbe stato strano
fare altrimenti.

@esempio[(define (variable? x) (symbol? x))
         (define (same-variable? v1 v2)
           (and (variable? v1) (variable? v2) (eq? v1 v2)))
         (define (sum? x) (and (pair? x) (eq? (car x) '+)))
         (define (addend s) (car (cdr s)))
         (define (augend s) (car (cdr (cdr s))))
         (define (make-sum a1 a2) (list '+ a1 a2))
         (define (product? x) (and (pair? x) (eq? (car x) '*)))
         (define (multiplier p) (car (cdr p)))
         (define (multiplicand p) (car (cdr (cdr p))))
         (define (make-product m1 m2) (list '* m1 m2))]

@esempio[(deriv '(+ x 3) 'x)
         (deriv '(* x y) 'x)
         (deriv '(* (* x y) (+ x 3)) 'x)]

Le risposte sono giuste, e illeggibili. La derivata di @italic{x} + 3 è 1, non 1 + 0; quella di
@italic{xy} è @italic{y}, non @italic{x} · 0 + 1 · @italic{y}. È il difetto dei sei noni al
capitolo 4, tale e quale, e si cura allo stesso modo: nel costruttore, senza toccare
@racket[deriv]. Chi costruisce una somma può accorgersi che un addendo è zero.

@esempio[(define (=number? expr num)
           (and (number? expr) (= expr num)))
         (define (make-sum a1 a2)
           (cond [(=number? a1 0) a2]
                 [(=number? a2 0) a1]
                 [(and (number? a1) (number? a2)) (+ a1 a2)]
                 [else (list '+ a1 a2)]))
         (define (make-product m1 m2)
           (cond [(or (=number? m1 0) (=number? m2 0)) 0]
                 [(=number? m1 1) m2]
                 [(=number? m2 1) m1]
                 [(and (number? m1) (number? m2)) (* m1 m2)]
                 [else (list '* m1 m2)]))]

@esempio[(deriv '(+ x 3) 'x)
         (deriv '(* x y) 'x)
         (deriv '(* (* x y) (+ x 3)) 'x)]

Ora il cubo, che scriviamo come @italic{x} · (@italic{x} · @italic{x}).

@esempio[(deriv '(* x (* x x)) 'x)]

È una formula, non un numero: @italic{x} · (@italic{x} + @italic{x}) + @italic{x} · @italic{x},
cioè 3@italic{x}@superscript{2} scritto da chi non sa ancora raccogliere. Ma è anche una lista
che ha la forma di un'espressione di Racket. Le si mette davanti @racket[lambda] e una lista di
parametri, e la si consegna a @racket[eval]:

@esempio[(list 'lambda '(x) (deriv '(* x (* x x)) 'x))
         (define cube-slope
           (eval (list 'lambda '(x) (deriv '(* x (* x x)) 'x))))
         (cube-slope 5)]

Settantacinque, esatto. Si ripercorra la strada, perché è tutta qui la ragione del capitolo. Un
programma è stato preso come dato; un altro programma lo ha trasformato secondo le regole
dell'algebra; il risultato è tornato a essere un programma, ed è stato eseguito. In nessun punto
si è dovuto leggere un testo carattere per carattere, né scriverne uno incollando pezzi di
stringa.

@section{Perché tante parentesi}

A questo punto la domanda del primo giorno ha la sua risposta. Le parentesi non sono un gusto,
né una pigrizia di chi ha progettato il linguaggio. Sono ciò che rende un programma un albero
che si vede a occhio nudo, senza precedenze da ricostruire: ogni parentesi è un ramo. Una
notazione più ricca sarebbe più gradevole da leggere e molto più faticosa da trasformare.

John McCarthy, quando inventò Lisp alla fine degli anni Cinquanta, non la pensava così. Le
liste con le parentesi, le @italic{S-expression}, dovevano essere la forma interna, quella per
la macchina; per le persone era prevista una notazione più vicina alla matematica, le
@italic{M-expression}. Non arrivò mai. Chi programmava si era accorto che scrivere direttamente
nella forma dei dati dava un potere a cui non voleva rinunciare, e la forma provvisoria divenne
quella definitiva. Capita, alle cose provvisorie.

@section[#:tag "codice-controluce"]{In controluce: un valutatore in sette righe}

Al capitolo 5 abbiamo visto in faccia @racket[apply]. Ora abbiamo visto @racket[eval], e
sappiamo che cosa riceve: una lista. Dunque eval è una procedura che lavora su un dato, e sui
dati sappiamo lavorare. Com'è fatta dentro?

La risposta l'abbiamo già scritta, quasi senza volerlo. Si riguardi @racket[deriv]: prende
un'espressione, chiede di che specie è (un numero? una variabile? una somma? un prodotto?), e
per ogni specie fa una cosa, richiamando sé stessa sulle parti. È lo scheletro di ogni
procedura che lavora sulle espressioni, e basta cambiarne la carne per ottenere altro. Invece di
derivare, calcoliamo:

@esempio[(define (calc expr)
           (cond [(number? expr) expr]
                 [(sum? expr)
                  (+ (calc (addend expr)) (calc (augend expr)))]
                 [(product? expr)
                  (* (calc (multiplier expr)) (calc (multiplicand expr)))]
                 [else (error "non so calcolare" expr)]))
         (calc '(+ 1 (* 2 3)))
         (calc '(* (+ 1 2) (+ 3 4)))]

Sette righe, ed è un valutatore: prende un programma come dato e ne restituisce il valore. È un
valutatore povero. Conosce due operazioni, cablate dentro; non sa che cosa sia un nome; non ha
procedure, e quindi non ha @racket[apply]. Ma la forma è quella definitiva. L'eval del capitolo
10 sarà un @racket[cond] come questo, con qualche ramo in più:

@itemlist[
  @item{un numero vale sé stesso (c'è già);}
  @item{un nome vale ciò che gli è associato in un registro (manca il registro: capitolo 8);}
  @item{una @racket[quote] vale ciò che contiene, non valutato;}
  @item{una @racket[lambda] vale una procedura, fabbricata lì;}
  @item{ogni altra lista è una combinazione: si valutano le parti con @racket[map], e si passa
        ad apply.}]

Dei cinque rami, ormai quattro sappiamo scriverli. Tutto quello che manca è il registro dei
nomi, ed è il motivo per cui prima di costruire la macchina dovremo attraversare la parte sul
tempo.

@section{Altrove}

@bold{Il codice come testo.} Quasi tutti i linguaggi dinamici hanno un @tt{eval}, ma prende una
stringa.

@verbatim{
eval("2 + 3")                 # 5, in Python
eval("2 + " + x)              # e qui cominciano i guai
}

Un programma tenuto in una stringa è opaco: per trasformarlo non si può che tagliare e
incollare caratteri, e basta una virgoletta fuori posto perché il significato cambi. La
famiglia di errori che va sotto il nome di @italic{injection}, e che da decenni apre le porte
delle basi di dati a chi non dovrebbe entrarvi, nasce tutta da qui: da codice costruito
incollando testo.

@bold{Il codice come albero, a parte.} I linguaggi seri offrono anche la via pulita: Python ha
il modulo @tt{ast}, che legge un testo e restituisce un albero.

@verbatim{
>>> import ast
>>> print(ast.dump(ast.parse("2 + 3", mode="eval")))
Expression(body=BinOp(left=Constant(value=2), op=Add(), right=Constant(value=3)))
}

L'albero c'è, e ci si può lavorare. Ma è fatto di oggetti di decine di classi diverse, che non
somigliano né al programma com'era scritto né ai dati di tutti i giorni; per usarlo si studia
una libreria. In Lisp l'albero di @tt{2 + 3} è @racket[(+ 2 3)], e la libreria è @racket[car] e
@racket[cdr].

@bold{Le macro.} Se un programma è una lista, si possono scrivere procedure che ricevono un
pezzo di programma e ne restituiscono un altro, e chiedere al linguaggio di farle girare
@emph{prima} della valutazione. Così in Lisp chi programma aggiunge al linguaggio forme nuove:
@racket[cond], @racket[let], @racket[and] si possono definire in questo modo sopra @racket[if] e
@racket[lambda], ed è ciò che Racket fa. Le macro del C portano lo stesso nome e sono un'altra
cosa: lavorano sul testo, prima ancora che sia un programma, con tutti i rischi del tagliare e
incollare. Ne riparleremo al capitolo 12.

@bold{Il percorso inverso.} C'è un caso in cui la parentela fra codice e dati è stata scoperta
dall'altra parte. JSON, il formato in cui oggi viaggia mezzo mondo, è nato quando Douglas
Crockford si accorse che la sintassi con cui JavaScript scrive oggetti e liste bastava, da
sola, come lingua per i dati. Un pezzo di linguaggio di programmazione ritagliato e promosso a
notazione. In Lisp non c'era niente da ritagliare.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Che cosa risponde Racket a ciascuna di queste espressioni? Si scriva la risposta prima
        di provare.
        @racketblock[
          (list 'a 'b 'c)
          (list (list 'george))
          (cdr '((x1 x2) (y1 y2)))
          (car (cdr '((x1 x2) (y1 y2))))
          (pair? (car '(a short list)))
          (memq 'red '((red shoes) (blue socks)))
          (memq 'red '(red shoes blue socks))]}

  @item{@racket[(car ''abracadabra)] risponde @racket[quote]. Perché? (Si ricordi di che cosa
        l'apostrofo è l'abbreviazione, e la si scriva per esteso.)}

  @item{@racket[eq?] confronta simboli. Si scriva @racket[same?], che confronta due liste di
        simboli, anche annidate, e dice se hanno gli stessi elementi nello stesso ordine.
        Racket ne ha una che si chiama @racket[equal?].}

  @item{Si insegni a @racket[deriv] la regola delle potenze: la derivata di
        @italic{u}@superscript{n} è @italic{n} · @italic{u}@superscript{n−1} · @italic{u}′. Si
        rappresenti la potenza come @racket[(** u n)], con i suoi selettori e un costruttore
        che sappia che ogni cosa alla zero è 1 e alla uno è sé stessa.}

  @item{Si supponga di voler scrivere le espressioni come a scuola, con l'operazione in mezzo:
        @racket[(x + (3 * y))]. Si cambino predicati, selettori e costruttori in modo che
        @racket[deriv] funzioni su questa notazione. Quante righe di @racket[deriv] è stato
        necessario toccare?}

  @item{@racket[calc] non conosce i nomi. Le si dia un secondo argomento, una lista di coppie
        nome–valore, in modo che
        @racketblock[
          (calc '(+ x (* 2 y))
                (list (cons 'x 1) (cons 'y 3)))]
        valga 7. Servirà una procedura che cerca un simbolo in quella lista. Chi fa questo
        esercizio ha costruito, in piccolo, il pezzo che manca alla macchina.}]

Gli esercizi 1, 2, 3, 4 e 5 vengono da SICP (2.53, 2.55, 2.54, 2.56, 2.58).
