#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "eval-apply"]{Eval e apply}

Nelle arti di una volta, il garzone non diventava maestro per anzianità. Doveva presentare ai
consoli della corporazione un lavoro fatto tutto da sé, dalla materia grezza all'ultima
finitura, senza che nessuno ci mettesse le mani. Lo si chiamava capo d'opera, o capolavoro, e
la parola allora non voleva dire «opera sublime». Voleva dire: la prova che di questo mestiere
conosci ogni passaggio.

Questo capitolo è il capolavoro del garzoncello. Scriveremo un valutatore: un programma che
riceve un programma e lo esegue. Non sarà grande, starà in una pagina. Ma sarà intero, e ogni
sua riga sarà una cosa che abbiamo già incontrato. Lo costruiremo un pezzo alla volta, e a ogni
passo lo faremo girare.

@section{I pezzi sul banco}

Prima di cominciare, guardiamo che cosa abbiamo già.

@itemlist[
  @item{Un programma è una lista, e l'apostrofo ce lo consegna fermo (capitolo 6).}
  @item{Una procedura che lavora sulle espressioni è un @racket[cond] che chiede di che specie
        sono e richiama sé stessa sulle parti: @racket[calc] (capitolo 6).}
  @item{La specie di una lista si legge dal simbolo in testa (capitolo 7).}
  @item{I nomi stanno in registri concatenati, e @racket[lookup] li sa cercare (capitolo 8).}
  @item{Valutare tutte le parti è un @racket[map]; e Racket ha un @racket[apply] che applica
        una sua procedura a una lista di argomenti (capitolo 5).}]

Le nostre due procedure le chiameremo @racket[m-eval] e @racket[m-apply], con una emme
davanti, per due ragioni. Non vogliamo calpestare quelle di Racket, che ci servono. E conviene
avere sempre chiaro di quale macchina si parla: quella che gira, o quella che stiamo
costruendo dentro.

@section{Primo passo: valori e nomi}

Il valutatore più piccolo che abbia senso conosce due specie di espressioni: quelle che valgono
sé stesse, e i nomi.

@esempio[(define (self-evaluating? expr)
           (or (number? expr) (string? expr) (boolean? expr)))
         (define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [else (error "non so valutare" expr)]))]

Due argomenti, come annunciato al capitolo 8: un'espressione e un ambiente. Proviamolo con
l'ambiente di allora, i due registri con @racket[x], @racket[amount] e @racket[rate].

@esempio[(m-eval 42 env)
         (m-eval "buongiorno" env)
         (m-eval 'rate env)
         (m-eval 'x env)]

È il primo paragrafo del primo capitolo, più il terzo: i valori, e i nomi. Si noti l'apostrofo
in @racket['rate]. Senza, Racket valuterebbe @racket[rate] per conto suo e alla nostra macchina
arriverebbe un 10. Con l'apostrofo le arriva il simbolo, ed è lei a cercarlo.

@section{Secondo passo: le combinazioni}

Ora la regola del primo capitolo, quella in due righe: per valutare una combinazione si
valutano tutte le sue parti, e si applica il valore della prima ai valori delle altre.

@esempio[(define (m-apply proc args)
           (apply proc args))
         (define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(pair? expr)
                  (m-apply (m-eval (car expr) env)
                           (map (lambda (e) (m-eval e env))
                                (cdr expr)))]
                 [else (error "non so valutare" expr)]))]

Il ramo nuovo è la regola, trascritta. La prima parte, @racket[(car expr)], si valuta come le
altre. Le altre si valutano con un @racket[map]. Poi si passa ad @racket[m-apply], che per ora
sa fare una cosa sola: girare il lavoro all'@racket[apply] di Racket.

Ma che cosa vale @racket[+], per la nostra macchina? Ciò che trova nell'ambiente. Dunque le
operazioni vanno scritte nel registro, come ogni altro nome.

@esempio[(define arithmetic
           (list (list (cons '+ +) (cons '* *) (cons '- -)
                       (cons '< <) (cons 'rate 10))))
         (m-eval '(+ 1 (* 2 3)) arithmetic)
         (m-eval '(* rate (- 10 7)) arithmetic)]

Si guardi una riga del registro: @racket[(cons '+ +)]. A sinistra il simbolo, con l'apostrofo:
il nome. A destra, senza apostrofo, la procedura di Racket che somma: la cosa. Il registro è
il luogo dove un nome incontra ciò che nomina.

Abbiamo già superato @racket[calc]. Quello conosceva due operazioni, cablate nel suo
@racket[cond]; questo non ne conosce nessuna, e le sa tutte: basta aggiungere una riga al
registro. Nella macchina non c'è scritto @racket[+] da nessuna parte.

@section{Terzo passo: le eccezioni}

Le forme speciali sono le espressioni che non seguono la regola, e ciascuna ha un ramo suo.
Per riconoscerle si legge il cartiglio.

@esempio[(define (tagged? expr tag)
           (and (pair? expr) (eq? (car expr) tag)))]

Cominciamo dalle due più semplici. @racket[quote] restituisce ciò che contiene, senza
valutarlo. @racket[if] valuta la domanda, e poi uno solo dei due rami.

@esempio[(define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (m-eval (cadr expr) env)
                      (m-eval (caddr expr) env)
                      (m-eval (cadddr expr) env))]
                 [(pair? expr)
                  (m-apply (m-eval (car expr) env)
                           (map (lambda (e) (m-eval e env))
                                (cdr expr)))]
                 [else (error "non so valutare" expr)]))
         (m-eval ''(a b c) arithmetic)
         (m-eval '(if (< 1 2) 10 never-defined) arithmetic)]

I rami nuovi stanno @emph{prima} di quello delle combinazioni, e l'ordine conta: una
@racket[quote] è anch'essa una lista, e se arrivasse al ramo generale verrebbe trattata come
una chiamata.

Il primo esempio ha due apostrofi, e vale la pena capirli. Il primo è di Racket: ferma tutto
ciò che segue e ce lo consegna come dato. Ciò che segue è @tt{(quote (a b c))}, e questo
secondo @tt{quote}, ormai soltanto un simbolo in testa a una lista, è per la nostra macchina.
Due macchine, due apostrofi.

Nel secondo esempio compare un nome, @racket[never-defined], che nel registro non c'è. Non
succede niente, perché nessuno lo ha cercato: @racket[if] ha valutato il ramo buono e ha
lasciato l'altro dov'era. È la ragione, detta al primo capitolo, per cui @racket[if] non può
essere una procedura; qui la si vede nel codice. Il ramo delle combinazioni fa un @racket[map]
su tutte le parti. Il ramo di @racket[if] no.

@section{Quarto passo: le procedure}

Finora la nostra macchina applica soltanto le procedure di Racket. Ora le diamo le sue.

Che cosa deve fare @racket[m-eval] davanti a una @racket[lambda]? Lo dice la regola 2 del
capitolo 8: fabbricare un oggetto con i parametri, il corpo, e l'ambiente in cui ci si trova.
L'oggetto è un dato con il cartiglio, dietro la sua barriera.

@esempio[(define (make-procedure params body env)
           (list 'procedure params body env))
         (define (procedure-parameters p) (cadr p))
         (define (procedure-body p) (caddr p))
         (define (procedure-env p) (cadddr p))]

E che cosa deve fare @racket[m-apply] quando ne riceve uno? Lo dice la regola 3: aprire un
registro nuovo con i parametri accanto agli argomenti, farlo rimandare all'ambiente che la
procedura si porta dietro, e valutare lì il corpo. Serve chi apre il registro.

@esempio[(define (make-frame names values)
           (if (null? names)
               '()
               (cons (cons (car names) (car values))
                     (make-frame (cdr names) (cdr values)))))
         (define (extend-env names values env)
           (cons (make-frame names values) env))]

Ed ecco le due procedure.

@esempio[(define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (m-eval (cadr expr) env)
                      (m-eval (caddr expr) env)
                      (m-eval (cadddr expr) env))]
                 [(tagged? expr 'lambda)
                  (make-procedure (cadr expr) (caddr expr) env)]
                 [(pair? expr)
                  (m-apply (m-eval (car expr) env)
                           (map (lambda (e) (m-eval e env))
                                (cdr expr)))]
                 [else (error "non so valutare" expr)]))
         (define (m-apply proc args)
           (cond [(procedure? proc)
                  (apply proc args)]
                 [(tagged? proc 'procedure)
                  (m-eval (procedure-body proc)
                          (extend-env (procedure-parameters proc)
                                      args
                                      (procedure-env proc)))]
                 [else (error "non è una procedura" proc)]))]

@racket[m-apply] ora sceglie. Se ciò che riceve è una procedura di Racket, una
@emph{primitiva}, gliela lascia eseguire. Se è una lista con il cartiglio @racket[procedure],
una @emph{composta}, fa ciò che dice la regola, e per valutare il corpo chiama @racket[m-eval].

Il cerchio si è chiuso. @racket[m-eval], nel ramo delle combinazioni, chiama @racket[m-apply];
@racket[m-apply], nel ramo delle composte, chiama @racket[m-eval]. Sono le due frasi che al
primo capitolo avevamo messo una accanto all'altra, e ciascuna finiva chiamando l'altra.

Vediamo prima che cosa fabbrica una @racket[lambda], in un ambiente vuoto per non riempire la
pagina:

@esempio[(m-eval '(lambda (x) (* x x)) '())]

Una lista di quattro elementi: il cartiglio, i parametri, il corpo così com'è, l'ambiente. Una
procedura, vista da dentro la macchina, non è altro. E ora applichiamola.

@esempio[(m-eval '((lambda (x) (* x x)) 7) arithmetic)
         (m-eval '(((lambda (n) (lambda (x) (+ x n))) 5) 10) arithmetic)]

Il secondo esempio è l'@racket[adder] del capitolo 3, senza nomi: una procedura che ne fabbrica
un'altra, e quella ricorda il 5. Le chiusure funzionano, e non abbiamo scritto niente apposta
per farle funzionare. Funzionano perché @racket[make-procedure] ha messo via @racket[env], e
@racket[m-apply] ha esteso quello e non un altro. Tutta la visibilità lessicale sta nelle
parole @racket[(procedure-env proc)].

@section{Quinto passo: dare un nome}

Manca @racket[define], e porta con sé un problema. Definire vuol dire @emph{aggiungere} una
riga a un registro, e i nostri registri sono liste, che non cambiano. Bisogna che il registro
stia in un posto che si può riscrivere.

Racket ha per questo un attrezzo minimo, la @emph{casella}: @racket[box] ne crea una con dentro
un valore, @racket[unbox] lo legge, @racket[set-box!] lo sostituisce. Mettiamo ogni registro in
una casella.

@esempio[(define (extend-env names values env)
           (cons (box (make-frame names values)) env))
         (define (lookup name env)
           (if (null? env)
               (error "nome senza valore" name)
               (let ([binding (lookup-in-frame name (unbox (car env)))])
                 (if binding
                     (cdr binding)
                     (lookup name (cdr env))))))
         (define (define-variable! name value env)
           (set-box! (car env)
                     (cons (cons name value) (unbox (car env)))))]

Abbiamo cambiato come è fatto un ambiente, toccando le tre procedure che lo sanno.
@racket[m-eval] e @racket[m-apply] stanno sopra la barriera, e non c'è bisogno di riaprirle per
questo: è il capitolo 4 che rende il suo servizio.

A @racket[m-eval] aggiungiamo il ramo di @racket[define], che valuta l'espressione e scrive il
risultato nel registro corrente. Questa è la macchina completa.

@esempio[(define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (m-eval (cadr expr) env)
                      (m-eval (caddr expr) env)
                      (m-eval (cadddr expr) env))]
                 [(tagged? expr 'lambda)
                  (make-procedure (cadr expr) (caddr expr) env)]
                 [(tagged? expr 'define)
                  (define-variable! (cadr expr)
                                    (m-eval (caddr expr) env)
                                    env)]
                 [(pair? expr)
                  (m-apply (m-eval (car expr) env)
                           (map (lambda (e) (m-eval e env))
                                (cdr expr)))]
                 [else (error "non so valutare" expr)]))]

Le serve un ambiente da cui partire, con le primitive.

@esempio[(define primitive-names
           '(+ - * / = < > cons car cdr null?))
         (define primitive-values
           (list + - * / = < > cons car cdr null?))
         (define the-env
           (extend-env primitive-names primitive-values '()))]

E adesso le si può parlare come si parla a Racket dal primo capitolo.

@esempio[(m-eval '(define square (lambda (x) (* x x))) the-env)
         (m-eval '(square 12) the-env)
         (m-eval '(define factorial
                    (lambda (n)
                      (if (= n 1)
                          1
                          (* n (factorial (- n 1))))))
                 the-env)
         (m-eval '(factorial 10) the-env)]

Il fattoriale del capitolo 2, ricorsivo, calcolato da una macchina scritta da noi. La
ricorsione non ha richiesto niente: @racket[factorial] viene cercato nel registro ogni volta
che serve, e quando serve c'è.

Procedure che ricevono e restituiscono procedure:

@esempio[(m-eval '(define compose
                    (lambda (f g) (lambda (x) (f (g x)))))
                 the-env)
         (m-eval '((compose square square) 3) the-env)]

E le liste, con una @racket[length] definita @emph{nel nostro linguaggio}:

@esempio[(m-eval '(define length
                    (lambda (items)
                      (if (null? items)
                          0
                          (+ 1 (length (cdr items))))))
                 the-env)
         (m-eval '(length '(a b c d)) the-env)]

Si contino le righe di @racket[m-eval] e di @racket[m-apply]. Al primo capitolo si era promesso
che sarebbero state lunghe poco più di come le avevamo dette a parole.

@section{Quello che non abbiamo scritto}

Una pagina di codice per un linguaggio intero pare un gioco di prestigio, e in parte lo è.
Conviene dire dove sta il trucco, perché ogni voce è una lezione.

@bold{Non abbiamo scritto un analizzatore.} Chi costruisce un interprete per un linguaggio
qualunque passa la prima metà del lavoro a trasformare un testo in un albero: lettere, parole,
precedenze, parentesi. Noi abbiamo ricevuto l'albero già fatto, da un apostrofo. È il conto del
capitolo 6 che arriva a saldo: le parentesi del primo giorno erano il prezzo, questo è ciò che
compravano.

@bold{Non abbiamo scritto i numeri, né le coppie.} Li abbiamo presi da Racket, e li abbiamo
passati alla nostra macchina attraverso il registro. Sono le barriere del capitolo 4: la
macchina sta sopra, e ignora di che cosa siano fatti.

@bold{Non abbiamo scritto la memoria.} I registri che non servono più, qualcuno li butta via.
Lo fa Racket, e noi non ce ne siamo nemmeno accorti.

@bold{E abbiamo usato @racket[if] per fare @racket[if].} Questa è la voce più strana. Il ramo
di @racket[if] nella nostra macchina è scritto con un @racket[if] di Racket; la ricorsione del
nostro linguaggio riposa sulla ricorsione di Racket. Non abbiamo spiegato il linguaggio a
partire da qualcosa di più semplice. Lo abbiamo spiegato a partire da sé stesso.

@section{Le mani che si disegnano}

C'è una litografia di Escher, del 1948, con due mani che escono da un foglio, e ciascuna tiene
una matita e sta disegnando il polsino dell'altra. Un valutatore scritto nel linguaggio che
valuta si dice @emph{metacircolare}, e fa lo stesso effetto.

Non è un difetto, purché si sappia che cosa dà e che cosa no. Un dizionario spiega le parole
con altre parole, e a chi non ne sa nessuna non serve; a chi ne sa abbastanza, insegna tutte le
altre con una precisione che nessun altro strumento ha. La nostra pagina è un dizionario di
questo genere. Dice @emph{esattamente} che cosa vuol dire visibilità lessicale, che cosa
distingue una forma speciale da una procedura, quando un argomento viene valutato: non in
prosa, ma in un testo che si può eseguire, e correggere se è sbagliato.

Quello che non dice è come tutto questo riposi, in fondo, su qualcosa che non è Lisp. Come fa
una macchina di ferro a ricordare, mentre scende nella ricorsione, tutte le moltiplicazioni
lasciate in sospeso? Lo abbiamo delegato a Racket. È la domanda del capitolo 13.

La storia di questa pagina merita due righe. John McCarthy la scrisse nel 1960 come un
esercizio di matematica: voleva mostrare che Lisp poteva descrivere sé stesso in modo più
elegante delle macchine di Turing, e definì @tt{eval} sulla carta. Non pensava di eseguirla. Fu
un suo studente, Steve Russell, a osservare che quella definizione si poteva tradurre a mano in
istruzioni per l'IBM 704. McCarthy raccontò di avergli risposto che stava confondendo la teoria
con la pratica: quell'@tt{eval} era fatto per essere letto. Russell lo tradusse lo stesso, e da
quel momento Lisp ebbe un interprete. Anni dopo Alan Kay, davanti a quella mezza pagina nel
manuale, la chiamò le equazioni di Maxwell del software.

@section{La macchina è nostra}

Fin qui abbiamo rifatto, in piccolo, ciò che esisteva. Ma un linguaggio di cui si possiede il
valutatore è un linguaggio che si può cambiare, e questa è la vera ragione per costruirlo.

Proviamo con una cosa piccola. Alla nostra macchina manca @racket[let]. Al capitolo 3 si era
detto che @racket[let] è un vestito: una @racket[lambda] applicata subito. Se è così, non serve
insegnare alla macchina a valutarlo. Basta insegnarle a @emph{svestirlo}: prendere la lista che
comincia con @racket[let] e costruire la lista equivalente con @racket[lambda].

@esempio[(define (let->application expr)
           (let ([bindings (cadr expr)]
                 [body (caddr expr)])
             (cons (list 'lambda (map car bindings) body)
                   (map cadr bindings))))
         (let->application '(let ([x 3] [y 4]) (+ (* x x) (* y y))))]

È una procedura da liste a liste, come @racket[deriv]. Riceve un programma e ne restituisce un
altro. Nella macchina, un ramo solo: se è un @racket[let], lo si traduce e si valuta la
traduzione.

@esempio[(define (m-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (m-eval (cadr expr) env)
                      (m-eval (caddr expr) env)
                      (m-eval (cadddr expr) env))]
                 [(tagged? expr 'lambda)
                  (make-procedure (cadr expr) (caddr expr) env)]
                 [(tagged? expr 'define)
                  (define-variable! (cadr expr)
                                    (m-eval (caddr expr) env)
                                    env)]
                 [(tagged? expr 'let)
                  (m-eval (let->application expr) env)]
                 [(pair? expr)
                  (m-apply (m-eval (car expr) env)
                           (map (lambda (e) (m-eval e env))
                                (cdr expr)))]
                 [else (error "non so valutare" expr)]))
         (m-eval '(let ([x 3] [y 4]) (+ (* x x) (* y y))) the-env)]

Abbiamo aggiunto una forma al linguaggio senza aggiungere niente al suo significato. Una forma
così si dice @emph{derivata}, e il meccanismo, una procedura che riscrive un pezzo di programma
prima che venga valutato, è quello delle macro. Gran parte di ciò che in Racket sembra
primitivo, @racket[cond], @racket[and], @racket[or], lo stesso @racket[let], è fatto in questo
modo sopra un nocciolo che non è molto più grande del nostro.

Per aggiungere quel ramo abbiamo dovuto riaprire @racket[m-eval], e chi ha letto il capitolo 7
ha riconosciuto il fastidio, e conosce il rimedio: una tabella dal simbolo alla procedura che
tratta quella forma. È uno degli esercizi.

Cambiamenti più profondi costano altrettanto poco. Se in @racket[m-apply] il registro nuovo
rimandasse all'ambiente di chi chiama invece che a quello della procedura, il linguaggio
avrebbe la visibilità dinamica: è una riga. Se @racket[m-eval], nel ramo delle combinazioni,
non valutasse gli argomenti ma li avvolgesse in promesse, il linguaggio diventerebbe quello
degli stream: è l'argomento del prossimo capitolo. Le grandi scelte che distinguono un
linguaggio da un altro, viste da qui, sono piccole differenze in una pagina.

@section[#:tag "eval-apply-rileggere"]{Rileggere il libro}

In fondo a ogni capitolo, una sezione chiamata «In controluce» ha guardato le due regole da
un'angolazione nuova. Ora che sono scritte, si può fare il percorso al contrario: una riga
della macchina, e il capitolo da cui viene.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{nella macchina}                    @bold{l'idea}                                   @bold{cap.})
        (list @racket[(self-evaluating? expr)]         "i valori valgono sé stessi"                    "1")
        (list @racket[(lookup expr env)]               "un nome vale ciò che dice il registro"         "1, 8")
        (list @racket[(tagged? expr 'quote)]           "usare e nominare; il codice è dato"            "6")
        (list @racket[(tagged? expr 'if)]              "le forme speciali decidono che cosa valutare"  "1, 9")
        (list @racket[(make-procedure … env)]          "una procedura è un valore, e ricorda dove è nata" "3, 8")
        (list @racket[(define-variable! …)]            "dare un nome; un posto che cambia"             "1, 8")
        (list @racket[(let->application expr)]         "le forme derivate"                             "3")
        (list @racket[(map … (cdr expr))]              "valutare tutte le parti"                       "1, 5")
        (list @racket[(tagged? proc 'procedure)]       "dati con il cartiglio; scegliere sulla specie" "7")
        (list @racket[(apply proc args)]               "le primitive, ricevute da sotto la barriera"   "4, 5")
        (list @racket[(extend-env … (procedure-env proc))] "applicare è aprire un registro"            "2, 8"))]

Non c'è una riga che non abbia una storia, e non c'è capitolo che non abbia lasciato una riga.
Il libro, fin qui, è stato la costruzione lenta di questa pagina.

@section{Altrove}

@bold{Tutti gli interpreti hanno questa forma.} Quello di Python sta in un file C di migliaia
di righe, e il suo cuore è un ciclo con dentro una grande scelta sulla specie di istruzione: è
il nostro @racket[cond]. La differenza è che non lavora sul programma com'è scritto. Python
prima analizza il testo, poi lo traduce in una fila di istruzioni più semplici, e l'interprete
esegue quelle. Sono i due lavori che a noi sono stati risparmiati, e spiegano buona parte delle
migliaia di righe.

@bold{Il cerchio, nei compilatori.} Un linguaggio che si implementa in sé stesso non è una
curiosità di Lisp. Il compilatore del C è scritto in C; quello di Rust in Rust. Ogni volta c'è
stato un primo passo fatto in un altro linguaggio, il primo compilatore di Rust era in OCaml, e
poi quel primo passo è stato buttato via, come un'impalcatura.

@bold{E il cerchio ha un'ombra.} Nel 1984 Ken Thompson, ricevendo il premio Turing, tenne un
discorso intitolato @italic{Reflections on Trusting Trust}. Mostrò che un compilatore capace di
compilare sé stesso può contenere un comportamento che non compare in nessun sorgente: basta
insegnargli, una volta, a riconoscere il proprio codice e a reinserirvi il trucco ogni volta
che viene ricompilato. Poi si cancella il trucco dal sorgente, e resta nel binario per sempre.
Le mani di Escher possono disegnarsi addosso qualcosa che nessuno ha più modo di leggere. È il
motivo per cui, in fondo a ogni cerchio, a qualcuno interessa sapere che cosa c'è sotto.

@section{Alla prova}

Ogni esercizio è una modifica alla macchina. Conviene tenerne una copia buona da parte.

@itemlist[#:style 'ordered
  @item{Si segua a mano la valutazione di @racket[((lambda (x) (+ x 1)) 2)] nella nostra
        macchina, scrivendo in fila ogni chiamata a @racket[m-eval] e a @racket[m-apply] con i
        loro argomenti. Quante sono? In che ordine si alternano?}

  @item{La nostra macchina non conosce l'abbreviazione @racket[(define (square x) (* x x))].
        La si aggiunga. È una forma derivata: basta riscriverla nella forma lunga.}

  @item{Si aggiunga @racket[cond] come forma derivata, traducendolo in @racket[if] annidati.}

  @item{Si aggiunga @racket[begin], e si faccia in modo che il corpo di una @racket[lambda]
        possa contenere più espressioni.}

  @item{Si aggiunga @racket[set!]. Servirà una procedura che, come @racket[lookup], cerca il
        nome lungo la catena dei registri, ma invece di restituire il valore lo cambia nel
        registro in cui lo trova. Poi si riscriva nel nostro linguaggio il @racket[make-withdraw]
        del capitolo 8, e lo si provi.}

  @item{Si cambi @racket[m-apply] in modo che il linguaggio abbia la visibilità dinamica: il
        registro nuovo deve rimandare all'ambiente di chi chiama. (@racket[m-apply] dovrà
        ricevere quell'ambiente.) Si definiscano @racket[rate], @racket[fee] e @racket[bill]
        come al capitolo 8: quanto vale ora @racket[(bill 99)]? E l'@racket[adder] funziona
        ancora?}

  @item{Si riscriva @racket[m-eval] guidato dai dati: una tabella dal simbolo in testa alla
        procedura che tratta quella forma speciale, e una @racket[put!] per aggiungere righe.
        Poi si aggiungano @racket[and] e @racket[or] senza toccare @racket[m-eval].}

  @item{Si definisca nel nostro linguaggio, con @racket[define] e @racket[lambda], una
        procedura @racket[new-if] che prende tre argomenti e sceglie fra il secondo e il terzo.
        La si provi con @racket[(new-if (< 1 2) 10 never-defined)]. Che cosa succede, e in quale
        riga della macchina? Che cosa bisognerebbe cambiare perché funzionasse?}]

Gli esercizi 3 e 7 rielaborano i 4.5 e 4.3 di SICP. L'ultimo è la porta del
prossimo capitolo.
