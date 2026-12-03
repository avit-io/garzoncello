#lang scribble/manual
@(require "lib.rkt")

@title[#:tag "cambiare"]{Cambiare la macchina}

Cennino Cennini, nel suo libro, non dice dove si comprano i pennelli. Dice come si fanno: quali
code di vaio scegliere, come legarne i peli e infilarli nel cannello di una penna. Per i lavori
grossi, setole di porco bianco. Il pittore che si fa i
pennelli non lo fa per risparmio. Lo fa perché prima o poi gli serve un segno che nessun
pennello in vendita sa dare, e allora se lo fabbrica.

Un linguaggio di programmazione è un pennello, e fino al capitolo scorso l'abbiamo usato come
ci è stato dato. Ora ne possediamo la fabbrica: una pagina, scritta da noi. In questo capitolo
la riapriamo tre volte, e ogni volta ne esce un linguaggio diverso. Le modifiche saranno
piccole. Gli effetti no.

@section{Primo cambiamento: a chi rimanda il registro}

Cominciamo dal più piccolo. In @racket[m-apply], quando si applica una procedura composta, il
registro nuovo viene fatto rimandare a @racket[(procedure-env proc)]: l'ambiente in cui la
procedura è nata. Al capitolo 8 si era detto che esiste un'altra regola, la visibilità
dinamica, in cui rimanda all'ambiente di chi chiama. Proviamola.

Chi chiama deve dire dove si trova, quindi @racket[d-apply] riceve un argomento in più; e in
@racket[d-eval] il ramo delle combinazioni glielo passa. Il resto è copiato.

@esempio[(define (d-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (d-eval (cadr expr) env)
                      (d-eval (caddr expr) env)
                      (d-eval (cadddr expr) env))]
                 [(tagged? expr 'lambda)
                  (make-procedure (cadr expr) (caddr expr) env)]
                 [(tagged? expr 'define)
                  (define-variable! (cadr expr)
                                    (d-eval (caddr expr) env)
                                    env)]
                 [(pair? expr)
                  (d-apply (d-eval (car expr) env)
                           (map (lambda (e) (d-eval e env))
                                (cdr expr))
                           env)]
                 [else (error "non so valutare" expr)]))
         (define (d-apply proc args env)
           (cond [(procedure? proc)
                  (apply proc args)]
                 [(tagged? proc 'procedure)
                  (d-eval (procedure-body proc)
                          (extend-env (procedure-parameters proc)
                                      args
                                      env))]
                 [else (error "non è una procedura" proc)]))]

La differenza che conta è una parola: in fondo a @racket[d-apply] c'è @racket[env] dove prima
c'era @racket[(procedure-env proc)]. Diamo a tutte e due le macchine lo stesso programma, quello
del capitolo 8.

@esempio[(define d-env
           (extend-env primitive-names primitive-values '()))
         (define (both expr)
           (list (m-eval expr the-env) (d-eval expr d-env)))
         (both '(define rate 10))
         (both '(define fee (lambda (amount) (* amount rate))))
         (both '(define bill (lambda (rate) (fee 100))))
         (both '(bill 99))]

(I primi tre risultati sono coppie di @tt{#<void>}, il «niente» che @racket[define] restituisce.)

Mille con la regola lessicale, novemilanovecento con la dinamica. Lo stesso testo, due
linguaggi. Nel secondo, @racket[fee] ha visto il @racket[rate] di @racket[bill], perché in quel
momento era @racket[bill] a chiamarla.

E si guardi che cosa è successo alle chiusure.

@esempio[(both '(define adder (lambda (n) (lambda (x) (+ x n)))))
         (m-eval '((adder 5) 10) the-env)
         (eval:error (d-eval '((adder 5) 10) d-env))]

Nel linguaggio dinamico l'@racket[adder] è rotto. La procedura che fabbrica viene chiamata
dopo che @racket[adder] ha finito, da un luogo in cui @racket[n] non esiste, e lì lo cerca. Le
procedure che ricordano dove sono nate, cioè metà del capitolo 3 e tutto il capitolo 9, non
sono una caratteristica aggiunta al linguaggio. Sono la conseguenza di quella parola in
@racket[m-apply]. I primi Lisp avevano l'altra, e ci vollero quasi vent'anni per accorgersi di
che cosa mancava.

@section{Secondo cambiamento: quando si valutano gli argomenti}

Ora uno più profondo. Si riprenda l'ultimo esercizio del capitolo scorso: definire
@racket[new-if] come procedura, nella nostra macchina.

@esempio[(m-eval '(define new-if
                    (lambda (question then-value else-value)
                      (if question then-value else-value)))
                 the-env)
         (eval:error (m-eval '(new-if (< 1 2) 10 never-defined) the-env))]

Fallisce, e sappiamo in quale riga: il ramo delle combinazioni fa un @racket[map] di
@racket[m-eval] su @emph{tutti} gli argomenti, prima di passare ad @racket[m-apply].
@racket[never-defined] viene cercato anche se nessuno lo userà. È l'ordine applicativo del
primo capitolo, e sta scritto lì, in quel @racket[map].

L'altra strada era l'ordine normale: non valutare gli argomenti, consegnarli così come sono, e
calcolarli soltanto quando servono. Al capitolo 9 lo abbiamo fatto a mano, avvolgendo
un'espressione in una @racket[lambda]. Ora lo fa la macchina, per tutti.

Un argomento non valutato è un'espressione messa da parte insieme all'ambiente in cui andrà
valutata: una promessa. La rappresentiamo con un cartiglio.

@esempio[(define (delay-it expr env)
           (list 'thunk expr env))
         (define (force-it obj)
           (if (tagged? obj 'thunk)
               (actual-value (cadr obj) (caddr obj))
               obj))
         (define (actual-value expr env)
           (force-it (l-eval expr env)))]

@racket[actual-value] è «valuta, e se ne esce una promessa riscuotila». La macchina nuova
distingue fra le due cose: @racket[l-eval] può restituire una promessa; @racket[actual-value]
va fino in fondo. Le domande sono dove serve andare fino in fondo, e sono tre.

@esempio[(define (l-eval expr env)
           (cond [(self-evaluating? expr) expr]
                 [(symbol? expr) (lookup expr env)]
                 [(tagged? expr 'quote) (cadr expr)]
                 [(tagged? expr 'if)
                  (if (actual-value (cadr expr) env)
                      (l-eval (caddr expr) env)
                      (l-eval (cadddr expr) env))]
                 [(tagged? expr 'lambda)
                  (make-procedure (cadr expr) (caddr expr) env)]
                 [(tagged? expr 'define)
                  (define-variable! (cadr expr)
                                    (l-eval (caddr expr) env)
                                    env)]
                 [(pair? expr)
                  (l-apply (actual-value (car expr) env)
                           (cdr expr)
                           env)]
                 [else (error "non so valutare" expr)]))
         (define (l-apply proc operands env)
           (cond [(procedure? proc)
                  (apply proc
                         (map (lambda (e) (actual-value e env))
                              operands))]
                 [(tagged? proc 'procedure)
                  (l-eval (procedure-body proc)
                          (extend-env (procedure-parameters proc)
                                      (map (lambda (e) (delay-it e env))
                                           operands)
                                      (procedure-env proc)))]
                 [else (error "non è una procedura" proc)]))]

Il ramo delle combinazioni non fa più il @racket[map]: passa a @racket[l-apply] gli operandi
@emph{come espressioni}, con l'ambiente. È @racket[l-apply] a decidere. Per una procedura
composta li avvolge in promesse, senza guardarli. Si va fino in fondo soltanto dove non se ne
può fare a meno:

@itemlist[
  @item{la @bold{domanda di un @racket[if]}, perché bisogna pur sapere quale ramo prendere;}
  @item{la @bold{procedura da applicare}, perché bisogna sapere che cosa si sta applicando;}
  @item{gli @bold{argomenti di una primitiva}, perché @racket[+] non sa sommare promesse.}]

E una quarta volta, fuori dalla macchina: quando si vuole vedere il risultato.

@esempio[(define l-env
           (extend-env primitive-names primitive-values '()))
         (define (l-run expr)
           (actual-value expr l-env))]

@esempio[(l-run '(define new-if
                   (lambda (question then-value else-value)
                     (if question then-value else-value))))
         (l-run '(new-if (< 1 2) 10 never-defined))
         (l-run '((lambda (x) 42) (/ 1 0)))]

@racket[new-if] funziona: in questo linguaggio @racket[if] poteva non essere una forma
speciale. E una divisione per zero passata a chi non la guarda non avviene.

C'è un vecchio conto da saldare. L'esercizio 3 del primo capitolo chiedeva che cosa accadesse a
un certo programma nei due ordini. In Racket non lo si poteva provare senza piantare la
macchina; qui sì.

@esempio[(l-run '(define p (lambda () (p))))
         (l-run '(define test
                   (lambda (x y)
                     (if (= x 0) 0 y))))
         (l-run '(test 0 (p)))]

@racket[(p)] è un calcolo che non finisce mai. In ordine applicativo @racket[test] non
comincerebbe nemmeno. In ordine normale risponde zero, perché quell'argomento non l'ha mai
aperto.

@subsection{Le liste diventano stream}

Resta una primitiva che rovina la festa: @racket[cons]. È una procedura di Racket, e
@racket[l-apply] alle primitive consegna argomenti già calcolati. Una lista infinita
continuerebbe a non finire.

Ma al capitolo 4 abbiamo visto che le coppie non hanno bisogno di essere primitive: si fanno
con le procedure. Allora pareva una curiosità filosofica. Qui è la soluzione. Definiamo
@racket[cons], @racket[car] e @racket[cdr] @emph{dentro} il nostro linguaggio, come procedure
composte; così i loro argomenti verranno rimandati come quelli di tutte le altre.

@esempio[(l-run '(define cons (lambda (x y) (lambda (m) (m x y)))))
         (l-run '(define car (lambda (z) (z (lambda (p q) p)))))
         (l-run '(define cdr (lambda (z) (z (lambda (p q) q)))))]

È la coppia di Church dell'esercizio 5 di quel capitolo. E ora:

@esempio[(l-run '(define integers-from
                   (lambda (n)
                     (cons n (integers-from (+ n 1))))))
         (l-run '(car (cdr (cdr (cdr (integers-from 0))))))]

Si confronti con il capitolo 9. Là @racket[integers-from] aveva una @racket[lambda] scritta a
mano davanti alla chiamata ricorsiva, e senza quella avrebbe girato per sempre. Qui non c'è
niente: è la definizione ingenua, quella che un principiante scriverebbe per sbaglio. E
funziona, perché è la macchina a rimandare. In questo linguaggio non esistono due cose, le
liste e gli stream. Ogni lista è uno stream.

@subsection{Il prezzo}

Se è così bello, perché quasi nessun linguaggio fa così? Per le ragioni del capitolo 9, che
qui diventano regola.

La prima è il costo. Le nostre promesse non hanno memoria: un argomento usato tre volte nel
corpo viene ricalcolato tre volte. Si rimedia con il @racket[memo] di allora (è il primo
esercizio), ma ogni argomento, anche un semplice 5, costa comunque una promessa da costruire e
poi da aprire.

La seconda è più seria. In un linguaggio che rimanda tutto, @emph{quando} avvenga un calcolo
dipende da chi, prima o poi, ne chiederà il risultato. Finché i calcoli non lasciano tracce è
indifferente. Ma con l'assegnamento ogni effetto avverrebbe in un momento che nessuno, leggendo
il programma, saprebbe indicare. Per questo l'ordine normale e l'assegnamento non convivono, e
i linguaggi hanno dovuto scegliere: quasi tutti hanno tenuto l'assegnamento. Haskell ha tenuto
l'ordine normale, e ha rinunciato all'altro.

@section{Terzo cambiamento: leggere una volta sola}

L'ultimo cambiamento non tocca il significato del linguaggio. Tocca il modo in cui la macchina
lavora, e ne esce un'idea che ci accompagnerà fino alla fine.

Si pensi a che cosa fa @racket[m-eval] per calcolare @racket[(factorial 10)]. Il corpo del
fattoriale viene valutato dieci volte, e ogni volta @racket[m-eval] ricomincia da capo: è un
numero? è un simbolo? è una @racket[quote]? è un @racket[if]? Sì, è un @racket[if], lo era
anche le nove volte precedenti, e continuerà a esserlo. La macchina rilegge il programma ogni
volta che lo esegue, come un musicista che a ogni battuta dovesse reimparare a leggere le note.

In @racket[m-eval] sono mescolati due lavori: @emph{capire} che cosa è un'espressione, che
dipende solo dal testo, e @emph{calcolarne} il valore, che dipende dall'ambiente. Separiamoli.
@racket[analyze] riceve soltanto l'espressione, fa tutto ciò che si può fare senza l'ambiente,
e restituisce una procedura che aspetta l'ambiente per fare il resto.

Ci mettiamo dentro un contatore, per vedere quante volte lavora.

@esempio[(define analyzed 0)
         (define (analyze expr)
           (set! analyzed (+ analyzed 1))
           (cond [(self-evaluating? expr)
                  (lambda (env) expr)]
                 [(symbol? expr)
                  (lambda (env) (lookup expr env))]
                 [(tagged? expr 'quote)
                  (let ([text (cadr expr)])
                    (lambda (env) text))]
                 [(tagged? expr 'if)
                  (let ([question (analyze (cadr expr))]
                        [then-part (analyze (caddr expr))]
                        [else-part (analyze (cadddr expr))])
                    (lambda (env)
                      (if (question env)
                          (then-part env)
                          (else-part env))))]
                 [(tagged? expr 'lambda)
                  (let ([params (cadr expr)]
                        [body (analyze (caddr expr))])
                    (lambda (env)
                      (make-procedure params body env)))]
                 [(tagged? expr 'define)
                  (let ([name (cadr expr)]
                        [value (analyze (caddr expr))])
                    (lambda (env)
                      (define-variable! name (value env) env)))]
                 [(pair? expr)
                  (let ([operator (analyze (car expr))]
                        [operands (map analyze (cdr expr))])
                    (lambda (env)
                      (a-apply (operator env)
                               (map (lambda (operand) (operand env))
                                    operands))))]
                 [else (error "non so analizzare" expr)]))
         (define (a-apply proc args)
           (cond [(procedure? proc)
                  (apply proc args)]
                 [(tagged? proc 'procedure)
                  ((procedure-body proc)
                   (extend-env (procedure-parameters proc)
                               args
                               (procedure-env proc)))]
                 [else (error "non è una procedura" proc)]))]

Ogni ramo ha la stessa forma: prima un @racket[let] in cui si smonta l'espressione e si
analizzano le parti, poi una @racket[(lambda (env) …)] che è ciò che resta da fare. Tutti i
@racket[tagged?], tutti i @racket[cadr], stanno sopra la @racket[lambda]: avvengono una volta.
Sotto resta solo il calcolo. E il corpo di una procedura, ora, non è più un pezzo di testo ma
il risultato della sua analisi; per questo @racket[a-apply] non chiama un valutatore: chiama il
corpo.

@esempio[(define a-env
           (extend-env primitive-names primitive-values '()))
         (define ready (analyze '(* (+ 1 2) (+ 3 4))))
         ready
         (ready a-env)]

@racket[ready] è una procedura di Racket. Il programma non è più una lista da interpretare: è
stato tradotto in qualcosa che gira. Proviamo con il fattoriale, e guardiamo il contatore.

@esempio[((analyze '(define factorial
                      (lambda (n)
                        (if (= n 1)
                            1
                            (* n (factorial (- n 1)))))))
          a-env)
         (define run-it (analyze '(factorial 20)))
         analyzed
         (run-it a-env)
         analyzed
         (run-it a-env)
         analyzed]

Il fattoriale di venti è stato calcolato due volte, e il contatore non si è mosso. Tutta
l'analisi è avvenuta prima; dopo, la macchina ha soltanto eseguito.

Abbiamo diviso il tempo in due. C'è un @emph{prima}, in cui si guarda il programma senza
eseguirlo, e un @emph{dopo}, in cui lo si esegue senza più guardarlo. Questa divisione ha un
nome che tutti conoscono: il prima è la @emph{compilazione}. Un compilatore vero produce
istruzioni per un processore invece che @racket[lambda] di Racket, ma il taglio è questo, ed è
qui che lo si vede nella sua forma più semplice.

E il prima non serve solo a correre di più. È il momento in cui si può @emph{rifiutare} un
programma. Un @racket[if] a cui manca un ramo, in @racket[m-eval], si scopre soltanto se
l'esecuzione ci passa; in @racket[analyze] si scopre subito, anche se sta in un angolo che non
verrà mai eseguito, perché l'analisi visita tutto il testo. Chi vuole controllare qualcosa di
un programma prima che parta, che i nomi esistano, che un punto non venga sommato a una
frazione, ha qui il posto dove farlo. Bottega è un linguaggio in cui in quel prima succede
moltissimo: vi si controllano i tipi, e con i tipi le dimostrazioni. Ci arriveremo; per ora
basti aver visto dove si apre la porta.

@section[#:tag "cambiare-controluce"]{In controluce: le manopole}

Tre cambiamenti, e ciascuno è caduto in un punto preciso della pagina.

@tabular[#:sep @hspace[2] #:style 'boxed
  (list (list @bold{la domanda}                                  @bold{dove sta nella macchina}                      @bold{le risposte})
        (list "a quale ambiente rimanda il registro nuovo?"      "l'ultimo argomento di extend-env, in apply"        "lessicale, dinamica")
        (list "quando si valutano gli argomenti?"                "il ramo delle combinazioni, e apply"               "subito, quando servono")
        (list "quando si legge il programma?"                    "eval tutto insieme, o analyze e poi il resto"      "ogni volta, una volta sola"))]

Viste così, le grandi dispute fra linguaggi somigliano a manopole su un pannello. Non sono
tutte indipendenti: si è visto che l'ordine normale mal sopporta l'assegnamento, e che la
regola dinamica uccide le chiusure. Ma ognuna si può girare, e chi ha in mano la pagina può
vedere che cosa cambia invece di crederlo sulla parola.

Abelson e Sussman, nel loro libro, girano altre due manopole, che qui non tocchiamo. In una la
macchina, davanti a una scelta, le prova tutte e torna indietro quando una fallisce. Nell'altra
non si dice più come calcolare un risultato ma soltanto quali relazioni devono valere, e la
macchina cerca. Sono due capitoli belli, e a questo punto chi legge ha tutto ciò che serve per
affrontarli da solo.

Noi prendiamo un'altra strada. Il terzo cambiamento ha aperto una domanda: se si può guardare
un programma prima di eseguirlo, quanto si può sapere di lui guardandolo soltanto? Prima però
conviene fare due cose. Alzare la testa e vedere come altri hanno girato le stesse manopole; e
poi scendere sotto la macchina, a vedere su che cosa poggia.

@section{Altrove}

Il prossimo capitolo è tutto un «Altrove». Qui bastano tre avvistamenti, uno per manopola.

@bold{La visibilità dinamica} non è scomparsa. Emacs Lisp l'ha avuta come unica regola fino al 2012.
E chiunque scriva script di shell la usa tutti i giorni senza chiamarla per nome:

@verbatim{
x=1
f() { echo $x; }
g() { local x=2; f; }
g                       # stampa 2
}

@tt{f} vede l'@tt{x} di chi l'ha chiamata. Anche le variabili d'ambiente di un sistema
operativo funzionano così: un processo le eredita da chi lo lancia. Per configurare un
comportamento «da qui in giù» la regola dinamica è quella naturale, e Racket stesso la offre,
ma soltanto a chi la chiede, con una forma apposta che si chiama @racket[parameterize].

@bold{L'ordine normale} è la regola in Haskell, con la memoria: lì si chiama valutazione
pigra, e ogni argomento è una promessa che si riscuote una volta sola.

@bold{Leggere una volta sola} lo fanno ormai tutti. Python traduce ogni file in una forma
intermedia prima di eseguirlo, e la conserva nei file @tt{.pyc} per non rifarlo; JavaScript,
nei browser, viene analizzato e poi compilato fino alle istruzioni del processore mentre il
programma già gira. Nessuno rilegge il testo a ogni giro, come faceva la nostra prima macchina.
Ma la nostra prima macchina era quella che si capiva.

@section{Alla prova}

@itemlist[#:style 'ordered
  @item{Si dia memoria alle promesse della macchina pigra, in modo che @racket[force-it]
        calcoli una promessa una volta sola e poi ne ricordi il valore. (Servirà una promessa
        che si può riscrivere: una casella, come per i registri.) Per vedere la differenza si
        aggiunga alle primitive una procedura che conta le proprie chiamate, e si valuti
        @racket[((lambda (x) (+ x x x)) (count-me 1))] prima e dopo.}

  @item{Nel linguaggio pigro, con il @racket[cons] fatto di procedure, si definiscano
        @racket[map] e una procedura che somma i primi @italic{n} elementi di una lista. Si
        sommino i primi dieci quadrati dei naturali.}

  @item{In @racket[l-eval], il ramo delle combinazioni usa @racket[actual-value] per la
        procedura da applicare, e non @racket[l-eval]. Si trovi un programma che con
        @racket[l-eval] in quel punto non funzionerebbe.}

  @item{In @racket[analyze], @racket[let] si può aggiungere come forma derivata usando la
        @racket[let->application] del capitolo scorso. Lo si faccia. Quante volte viene
        eseguita la traduzione se il @racket[let] sta nel corpo di una procedura chiamata
        mille volte? E in @racket[m-eval]?}

  @item{Si faccia in modo che @racket[analyze] rifiuti, con un messaggio chiaro, un
        @racket[if] che non ha esattamente tre parti e una @racket[lambda] i cui parametri non
        sono tutti simboli. Poi gli si dia da analizzare una procedura mai chiamata che
        contiene uno di questi errori.}

  @item{Più difficile: si uniscano il secondo e il terzo cambiamento in una macchina che
        analizza una volta sola @emph{e} rimanda gli argomenti. Che cosa diventa una promessa,
        ora che le espressioni sono già analizzate?}

  @item{Si giri la prima manopola a metà: una macchina con la regola lessicale, più una forma
        speciale che permette di dare a un nome un valore «da qui in giù» per la durata di
        una chiamata. È, in piccolo, @racket[parameterize].}]

Gli esercizi 1 e 3 vengono da SICP (4.27–4.29, 4.28); il 4, dal 4.22.
