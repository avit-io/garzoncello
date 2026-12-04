#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "altrove"]{Altrove}

Nel 1505 Albrecht Dürer, che a Norimberga era già il primo incisore d'Europa, attraversò le
Alpi e si fermò a Venezia quasi due anni. Non aveva bisogno di imparare il mestiere. Voleva
vedere come lo facevano gli altri: il colore dei veneziani, e quella scienza della prospettiva
e delle proporzioni che in Germania arrivava solo per sentito dire. Andò a trovare Giovanni
Bellini, ormai vecchissimo, e scrisse a casa che era ancora il migliore. Scrisse anche,
pensando al ritorno: «Come gelerò, dopo questo sole».

Tornò, e non divenne un pittore veneziano. Ma dopo Venezia guardava la propria bottega sapendo
quali delle sue abitudini erano necessità del mestiere e quali soltanto usanze di Norimberga.
È la sola ragione seria per viaggiare, ed è la ragione di questo capitolo.

Per undici capitoli abbiamo chiuso con una pagina intitolata «Altrove». Ora che possediamo la
macchina, e sappiamo che le differenze fra linguaggi sono manopole su un pannello, facciamo il
giro per intero. Le tappe sono quattro, Python, JavaScript, Go e Haskell, ma l'itinerario non
va per paesi: va per domande. Sono le domande a cui ogni linguaggio deve dare una risposta, lo
sappia o no chi lo ha progettato.

@section{Tutto ha un valore?}

Nella nostra macchina, @racket[m-eval] restituisce un valore per qualunque cosa le si dia. Non
esiste un pezzo di programma che non valga niente. Da questo discende che ogni pezzo può stare
dentro un altro.

Quasi tutti i linguaggi tracciano invece un confine: da una parte le @emph{espressioni}, che
hanno un valore, dall'altra le @emph{istruzioni}, che fanno qualcosa e basta. Scegliere,
ripetere, assegnare stanno di solito dalla seconda parte.

@verbatim{
x = if a > b: a else: b          # Python: errore di sintassi
x = a if a > b else b            # serve un secondo costrutto, fatto apposta
}

Go il secondo costrutto non l'ha voluto, e chi sceglie fra due valori scrive così:

@verbatim{
var x int
if a > b {
    x = a
} else {
    x = b
}
}

Si noti che cosa è servito: un nome dichiarato vuoto e poi riempito. Il confine fra
espressioni e istruzioni spinge verso l'assegnamento anche dove non ce ne sarebbe bisogno, e
dunque verso il capitolo 8 con tutti i suoi costi.

Dall'altra parte del confine stanno Haskell e Rust, che su questo hanno scelto come Lisp.

@verbatim{
x = if a > b then a else b                -- Haskell
let x = if a > b { a } else { b };        // Rust
}

La conseguenza più visibile l'abbiamo già incontrata: la @tt{lambda} di Python può contenere
una sola espressione, e quindi né un @tt{if} vero né un ciclo. Non è una dimenticanza. È il
confine che passa di lì.

@section{Chi decide quando?}

Al capitolo 9 si è visto che le forme speciali sono i punti in cui un linguaggio decide del
tempo: che cosa valutare, e quando. Tutti i linguaggi ne hanno. Anche i più severi, quelli che
valutano sempre tutti gli argomenti prima di chiamare, fanno eccezione per i connettivi logici.

@esempio[(and #f (/ 1 0))
         (or #t (/ 1 0))]

@verbatim{
False and 1/0            # False, in Python: la divisione non avviene
ok && costly()          // Go, JavaScript: se ok è falso, costly non viene chiamata
}

@tt{and}, @tt{&&}, @tt{if}, @tt{while}: in ogni linguaggio c'è un piccolo elenco di parole che
non seguono la regola degli argomenti. La differenza è chi tiene l'elenco. In Python, in Go, in
JavaScript è chiuso: lo ha scritto chi ha progettato il linguaggio, e chi programma non può
aggiungervi una riga. Se manca una forma, la si aspetta dalla prossima versione.

Haskell scioglie il problema dalla radice: rimandando tutti gli argomenti, come la nostra
macchina pigra, non ha bisogno di forme speciali per decidere del tempo, e chiunque può
scrivere un @tt{if} come funzione. Il prezzo lo conosciamo.

Lisp tiene la regola severa, e apre l'elenco.

@section{Si può aggiungere una forma?}

Al capitolo 10 abbiamo insegnato @racket[let] alla nostra macchina scrivendo una procedura,
@racket[let->application], che riceveva un pezzo di programma e ne restituiva un altro. Per
farlo abbiamo dovuto riaprire @racket[m-eval]. Racket offre la stessa cosa a chi programma,
senza riaprire niente.

@esempio[(define-syntax-rule (new-if question then-value else-value)
           (cond [question then-value]
                 [else else-value]))
         (new-if (< 1 2) 10 (/ 1 0))]

@racket[define-syntax-rule] definisce una @emph{macro}. Dice: dove nel programma compare una
lista di questa forma, la si riscriva in quest'altra, @emph{prima} di valutare qualunque cosa.
@racket[(new-if (< 1 2) 10 (/ 1 0))] non viene mai applicata, perché non è una procedura: viene
sostituita dal @racket[cond] corrispondente, e la divisione per zero finisce in un ramo che
nessuno valuta.

È la terza volta che @racket[new-if] compare in questo libro. All'esercizio 4 del primo
capitolo, scritta come procedura, falliva. Al capitolo 11 funzionava, ma in un altro
linguaggio, con gli argomenti rimandati. Qui funziona nel linguaggio di sempre, perché non è
più una procedura: è una riga aggiunta all'elenco delle forme speciali, da noi.

Lo stesso vale per il debito del capitolo 9. Là si era detto che un @tt{cons-stream} capace di
nascondere la @racket[lambda] non si poteva scrivere come procedura. Come macro, sì.

@esempio[(define-syntax-rule (cons-stream head tail)
           (cons head (lambda () tail)))
         (define (evens-from n)
           (cons-stream n (evens-from (+ n 2))))
         (take (evens-from 0) 6)]

E se al linguaggio manca un ciclo, lo si fabbrica. Python ha @tt{while} perché qualcuno lo ha
messo nella grammatica; qui sono sette righe.

@esempio[(define-syntax-rule (while condition body)
           (let ()
             (define (loop)
               (if condition
                   (begin body (loop))
                   'done))
             (loop)))
         (define i 0)
         (define total 0)
         (while (< i 5)
           (begin (set! total (+ total i))
                  (set! i (+ i 1))))
         total]

Tutto questo è possibile per la ragione del capitolo 6. Una macro è una procedura da programmi
a programmi, e dove un programma è una lista, scriverla non chiede attrezzi che non si abbiano
già.

Altrove la stessa idea esiste, e costa secondo quanto il programma è lontano dall'essere un
dato.

@bold{C} ha un preprocessore che lavora sul testo, prima che il testo sia un programma.

@verbatim{
#define SQUARE(x) x * x
SQUARE(1 + 2)            /* diventa 1 + 2 * 1 + 2, cioè 5 */
}

Il guaio è tutto lì: si sono incollati dei caratteri, e le precedenze hanno ricomposto un
albero diverso da quello voluto. In Lisp l'argomento di una macro è un ramo, e resta un ramo.

@bold{Rust} ha macro vere, che lavorano su alberi e non su testo, dichiaratamente ispirate a
quelle di Scheme; per scriverle si impara un piccolo linguaggio a parte. @bold{Haskell} ne ha
come estensione. @bold{Python}, @bold{JavaScript} e @bold{Go} non ne hanno: chi vuole
generare codice lo fa con programmi esterni, fuori dal linguaggio.

E c'è un punto in cui Racket va oltre tutti. Se si possono aggiungere forme, e se si può
sostituire il lettore che trasforma il testo in liste, allora si può costruire @emph{un
linguaggio intero} come una libreria. È ciò che dichiara la prima riga di ogni file Racket:
@tt{#lang racket} dice in quale linguaggio è scritto ciò che segue. Bottega è fatto così: è
@tt{#lang bottega}, una libreria Racket. La strada da qui a là non esce mai da ciò che abbiamo
imparato.

@section{Dove vivono i nomi?}

La regola lessicale ha vinto dappertutto, ma ogni linguaggio conserva qualche angolo in cui le
cose vanno diversamente, e sono gli angoli dove ci si fa male.

@bold{Python} apre un registro per ogni funzione, non per ogni blocco.

@verbatim{
def f():
    if True:
        y = 1
    return y             # 1: l'if non ha aperto nessun registro
}

E distingue leggere da assegnare: un nome assegnato dentro una funzione è creato lì, a meno di
dichiararlo @tt{nonlocal} o @tt{global}. Sono regole da ricordare, perché non discendono da
niente.

@bold{JavaScript} ha avuto per vent'anni soltanto @tt{var}, con la stessa regola di Python, e
la trappola del capitolo 8:

@verbatim{
var fs = [];
for (var i = 0; i < 3; i++) fs.push(() => i);
fs.map(f => f())         // [3, 3, 3]
}

Con @tt{let}, arrivato nel 2015, ogni giro del ciclo apre un registro suo, e il risultato è
@tt{[0, 1, 2]}. In più JavaScript ha un nome che segue la regola @emph{dinamica}, ed è il più
usato di tutti:

@verbatim{
const account = { balance: 100, show() { return this.balance; } };
account.show()           // 100
const f = account.show;
f()                      // undefined, o un errore: this non è più account
}

@tt{this} non vale ciò che valeva dove la funzione è stata scritta, ma ciò che decide chi la
chiama. È il @racket[d-apply] del capitolo scorso, per un nome solo. Generazioni di
programmatori ci hanno perso pomeriggi senza sapere che stavano girando una manopola.

@bold{Go} è lessicale e apre un registro a ogni blocco, senza eccezioni. Aveva però anche lui
la trappola del ciclo, e nel 2024, con la versione 1.22, ha cambiato il significato del
linguaggio per toglierla: ora ogni giro ha la sua variabile. Un cambiamento così, in un
linguaggio che della stabilità ha fatto una bandiera, dice quanto quella trappola costasse.

@section{Che cosa costa una chiamata?}

Al capitolo 2 si è visto che in Scheme una chiamata in coda non consuma memoria, e che per
questo il ciclo non è un costrutto. È una garanzia scritta nella definizione del linguaggio, e
altrove è rara.

@bold{Python} non la dà, per scelta dichiarata: chi l'ha progettato ha spiegato che preferisce
conservare la traccia di ogni chiamata, perché aiuta a trovare gli errori. @bold{Go} non la dà.
@bold{JavaScript} l'ha messa nello standard del 2015, e dieci anni dopo un solo motore la
rispetta. @bold{Haskell}, che rimanda tutto, pone la questione in altri termini, ma i cicli li
scrive anche lui come chiamate.

Dove la garanzia manca, servono @tt{for} e @tt{while}, e servono come parole della grammatica.
È un'altra riga dell'elenco chiuso.

@section{Dove sta il tempo?}

Sul capitolo 8 i linguaggi si dividono meno di quanto dovrebbero: quasi tutti partono
dall'assegnamento e non ne segnalano il costo. Le eccezioni sono istruttive.

Scheme lo permette, e lo marca con un punto esclamativo. @bold{Rust} lo permette, ma un nome è
immutabile se non si dichiara il contrario, e il compilatore vieta di condividere ciò che
qualcuno può modificare. @bold{Haskell} non lo ha. In @bold{JavaScript} @tt{const} impedisce
di riassegnare il nome, ma non di modificare ciò a cui rimanda: protegge il cartellino, non il
barattolo.

@section{Quando si leggono le etichette?}

Al capitolo 7 si è detto che ogni valore di Racket porta con sé la propria specie, e che la si
legge al momento dell'uso.

@esempio[(eval:error (+ 1 "due"))]

L'errore c'è, ed è chiaro; ma arriva quando il programma gira, e soltanto se passa di lì.
@bold{Python} e @bold{JavaScript} fanno come Racket. JavaScript in più, davanti a due specie
che non vanno d'accordo, spesso preferisce convertire invece di fermarsi: @tt{1 + "2"} fa
@tt{"12"}.

@bold{Go} e @bold{Haskell} leggono le etichette @emph{prima}, nel momento che al capitolo
scorso abbiamo chiamato analisi: un programma che somma un numero a un testo non parte. Fra i
due c'è però molta distanza. Go controlla le specie, ma non ha un modo di dichiarare «una
figura è un cerchio oppure un rettangolo, e nient'altro»; chi sceglie sulla specie non viene
avvertito se dimentica un caso. Haskell sì:

@verbatim{
data Shape = Circle Double | Rect Double Double

area :: Shape -> Double
area (Circle r) = pi * r * r
area (Rect w h) = w * h
}

Sono i dati con il cartiglio e la scelta per righe del capitolo 7, con un controllore che
conosce l'elenco dei costruttori e segnala il caso mancante. E i tipi, qui, non vanno nemmeno
scritti tutti: il compilatore li ricava da sé, con un procedimento che Robin Milner mise a
punto negli anni Settanta per un altro linguaggio, ML, da cui Haskell e Rust discendono
entrambi.

Questa è la manopola che ci interessa di più, e ha molte più posizioni di due. Quanto si può
sapere di un programma leggendolo soltanto? Che non somma numeri a testi, certo. Che tratta
tutti i casi. E poi? Che una lista non è vuota quando se ne chiede il primo elemento? Che un
calcolo finisce? Che un prelievo non porta mai il saldo sotto zero? Haskell alle ultime tre
domande non risponde. Ci sono linguaggi che rispondono, e bottega è uno di quelli. È
l'argomento della sesta parte del libro.

@section{Il programma è un dato?}

L'ultima domanda è quella che divide Lisp da tutti gli altri insieme. Python, JavaScript, Go e
Haskell hanno una grammatica ricca, e un programma, per diventare un albero, deve passare da un
analizzatore; l'albero che ne esce è fatto di oggetti che non somigliano né al testo né ai dati
di tutti i giorni. In Lisp il programma è scritto nella notazione delle liste, e l'analizzatore
è un apostrofo.

Lo si paga in parentesi, e lo si è visto rendere tre volte: il valutatore in una pagina, la
derivata simbolica, le macro.

@section{La tavola}

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{}                          @bold{Racket}    @bold{Python}  @bold{JavaScript} @bold{Go}     @bold{Haskell})
        (list "tutto è espressione"            "sì"             "no"           "no"              "no"          "sì")
        (list "forme nuove da chi programma"   "sì"             "no"           "no"              "no"          "in parte")
        (list "argomenti valutati"             "subito"         "subito"       "subito"          "subito"      "quando servono")
        (list "nomi"                           "lessicali"      "per funzione" "lessicali, più this" "lessicali" "lessicali")
        (list "chiamata in coda garantita"     "sì"             "no"           "sulla carta"     "no"          "sì")
        (list "assegnamento"                   "sì, segnalato"  "sì"           "sì"              "sì"          "no")
        (list "etichette lette"                "mentre gira"    "mentre gira"  "mentre gira"     "prima"       "prima")
        (list "il programma è un dato"         "sì"             "no"           "no"              "no"          "no"))]

Non è una classifica. Ogni «no» della tavola è una scelta fatta da persone capaci, per ragioni
che di solito reggono: Go rinuncia a quasi tutto per restare piccolo e leggibile da chiunque in
un pomeriggio, e ci riesce. La tavola serve ad altro. Serve a vedere che queste sono
@emph{scelte}, e che quando un linguaggio ci impone un'abitudine possiamo chiederci su quale
riga stia.

@section{Che cosa ha viaggiato}

Si potrebbe leggere questo capitolo come la storia di un linguaggio rimasto solo. È il
contrario. Molte cose che oggi paiono ovvie in ogni linguaggio sono nate in Lisp fra il 1958 e
il 1960, e hanno viaggiato così bene che nessuno ricorda più da dove vengono.

@itemlist[
  @item{L'@tt{if} che ha un valore: le espressioni condizionali sono un'invenzione di
        McCarthy.}
  @item{La memoria che si libera da sé. Il primo raccoglitore di rifiuti fu scritto per Lisp,
        perché un linguaggio che fabbrica coppie a ogni passo non poteva chiedere a chi
        programma di restituirle una per una.}
  @item{Le procedure come valori, e più tardi, con Scheme, le chiusure.}
  @item{Il prompt: scrivere un'espressione e avere subito la risposta.}
  @item{I valori che portano la propria etichetta.}]

Python e JavaScript, per chi li guarda da qui, sono Lisp a cui è stata data una sintassi
consueta, e tolta la possibilità di trattare il programma come un dato. Quello è il solo pezzo
che non ha viaggiato, insieme alle macro che ne dipendono, perché non si può portare via senza
portarsi via anche le parentesi.

E il viaggio è andato anche nell'altro senso. Dalla famiglia di ML Lisp ha imparato a leggere
le etichette prima: Racket ha un suo dialetto tipizzato, e ci sono Lisp, come quello a cui
questo libro conduce, in cui i tipi sono il cuore. Dürer portò a Norimberga la prospettiva, e
lasciò in Italia le sue stampe, che vi furono copiate per decenni.

@section[#:tag "altrove-controluce"]{In controluce: la macchina e ciò che viene prima}

Si rilegga l'elenco delle domande pensando alla pagina del capitolo 10.

Alcune riguardano @bold{eval}: se restituisce un valore per ogni forma, quali forme tratta a
parte. Altre riguardano @bold{apply}: a quale ambiente rimanda il registro, se gli argomenti
arrivano calcolati o promessi. Ma le ultime, le macro e i tipi, non riguardano né l'uno né
l'altro. Riguardano ciò che accade @emph{prima} che eval cominci.

È la lezione di @racket[analyze], generalizzata. Fra il testo e l'esecuzione c'è spazio per
altri passaggi: uno che riscrive il programma, ed è l'espansione delle macro; uno che lo
controlla, ed è l'analisi dei tipi; uno che lo traduce in qualcosa di più vicino alla macchina
di ferro, ed è la compilazione. Un linguaggio moderno è la nostra pagina, con davanti una fila
di questi passaggi.

Ne restano due da vedere. Quello che traduce verso il basso, e ci dirà finalmente su che cosa
poggia la ricorsione: è il prossimo capitolo. E quello che controlla, a cui è dedicata tutta
la sesta parte.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scriva con @racket[define-syntax-rule] una forma @racket[unless], che valuta il
        corpo soltanto se la condizione è falsa. Poi si provi a scriverla come procedura, e si
        trovi un esempio in cui le due si comportano diversamente.}

  @item{Si scriva una macro @racket[swap!] che scambia i valori di due nomi. Perché non può
        essere una procedura? (Si pensi a che cosa riceve una procedura, secondo il modello ad
        ambienti.)}

  @item{Si scriva una macro @racket[my-or] di due argomenti che valuta il primo una volta sola
        e, se è vero, restituisce quel valore; altrimenti valuta il secondo. Servirà un nome
        temporaneo. Poi la si usi in un programma che ha già un nome uguale a quello
        temporaneo. Che cosa succede? Racket qui fa qualcosa che il preprocessore del C non fa,
        e si chiama @emph{igiene}.}

  @item{Si aggiunga @racket[while] alla macchina del capitolo 10, come forma derivata. Di che
        cosa c'è bisogno, oltre alla traduzione?}

  @item{Si prenda un linguaggio che si conosce bene e non compare nella tavola, e se ne compili
        la colonna. Per ogni riga in cui la risposta non è ovvia, si scriva un programma di
        tre righe che la decide.}

  @item{Con il modello ad ambienti del capitolo 8, si disegni che cosa è cambiato in Go fra la
        versione 1.21 e la 1.22 per un ciclo che raccoglie tre chiusure.}

  @item{Si trovi, nel linguaggio che si usa per lavoro, una regola che si è sempre seguita
        senza chiedersi perché, e si dica su quale riga della tavola sta.}]
