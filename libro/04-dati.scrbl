#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "dati"]{Che cos'è un dato}

Una tavola dipinta del Trecento è fatta a strati. Sotto c'è il legno, stagionato e piallato.
Sul legno una tela incollata, perché le commessure non si aprano. Sulla tela il gesso grosso,
poi il gesso sottile, steso in molte mani e raschiato finché è liscio come avorio. Solo allora
arriva il pittore, e il pittore lavora sul gesso: del legno non sa niente e non deve sapere
niente. Se il legnaiolo cambia essenza, il dipinto non se ne accorge.

Chi ha preparato ogni strato lo ha consegnato finito a quello che veniva dopo, e in questo modo
un'opera troppo grande per una testa sola è diventata una fila di lavori che una testa può
tenere. Con le procedure lo abbiamo già fatto: chi usa @racket[square-root] non guarda dentro
@racket[fixed-point]. In questo capitolo lo facciamo con i dati, e lungo la strada ci toccherà
rispondere a una domanda che pare oziosa: che cosa sia, alla fine, un dato.

@section{Numeri che vanno in due}

Una frazione è fatta di due numeri che non hanno senso separati. Se volessimo sommare frazioni
con ciò che sappiamo, dovremmo portare in giro numeratori e denominatori sciolti, quattro
argomenti per una somma, e ricordarci noi quali vanno insieme. Diventerebbe presto illeggibile.

Racket in realtà le frazioni le conosce già, l'abbiamo visto al primo capitolo. Le ricostruiamo
lo stesso, come si smonta un orologio: per vedere com'è fatto.

Cominciamo dalla fine. Facciamo finta di avere già tre procedure, senza chiederci come siano
scritte:

@itemlist[
  @item{@racket[(make-rat n d)] costruisce la frazione con numeratore @racket[n] e denominatore
        @racket[d];}
  @item{@racket[(numer x)] restituisce il numeratore della frazione @racket[x];}
  @item{@racket[(denom x)] ne restituisce il denominatore.}]

La prima si chiama @emph{costruttore}, le altre due @emph{selettori}. Con queste, le regole
delle frazioni imparate a scuola si trascrivono.

@esempio[(define (add-rat x y)
           (make-rat (+ (* (numer x) (denom y))
                        (* (numer y) (denom x)))
                     (* (denom x) (denom y))))
         (define (mul-rat x y)
           (make-rat (* (numer x) (numer y))
                     (* (denom x) (denom y))))
         (define (equal-rat? x y)
           (= (* (numer x) (denom y))
              (* (numer y) (denom x))))]

Racket le ha accettate, benché @racket[make-rat] non esista ancora: un nome viene cercato quando
serve, non quando lo si scrive. Abbiamo programmato con dei desideri. È un modo di lavorare
serio, e forse il più utile che questo libro possa insegnare: scrivere prima la parte alta,
usando gli attrezzi che si vorrebbero avere, e fabbricarli dopo. Chi comincia dal basso
fabbrica spesso attrezzi che poi non servono.

@section{La colla}

Ora i desideri vanno esauditi, e per farlo serve qualcosa che tenga insieme due valori. Il
linguaggio offre una colla sola.

@esempio[(define p (cons 1 2))
         p
         (car p)
         (cdr p)]

@racket[cons] costruisce una @emph{coppia}; @racket[car] ne restituisce la prima metà,
@racket[cdr] la seconda. La coppia si scrive con un punto in mezzo. (Al prompt, Racket
antepone alle coppie un apostrofo, @tt{'(1 . 2)}. In queste pagine gli abbiamo chiesto di non
farlo: l'apostrofo ha un significato, e lo incontreremo al capitolo 6.)

I due nomi sono un fossile. Sull'IBM 704, la macchina su cui Lisp nacque nel 1958, una parola di
memoria aveva una parte detta @italic{address} e una detta @italic{decrement}: @tt{car} era
«Contents of the Address part of Register», @tt{cdr} «Contents of the Decrement part of
Register». La macchina è al museo da più di mezzo secolo; i nomi sono rimasti, come certe vie che si
chiamano ancora dal mestiere che non vi si fa più. @tt{cdr} si pronuncia, più o meno, «cùder».

Una coppia è un valore come gli altri: ha un nome, si passa, si restituisce. E può stare dentro
un'altra coppia.

@esempio[(define z (cons (cons 1 2) (cons 3 4)))
         (car (car z))
         (cdr (car z))
         (car (cdr z))]

Questo è tutto. Con una colla che attacca due cose, e la possibilità che una delle due sia a sua
volta un incollaggio, si costruisce qualunque struttura: lo vedremo dal prossimo capitolo in
poi. Per ora ci basta una coppia sola.

@section{I desideri esauditi}

@esempio[(define (make-rat n d) (cons n d))
         (define (numer x) (car x))
         (define (denom x) (cdr x))]

@esempio[(define one-half (make-rat 1 2))
         (define one-third (make-rat 1 3))
         (add-rat one-half one-third)
         (mul-rat one-half one-third)
         (equal-rat? (make-rat 2 4) one-half)]

Cinque sesti, un sesto. Funziona al primo colpo, perché la parte difficile era già scritta e non
sapeva niente delle coppie.

C'è però un'imperfezione.

@esempio[(add-rat one-third one-third)]

Sei noni sono due terzi, ma non ridotti. Il rimedio è dividere numeratore e denominatore per il
loro massimo comun divisore, e quello lo abbiamo dal capitolo 2: Euclide torna utile dopo
ventitré secoli e due capitoli.

@esempio[(define (make-rat n d)
           (let ([g (euclid n d)])
             (cons (/ n g) (/ d g))))
         (add-rat one-third one-third)]

Si guardi che cosa @emph{non} abbiamo toccato: @racket[add-rat], @racket[mul-rat],
@racket[equal-rat?]. Il difetto stava in un punto solo, e lì è stato corretto.

@section{Le barriere}

Disegniamo gli strati della nostra tavola.

@verbatim{
        programmi che usano le frazioni
  ──────────────────────────────────────────
        add-rat   mul-rat   equal-rat?
  ──────────────────────────────────────────
        make-rat   numer   denom
  ──────────────────────────────────────────
        cons   car   cdr
  ──────────────────────────────────────────
        comunque siano fatte le coppie
}

Ogni riga orizzontale è una @emph{barriera di astrazione}. Chi sta sopra una riga usa soltanto
le procedure che stanno immediatamente sotto, e ignora il resto. @racket[add-rat] non chiama mai
@racket[car]: chiede il numeratore a @racket[numer], e come @racket[numer] lo trovi non la
riguarda.

La disciplina non è imposta da nessuno. Niente ci impedisce di scrivere @racket[(car x)] dentro
@racket[add-rat], e funzionerebbe. Ma il giorno in cui cambiassimo idea su come è fatta una
frazione dovremmo andare a cercare tutti i @racket[car] sparsi per il programma, e chiederci di
ciascuno se parla di una frazione o di altro.

E cambiare idea capita. Si potrebbe, per esempio, non ridurre la frazione quando la si
costruisce, ma ogni volta che se ne chiede una parte:

@racketblock[
  (define (make-rat n d) (cons n d))
  (define (numer x)
    (let ([g (euclid (car x) (cdr x))])
      (/ (car x) g)))
  (define (denom x)
    (let ([g (euclid (car x) (cdr x))])
      (/ (cdr x) g)))]

Quale delle due convenga dipende dall'uso: se si costruiscono molte frazioni e se ne guardano
poche, la seconda; altrimenti la prima. Il punto è che la scelta si può rimandare, e disfare.
Sopra la barriera nessuno se ne accorge, come il pittore non si accorge del legno.

@section{Che cos'è, allora, un dato}

Abbiamo detto che una frazione è «ciò che @racket[make-rat] costruisce e che @racket[numer] e
@racket[denom] smontano». Ma non tre procedure qualunque vanno bene. Devono mantenere un patto:

@nested[#:style 'inset]{
  se @racket[x] è @racket[(make-rat n d)], allora @racket[(numer x)] diviso @racket[(denom x)]
  è uguale a @racket[n] diviso @racket[d].}

Tutto qui. Una frazione è qualunque cosa mantenga questo patto, e di che cosa sia fatta, sotto,
non fa parte della definizione. Un dato è un costruttore, dei selettori, e la legge che li lega.

Si dirà: va bene per le frazioni, che sono costruite sopra le coppie. Ma le coppie, almeno loro,
saranno una cosa vera, un pezzo di memoria. Vediamo. Qual è il patto delle coppie?

@nested[#:style 'inset]{
  @racket[(car (cons x y))] è @racket[x], e @racket[(cdr (cons x y))] è @racket[y].}

Non chiede altro. E allora ecco tre procedure che lo mantengono. Le chiamiamo con la k, per non
calpestare quelle vere.

@esempio[(define (kons x y)
           (lambda (which)
             (if (= which 0) x y)))
         (define (kar z) (z 0))
         (define (kdr z) (z 1))]

@esempio[(define q (kons 1 2))
         (kar q)
         (kdr q)
         (kar (kdr (kons 1 (kons 2 3))))]

Conviene fermarsi un momento, perché è uno dei passaggi più strani del libro. Qui non c'è
nessuna coppia. @racket[kons] restituisce una procedura, una chiusura come quelle del capitolo
scorso, che si ricorda @racket[x] e @racket[y] perché è nata dove quei nomi avevano un valore.
@racket[kar] non apre niente: fa una domanda a quella procedura, e la procedura risponde.
Eppure il patto è mantenuto, e dunque queste @emph{sono} coppie. Chi sta sopra la barriera non
ha modo di distinguerle dalle altre, e tutta l'aritmetica delle frazioni vi girerebbe sopra
senza cambiare una riga.

Avevamo cominciato il libro con due generi di cose che parevano ben distinti: i dati, che
stanno fermi, e le procedure, che fanno. Al capitolo scorso le procedure sono diventate valori
da portare in giro come dati. Ora i dati si rivelano fabbricabili con sole procedure. Il confine
c'è ancora, ma è una convenzione nostra, non una proprietà della materia.

Racket, sia chiaro, non costruisce le coppie così: usa due caselle di memoria, perché costa
meno. Però potrebbe, e saperlo cambia il modo di guardare a tutto il resto.

@section[#:tag "dati-controluce"]{In controluce: niente di nuovo nella macchina}

Per introdurre le procedure come valori, al capitolo scorso, abbiamo dovuto dare a @bold{eval}
una forma speciale in più, @racket[lambda]. Per introdurre i dati non le diamo niente.
@racket[cons], @racket[car] e @racket[cdr] sono procedure ordinarie: eval valuta i loro
argomenti, @bold{apply} le applica, come fa con @racket[+]. L'intero mondo dei dati composti
entra nel linguaggio senza che le due regole se ne accorgano.

Ed è per questo che il valutatore, quando lo scriveremo, sarà così corto. Non avrà un capitolo
sui numeri, uno sulle frazioni, uno sulle liste: avrà le sue due regole, e un elenco di
procedure primitive ricevute dal basso. Che quelle primitive siano caselle di memoria o
chiusure, a lui è indifferente: sta sopra la barriera.

C'è di più. Il valutatore stesso dovrà rappresentare delle cose: una procedura con i suoi
parametri e il suo corpo, un registro di nomi e valori. Le rappresenterà con coppie, e le
terrà dietro costruttori e selettori esattamente come abbiamo fatto con le frazioni:
@tt{make-procedure}, @tt{procedure-parameters}, @tt{procedure-body}. Il mestiere di questo
capitolo è quello con cui si costruisce la macchina.

E una parola che guarda più lontano. «Un dato è ciò che i suoi costruttori introducono, e ciò
che se ne può fare lo dicono i selettori»: quando, alla fine del percorso, arriveremo ai tipi,
ritroveremo questa frase quasi identica, con @emph{introduzione} ed @emph{eliminazione} al
posto di costruttore e selettore. Là il patto non sarà più una promessa fra gentiluomini: lo
controllerà la macchina.

@section{Altrove}

Negli altri linguaggi dichiarare un dato è un costrutto a sé, con la sua sintassi. In Python:

@verbatim{
class Rat:
    def __init__(self, n, d):
        self.numer = n
        self.denom = d

x = Rat(1, 2)
x.numer            # 1
}

@tt{Rat(1, 2)} è il costruttore, @tt{x.numer} il selettore: le idee sono le stesse. La
differenza è che qui il selettore @emph{è} il nome del campo. Chi scrive @tt{x.numer} sa come
la frazione è fatta dentro, e se un giorno si decidesse di ridurla al momento della lettura
bisognerebbe ricorrere a un meccanismo apposito, le @tt{property}, per far sembrare un campo
ciò che è diventato un calcolo. La barriera, in Python, va aggiunta dopo; con costruttore e
selettori scritti come procedure c'è dal primo giorno.

Anche Racket ha un costrutto per dichiarare i dati, e nel lavoro di tutti i giorni si usa quello:

@racketblock[
  (struct rat (numer denom))]

Questa riga fabbrica da sola @racket[rat], @racket[rat-numer] e @racket[rat-denom]: un
costruttore e due selettori, cioè l'interfaccia che abbiamo scritto a mano. È una comodità
sopra un'idea che ora conosciamo, e d'ora in poi, vedendola, sapremo che cosa c'è sotto.

Quanto alla coppia nuda, quasi tutti ne hanno una parente: in Python la tupla @tt{(1, 2)}, con
@tt{t[0]} e @tt{t[1]} al posto di @racket[car] e @racket[cdr]. Ciò che altrove non si trova è
l'abitudine di costruirci sopra tutto il resto, programmi compresi.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si scrivano @racket[sub-rat] e @racket[div-rat]. Quante righe sotto la seconda barriera
        è stato necessario toccare?}

  @item{@racket[(make-rat 1 -2)] dà una frazione con il segno al denominatore. Si corregga
        @racket[make-rat] in modo che il denominatore sia sempre positivo, e il segno stia al
        numeratore.}

  @item{Un punto del piano è una coppia di coordinate; un segmento è una coppia di punti. Si
        scrivano @racket[make-point], @racket[x-point], @racket[y-point], poi
        @racket[make-segment], @racket[start-segment], @racket[end-segment], e infine
        @racket[midpoint], che dato un segmento ne restituisce il punto medio. Si disegnino le
        barriere.}

  @item{Si rappresentino i rettangoli con i lati paralleli agli assi, e si scrivano
        @racket[perimeter] e @racket[area]. Poi si cambi rappresentazione (per esempio: da due
        vertici opposti a un vertice, una larghezza e un'altezza) senza toccare né
        @racket[perimeter] né @racket[area]. Se non ci si riesce, la barriera era nel posto
        sbagliato.}

  @item{Ecco un'altra coppia fatta di procedure, più asciutta di quella del testo.
        @racketblock[
          (define (kons x y)
            (lambda (m) (m x y)))
          (define (kar z)
            (z (lambda (a b) a)))]
        Si verifichi con il modello di sostituzione che @racket[(kar (kons 1 2))] vale 1. Poi si
        scriva @racket[kdr]. Questa è la coppia come la costruì Church, in un calcolo dove non
        c'era nemmeno @racket[if].}

  @item{Si mostri che una coppia di numeri naturali @italic{a} e @italic{b} si può rappresentare
        con un numero solo, 2@superscript{a} · 3@superscript{b}, scrivendo @racket[cons],
        @racket[car] e @racket[cdr] di conseguenza (con altri nomi). Che cosa garantisce che il
        patto sia mantenuto?}]

Gli esercizi 2, 3, 4, 5 e 6 vengono da SICP (2.1–2.5).
