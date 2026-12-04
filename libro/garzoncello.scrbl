#lang scribble/manual
@; Il libro: nix build .#site. Ogni esempio è valutato mentre il sito si costruisce (lib.rkt).

@title{Garzoncello}

Nelle botteghe del Quattrocento il garzoncello era l'ultimo arrivato. Non toccava il pennello:
macinava i colori, preparava le tavole, guardava. Cennino Cennini, che scrisse il manuale del
mestiere, gli chiedeva anni di questo lavoro prima di lasciarlo dipingere. Non era una punizione. Chi
ha macinato l'azzurro sa di che cosa è fatto, e quando poi lo stende non gli chiede quello che
non può dare.

Questo libro è un apprendistato dello stesso genere, e il maestro è un altro libro:
@italic{Structure and Interpretation of Computer Programs}, di Harold Abelson e Gerald Jay
Sussman, che tutti chiamano SICP. Ne segue il percorso con passo più corto, fermandosi dove di
solito si inciampa, e alla fine prende una strada sua, verso
@hyperlink["https://github.com/avit-io/bottega"]{bottega}.

@section[#:tag "a-chi" #:style (quote unnumbered)]{A chi è rivolto}

A chi sa già programmare in qualche linguaggio e sospetta che ci sia dell'altro. Non serve
conoscere Lisp, e nemmeno la matematica oltre quella della scuola. Serve la pazienza di scrivere
gli esempi invece di leggerli soltanto: un'espressione battuta con le proprie mani insegna più di
dieci guardate.

Il linguaggio è @hyperlink["https://racket-lang.org"]{Racket}, un discendente dello Scheme di
SICP. Ogni esempio di queste pagine è stato valutato da Racket mentre il libro veniva costruito:
la risposta che si legge sotto una riga è quella che la macchina ha dato davvero.

@section[#:tag "percorso" #:style (quote unnumbered)]{Il percorso}

I capitoli si scrivono uno alla volta; quelli senza collegamento devono ancora nascere.

@bold{I. Macinare i colori}

@itemlist[#:style 'ordered
  @item{@seclink["espressioni"]{@italic{Espressioni.}} Valori, combinazioni, nomi. Valutare è sostituire.}
  @item{@seclink["processi"]{@italic{Procedure e processi.}} La procedura è il testo, il processo è ciò che accade
        quando lo si esegue: ricorsione, iterazione, e quanto costano.}
  @item{@seclink["valori"]{@italic{Procedure come valori.}} @racket[lambda], le procedure che ricevono e
        restituiscono procedure, le chiusure.}]

@bold{II. Il disegno}

@itemlist[
  @item{4. @seclink["dati"]{@italic{Che cos'è un dato.}} Le coppie, le barriere di astrazione, e un @racket[cons]
        fatto di sole procedure.}
  @item{5. @seclink["liste"]{@italic{Liste e sequenze.}} @racket[map], @racket[filter] e @racket[foldr] come
        interfacce su cui ci si accorda.}
  @item{6. @seclink["codice"]{@italic{Il codice è dato.}} @racket[quote], i simboli, la derivazione simbolica: il
        punto in cui Lisp si separa dagli altri linguaggi.}
  @item{7. @seclink["etichette"]{@italic{Dati con l'etichetta.}} Scegliere secondo il tipo, operazioni generiche.}]

@bold{III. Il tempo}

@itemlist[
  @item{8. @seclink["assegnamento"]{@italic{Assegnamento.}} Che cosa si guadagna e che cosa si perde quando un nome può
        cambiare valore: la sostituzione cade, e servono gli ambienti.}
  @item{9. @seclink["stream"]{@italic{Stream.}} Il tempo trattato come un dato; la valutazione rimandata.}]

@bold{IV. La macchina}

@itemlist[
  @item{10. @seclink["eval-apply"]{@italic{Eval e apply.}} Il valutatore costruito un pezzo alla volta, in modo che giri
        a ogni passo: espressioni, ambienti, procedure, forme speciali.}
  @item{11. @seclink["cambiare"]{@italic{Cambiare la macchina.}} Un linguaggio è il suo valutatore, e il valutatore si
        può fare altrimenti: ordine normale, analisi separata dall'esecuzione.}
  @item{12. @seclink["altrove"]{@italic{Altrove.}} Il confronto con Python, JavaScript, Go e Haskell, in un luogo solo:
        espressioni e istruzioni, sintassi e dati, macro, visibilità dei nomi, chiamate in coda.}]

@bold{V. Sotto la macchina}

@itemlist[
  @item{13. @seclink["registri"]{@italic{Registri e stack.}} Il valutatore a controllo esplicito: dove va a finire la
        ricorsione quando sotto non c'è più nessuno a cui chiederla, e che cosa si può fare del
        resto di un calcolo quando è un dato.}]

@bold{VI. Sapere prima}

@itemlist[
  @item{14. @seclink["giudizi"]{@italic{I tipi come giudizi.}} Da un predicato che risponde sì o no a
        un'affermazione che si controlla prima di eseguire.}
  @item{15. @seclink["proposizioni"]{@italic{Proposizioni come tipi.}} Tipi che dipendono da valori; una dimostrazione è
        un programma.}
  @item{16. @seclink["totalita"]{@italic{La totalità.}} Che cosa si ottiene rinunciando alla ricorsione generale.}]

@bold{VII. Verso bottega}

@itemlist[
  @item{17. @seclink["piano"]{@italic{Il piano.}} Un eval puro che calcola un dato, un apply che lo esegue chiedendo
        al mondo: la macchina del capitolo 10, divisa in due.}
  @item{18. @seclink["teoremi"]{@italic{Teoremi su un piano.}} Poiché il piano è un dato, se ne dimostrano le
        proprietà prima che parta qualcosa.}
  @item{19. @italic{Descrivere.} Il piano non lo scrive nessuno: si dice che cosa si vuole, e
        l'ordine si ricava dai bisogni.}
  @item{20. @italic{Chiedere e volere.} I due modi di parlare a un mondo, e quanto se ne può
        garantire.}]

@section[#:tag "debiti" #:style (quote unnumbered)]{Debiti}

Il percorso è quello di SICP, che è pubblicato con licenza
@hyperlink["https://creativecommons.org/licenses/by-sa/4.0/"]{CC BY-SA 4.0}; questo libro ne
adotta la stessa. La prosa è nuova e gli esempi sono riscritti in Racket, ma l'ordine delle idee
e molte delle idee stesse sono di Abelson e Sussman. Dove un esempio viene dal loro libro, lo si
dice.

@include-section["01-espressioni.scrbl"]
@include-section["02-processi.scrbl"]
@include-section["03-valori.scrbl"]
@include-section["04-dati.scrbl"]
@include-section["05-liste.scrbl"]
@include-section["06-codice.scrbl"]
@include-section["07-etichette.scrbl"]
@include-section["08-assegnamento.scrbl"]
@include-section["09-stream.scrbl"]
@include-section["10-eval-apply.scrbl"]
@include-section["11-cambiare.scrbl"]
@include-section["12-altrove.scrbl"]
@include-section["13-registri.scrbl"]
@include-section["14-giudizi.scrbl"]
@include-section["15-proposizioni.scrbl"]
@include-section["16-totalita.scrbl"]
@include-section["17-piano.scrbl"]
@include-section["18-teoremi.scrbl"]
