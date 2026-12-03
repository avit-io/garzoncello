#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "etichette"]{Dati con l'etichetta}

Sullo scaffale di una bottega c'erano tre barattoli di polvere bianca. Uno era gesso, per
preparare le tavole. Uno era bianco di San Giovanni, calce spenta e fatta seccare al sole, buono
per l'affresco. Il terzo era biacca, che è piombo: il bianco più bello sulla tavola, annerisce
sul muro, e avvelena chi la respira macinandola. A guardarle, le tre polveri sono uguali.

Nessun garzone le distingueva dall'aspetto. Le distingueva dal cartiglio legato al collo del
barattolo, e la prima cosa che gli si insegnava era di non metterne mai via uno senza. In questo
capitolo impariamo la stessa prudenza. I nostri dati, finora, sono stati polveri bianche.

@section{Polveri bianche}

Al capitolo 4 abbiamo costruito le frazioni come coppie di numeri, e in un esercizio i punti
del piano, anch'essi come coppie di numeri. Ecco un punto, di coordinate 3 e 4.

@esempio[(define corner (cons 3 4))
         (add-rat corner corner)]

Tre mezzi. Abbiamo sommato un punto a sé stesso come se fosse una frazione, e @racket[add-rat]
non ha battuto ciglio: ha chiesto un numeratore, ha ricevuto un 3, e ha fatto i suoi conti.
Nessuno ha sbagliato una riga, eppure il risultato non significa niente.

La barriera di astrazione ci proteggeva da un pericolo: che chi usa le frazioni dipendesse da
come sono fatte. Non ci protegge da questo, perché era un accordo fra noi che scriviamo, e il
dato non ne sa nulla. Una coppia @racket[(3 . 4)] non porta scritto da nessuna parte che cosa
è.

@section{Il cartiglio}

Il rimedio è quello dello scaffale. Si lega a ogni dato un simbolo che dice di che specie è.

@esempio[(define (attach-tag tag contents) (cons tag contents))
         (define (type-tag datum) (car datum))
         (define (contents datum) (cdr datum))]

Un costruttore, due selettori: l'etichetta è un dato come gli altri, e sta dietro la sua
barriera. Proviamola su un esempio nuovo, le figure piane. Un cerchio è fatto di un raggio, un
rettangolo di due lati.

@esempio[(define (make-circle r) (attach-tag 'circle (list r)))
         (define (make-rect w h) (attach-tag 'rect (list w h)))
         (make-circle 1)
         (make-rect 3 4)
         (type-tag (make-rect 3 4))
         (contents (make-rect 3 4))]

Ora un rettangolo dice di essere un rettangolo.

Si guardi come Racket li scrive: una lista che comincia con un simbolo. L'abbiamo già vista, una
cosa così. Al capitolo scorso una somma era una lista che cominciava con @racket[+], e
@racket[sum?] la riconosceva guardando proprio quel primo simbolo. Stavamo già etichettando,
senza chiamarlo così: nelle espressioni di Lisp il cartiglio è l'operazione in testa.

@section{Scegliere guardando l'etichetta}

Ogni figura ha la sua formula per l'area. Le scriviamo ciascuna per conto suo, sul contenuto
nudo.

@esempio[(define (circle-area c) (* pi (square (car c))))
         (define (rect-area r) (* (car r) (cadr r)))
         (define (circle-perimeter c) (* 2 pi (car c)))
         (define (rect-perimeter r) (* 2 (+ (car r) (cadr r))))]

(@racket[cadr] è un'abbreviazione di Racket per «il @racket[car] del @racket[cdr]», cioè il
secondo elemento. C'è anche @racket[caddr], il terzo.)

Poi una procedura sola, @racket[area], che vale per ogni figura: legge il cartiglio e sceglie.

@esempio[(define (area shape)
           (cond [(eq? (type-tag shape) 'circle)
                  (circle-area (contents shape))]
                 [(eq? (type-tag shape) 'rect)
                  (rect-area (contents shape))]
                 [else (error "figura sconosciuta" shape)]))
         (define (perimeter shape)
           (cond [(eq? (type-tag shape) 'circle)
                  (circle-perimeter (contents shape))]
                 [(eq? (type-tag shape) 'rect)
                  (rect-perimeter (contents shape))]
                 [else (error "figura sconosciuta" shape)]))
         (area (make-circle 1))
         (area (make-rect 3 4))
         (map perimeter (list (make-circle 1) (make-rect 3 4)))]

Una procedura che funziona su dati di più specie si dice @emph{generica}. Chi la usa scrive
@racket[(area x)] e non deve sapere che cosa sia @racket[x]. E se le si dà una cosa senza
cartiglio, o con un cartiglio che non conosce, si ferma e lo dice, invece di restituire tre
mezzi.

@section{Dove fa male}

Funziona, e per due figure è la soluzione giusta. Ma si provi ad aggiungere il quadrato.
Bisogna scrivere le sue due formule, e fin qui niente da dire. Poi bisogna @emph{riaprire}
@racket[area] e aggiungervi un ramo. E riaprire @racket[perimeter], e aggiungervi un ramo. E
ogni altra procedura generica che nel frattempo sia stata scritta, da noi o da altri.

In una bottega con molte mani questo è un guaio serio. Ogni figura nuova obbliga a mettere le
mani in procedure che funzionavano, scritte da qualcun altro, e chi ne dimentica una lo scopre
soltanto quando il programma si ferma su «figura sconosciuta». Il sistema cresce, ma non per
aggiunta: per ritocco.

@section{La tabella}

Guardiamo che cosa sanno, in tutto, quelle due procedure generiche.

@tabular[#:sep @hspace[3] #:style 'boxed
  (list (list @bold{}                @bold{circle}               @bold{rect})
        (list @bold{area}            @racket[circle-area]        @racket[rect-area])
        (list @bold{perimeter}       @racket[circle-perimeter]   @racket[rect-perimeter]))]

È una tabella: le operazioni sulle righe, le specie sulle colonne, e in ogni casella la
procedura giusta. I due @racket[cond] non sono altro che questa tabella, sciolta nel codice una
riga alla volta. Tanto vale scriverla come ciò che è, un dato.

@esempio[(define table
           (list (list 'area 'circle circle-area)
                 (list 'area 'rect rect-area)
                 (list 'perimeter 'circle circle-perimeter)
                 (list 'perimeter 'rect rect-perimeter)))]

Dentro una lista ci sono delle procedure. È il quarto diritto dei cittadini di prima classe,
quello che al capitolo 3 era rimasto in sospeso in attesa delle strutture di dati.

Serve chi cerca nella tabella:

@esempio[(define (get op type)
           (define (search rows)
             (if (null? rows)
                 #f
                 (let ([row (car rows)])
                   (if (and (eq? op (car row)) (eq? type (cadr row)))
                       (caddr row)
                       (search (cdr rows))))))
           (search table))
         (get 'area 'rect)
         (get 'area 'hexagon)]

E una procedura sola che fa il lavoro di tutti i @racket[cond]: prende un'operazione e un dato,
legge il cartiglio, cerca la casella, applica ciò che trova.

@esempio[(define (apply-generic op shape)
           (let ([proc (get op (type-tag shape))])
             (if proc
                 (proc (contents shape))
                 (error "non so fare" op (type-tag shape)))))
         (define (area shape) (apply-generic 'area shape))
         (define (perimeter shape) (apply-generic 'perimeter shape))
         (area (make-rect 3 4))]

Ora il quadrato. Un costruttore, due formule, due righe di tabella.

@esempio[(define (make-square s) (attach-tag 'square (list s)))
         (define table
           (append (list (list 'area 'square (lambda (q) (square (car q))))
                         (list 'perimeter 'square (lambda (q) (* 4 (car q)))))
                   table))
         (map area (list (make-circle 1) (make-rect 3 4) (make-square 2)))
         (map perimeter (list (make-circle 1) (make-rect 3 4) (make-square 2)))]

@racket[area], @racket[perimeter] e @racket[apply-generic] non sono state toccate. Chi porta
una figura nuova porta le sue righe e le appende; non deve nemmeno sapere chi altro ne abbia
portate. Questo modo di programmare si dice @emph{guidato dai dati}: la scelta non è più
scritta in un @racket[cond], sta in una tabella che si può allungare.

(Un'osservazione per chi legge con attenzione. Per allungare la tabella abbiamo dato a
@racket[table] un valore nuovo, e da quel momento @racket[get], che non è cambiata, risponde
diversamente. È la prima volta nel libro che un nome cambia ciò che significa. L'abbiamo fatto
di sfuggita, al prompt; il prossimo capitolo è dedicato a che cosa comporta.)

@section{La tabella per colonne}

Finora le operazioni erano procedure intelligenti, e i dati polvere inerte con un cartiglio. Si
può fare al contrario: dati intelligenti, che sanno rispondere da sé.

@esempio[(define (circle r)
           (lambda (op)
             (cond [(eq? op 'area) (* pi (square r))]
                   [(eq? op 'perimeter) (* 2 pi r)]
                   [else (error "un cerchio non sa" op)])))
         (define (rect w h)
           (lambda (op)
             (cond [(eq? op 'area) (* w h)]
                   [(eq? op 'perimeter) (* 2 (+ w h))]
                   [else (error "un rettangolo non sa" op)])))
         ((circle 1) 'area)
         ((rect 3 4) 'perimeter)
         (map (lambda (shape) (shape 'area))
              (list (circle 1) (rect 3 4)))]

Qui un cerchio non è una lista con un cartiglio: è una procedura, una chiusura che ricorda il
suo raggio e aspetta che le si chieda qualcosa. È il @racket[kons] del capitolo 4, cresciuto.
Là la procedura rispondeva a 0 e a 1; qui risponde a dei nomi. Non serve più un cartiglio,
perché non c'è più nessuno, fuori, che debba scegliere: la scelta è dentro il dato.

Questo stile si chiama @emph{a scambio di messaggi}, e chi ha programmato a oggetti lo ha
riconosciuto: un oggetto è questo, uno stato racchiuso e un modo di rispondere ai messaggi.
Alan Kay, che coniò l'espressione «programmazione a oggetti», disse più tardi
che l'idea grande non erano gli oggetti ma i messaggi. In poche righe di Scheme, senza nessun
costrutto apposito, ce n'è l'essenziale.

@section{Righe e colonne}

Abbiamo scritto lo stesso programma in tre modi, e conviene vedere che cosa li distingue,
perché non è una questione di stile.

La tabella ha due dimensioni, e un programma è un testo, che ne ha una. Bisogna tagliare.

@itemlist[
  @item{Con i @bold{@racket[cond]} si taglia per @emph{righe}: ogni operazione sta tutta in un
        posto. Aggiungere un'operazione è facile, basta una procedura nuova. Aggiungere una
        specie costringe a riaprirle tutte.}
  @item{Con i @bold{messaggi} si taglia per @emph{colonne}: ogni specie sta tutta in un posto.
        Aggiungere una specie è facile, basta un costruttore nuovo. Aggiungere un'operazione
        costringe a riaprire tutte le specie.}
  @item{Con la @bold{tabella} esplicita non si taglia: si aggiunge una casella dove serve. Si
        paga in altro modo, perché niente garantisce che la tabella sia completa, e una casella
        mancante si scopre soltanto inciampandoci.}]

Il dilemma ha un nome, @italic{expression problem}, datogli da Philip Wadler nel 1998, e
divide in due famiglie i linguaggi. Quelli funzionali tagliano di solito per righe; quelli a
oggetti per colonne. Ciascuna delle due famiglie ha poi inventato meccanismi per recuperare
l'altra direzione, e chi conosce il dilemma li riconosce per quello che sono.

@section[#:tag "etichette-controluce"]{In controluce: eval sceglie guardando l'etichetta}

Tutto questo capitolo parla, senza nominarla, della macchina.

@bold{eval è una procedura generica.} Riceve un'espressione, guarda di che specie è, e sceglie.
Il @racket[calc] del capitolo scorso lo faceva con un @racket[cond], chiedendo «è una somma? è
un prodotto?», cioè leggendo il simbolo in testa: è la scelta sul tipo del terzo paragrafo.
L'eval del capitolo 10 sarà scritto così, perché è il modo più chiaro. Ma ora sappiamo che ha
il difetto del quarto paragrafo: per aggiungere al linguaggio una forma speciale bisogna
riaprire eval. E sappiamo il rimedio: una tabella dal simbolo alla procedura che sa trattare
quella forma. Un valutatore fatto così è un linguaggio che si allunga per righe, da fuori. Le
macro, in fondo, sono questo.

@bold{apply sceglie anche lui.} Le procedure sono di due specie: le primitive, che la macchina
sa eseguire da sé, e le composte, che hanno parametri e un corpo. Apply deve distinguerle, e le
distinguerà dal cartiglio: una procedura composta, nel nostro valutatore, sarà una lista che
comincia con il simbolo @tt{procedure}.

@bold{Racket etichetta tutto.} I predicati che usiamo dal primo capitolo leggono dei cartigli.

@esempio[(number? 42)
         (symbol? 'biacca)
         (pair? (make-circle 1))
         (procedure? car)
         (procedure? (circle 1))]

Ogni valore, in Racket, porta con sé la propria specie mentre il programma gira, ed è per
questo che @racket[(+ 1 'biacca)] si ferma con un errore invece di sommare a caso dei bit. Si
chiama @emph{tipizzazione dinamica}: il cartiglio viaggia con il barattolo, e lo si legge al
momento di aprirlo.

@bold{E si può leggere prima.} C'è un'altra possibilità: controllare tutti i cartigli
@emph{prima} che il programma parta, guardando soltanto il testo. Se il controllo passa, si sa
in anticipo che nessuno sommerà un punto a una frazione, e non c'è nemmeno bisogno di portarsi
dietro i cartigli. È la via dei tipi statici, ed è quella di bottega. Lì le specie di una
figura si dichiarano tutte insieme:

@racketblock[
  (data Shape
    (circle Nat)
    (rect Nat Nat))]

e la scelta si fa con una forma, @tt{match}, che ha un ramo per costruttore. Sembra il nostro
@racket[cond], con una differenza che cambia tutto: il ramo «figura sconosciuta» non c'è, e non
può esserci. Il controllore conosce l'elenco dei costruttori, e rifiuta un @tt{match} che ne
dimentichi uno. L'errore che noi scopriamo inciampando, là non si può scrivere.

Bottega conosce anche il rovescio della medaglia, ed è proprio la nostra tabella. Una
dichiarazione può essere lasciata @emph{aperta}, e allora ogni libreria vi aggiunge le sue
righe dove vive, come abbiamo fatto con il quadrato; in cambio, chi sceglie su un dato aperto
deve prevedere il caso «qualcos'altro», perché l'elenco non è mai finito. Il dilemma di righe e
colonne non si scioglie cambiando linguaggio. Lo si può solo dichiarare, e far controllare.

@section{Altrove}

@bold{Python}, come ogni linguaggio a oggetti, ha dato allo scambio di messaggi una sintassi.

@verbatim{
class Circle:
    def __init__(self, r): self.r = r
    def area(self):        return 3.14159 * self.r ** 2

class Rect:
    def __init__(self, w, h): self.w, self.h = w, h
    def area(self):           return self.w * self.h

[s.area() for s in [Circle(1), Rect(3, 4)]]
}

@tt{s.area()} è @racket[(shape 'area)]: si manda il messaggio @tt{area} a @tt{s}, e @tt{s}
risponde come sa. Si taglia per colonne, e infatti aggiungere una classe è facile, mentre
aggiungere un'operazione a tutte le classi esistenti, quando non sono nostre, non lo è.

@bold{Rust} ha preso l'altra strada, e con il controllo.

@verbatim{
enum Shape { Circle(f64), Rect(f64, f64) }

fn area(s: &Shape) -> f64 {
    match s {
        Shape::Circle(r)  => 3.14159 * r * r,
        Shape::Rect(w, h) => w * h,
    }
}
}

Dati con l'etichetta e scelta sull'etichetta, per righe. Se domani si aggiunge @tt{Square}
all'@tt{enum}, il compilatore indica uno per uno i @tt{match} che non lo trattano. È il ritocco
del quarto paragrafo, ma con qualcuno che tiene l'elenco dei posti da ritoccare.

In nessuno dei due i meccanismi sono costruiti con ciò che il linguaggio aveva già: sono parole
nuove, @tt{class}, @tt{enum}, @tt{match}. Qui li abbiamo fatti tutti e tre con coppie, simboli
e @racket[lambda]. Non è il modo più comodo di lavorare. È il modo di vedere di che cosa sono
fatti.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si aggiunga il triangolo rettangolo, dati i due cateti, a ciascuna delle tre versioni:
        con i @racket[cond], con la tabella, con i messaggi. Si contino, ogni volta, le
        procedure già esistenti che è stato necessario modificare.}

  @item{Si aggiunga a ciascuna delle tre versioni una nuova operazione, @racket[scale], che
        data una figura e un fattore restituisce la figura ingrandita. Si contino di nuovo le
        modifiche, e si confronti con l'esercizio precedente.}

  @item{Si mettano i cartigli alle frazioni e ai punti del capitolo 4, in modo che
        @racket[add-rat] rifiuti un punto con un messaggio comprensibile.}

  @item{Si scriva un punto del piano a scambio di messaggi, che sappia rispondere a
        @racket['x], a @racket['y] e a @racket['distance-from-origin].}

  @item{Il @racket[deriv] del capitolo scorso sceglie con un @racket[cond]. Lo si riscriva
        guidato dai dati: una tabella dal simbolo dell'operazione alla procedura che sa
        derivare un'espressione di quella specie. Poi si aggiunga la sottrazione senza toccare
        @racket[deriv].}

  @item{Si faccia lo stesso con @racket[calc], ma mettendo in tabella direttamente le
        procedure di Racket:
        @racketblock[
          (list (list '+ +) (list '* *) (list '- -))]
        Ora @racket[calc], davanti a una lista, cerca il simbolo in testa nella tabella, ottiene
        una procedura, valuta gli argomenti e la applica. Si confronti ciò che si è scritto con
        la regola del primo capitolo.}]

Gli esercizi 5 e 6 rielaborano il 2.73 di SICP; il 4, il 2.75.

@section[#:style 'unnumbered #:tag "fine-parte-2"]{Fine della seconda parte}

Il disegno è finito. Sappiamo incollare i dati, metterli in fila, dar loro un nome e
un'etichetta, e abbiamo scoperto che i programmi stessi sono dati di questa specie.

C'è una cosa che in sette capitoli non è mai accaduta, tolta una svista confessata poche pagine
fa: niente è mai cambiato. Ogni nome ha avuto un valore e se l'è tenuto; ogni espressione,
valutata due volte, ha dato due volte la stessa risposta. Per questo il modello di sostituzione
ha sempre funzionato: si poteva mettere un valore al posto di un nome perché il nome non
avrebbe cambiato idea.

Il mondo però cambia. Un conto in banca oggi ha un saldo e domani un altro, ed è lo stesso
conto. Per parlare di cose così bisogna far entrare nel linguaggio il tempo, e il tempo, quando
entra, si porta via la sostituzione.
