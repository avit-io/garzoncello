#lang racket/base
;; Gli esempi del libro. Un esempio è una sessione al prompt: le sue righe sono valutate mentre
;; il sito si costruisce, e ciò che si legge sotto una riga è ciò che Racket ha risposto. Una riga
;; che solleva un errore ferma il build: il libro non può allontanarsi dal codice.
;;   @esempio[(define (square x) (* x x))
;;            (square 21)]
;; Un errore voluto si scrive (eval:error e).

(require scribble/example)
(provide esempio)

;; ponytail: un valutatore solo per tutto il libro, le definizioni si accumulano di capitolo in
;; capitolo come in SICP; uno per capitolo quando due capitoli vorranno lo stesso nome (cap. 10: eval).
(define ev (make-base-eval #:lang 'racket/base))

(define-syntax-rule (esempio e ...)
  (examples #:eval ev #:label #f e ...))

;; Le coppie come le scrive Scheme, (1 . 2), senza l'apostrofo che Racket antepone: quote arriva al
;; capitolo 6, e fino ad allora un segno non spiegato non deve comparire.
(ev '(print-as-expression #f))
