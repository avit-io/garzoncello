;;; guix.scm — Garzoncello as one Guix package.
;;;
;;;   guix build -f guix.scm        the site, after every example of the book has been checked
;;;   guix shell -D -f guix.scm     Emacs and Racket, to work on the book
;;;
;;; The package says with what; how is in the Makefile, which it calls. For the same Guix
;;; everywhere, put `guix time-machine -C channels.scm --` in front.

(use-modules (guix packages)
             (guix gexp)
             (guix utils)
             (guix git-download)
             (guix build-system gnu)
             ((guix licenses) #:prefix license:)
             (gnu packages emacs)
             (gnu packages racket))

(define bottega
  ;; Its sources: the colours of Ocra for the site, and the language that the last chapters
  ;; of the book use.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/avit-io/bottega")
          (commit "14501fe29fdf9338ae2b27bdd88c0a45dc118c5f")))
    (file-name "bottega-checkout")
    (sha256 (base32 "017laly5bza0y3vjm8b99ijr2yi2rdi9bi9qfv7pn4cn5qxmkpj9"))))

(package
  (name "garzoncello")
  (version "0")
  (source (local-file "." "garzoncello-checkout"
                      #:recursive? #t
                      #:select? (git-predicate (current-source-directory))))
  (build-system gnu-build-system)
  (arguments
   (list
    #:make-flags #~(list (string-append "BOTTEGA=" #$bottega))
    #:phases
    #~(modify-phases %standard-phases
        (delete 'configure)
        (add-before 'build 'home
          (lambda _ (setenv "HOME" (getcwd))))
        (replace 'build
          (lambda* (#:key make-flags #:allow-other-keys)
            (apply invoke "make" "sito" make-flags)))
        ;; The standard check phase runs `make check`: every answer written under an example
        ;; is the one Emacs and Racket give now.
        (replace 'install
          (lambda _ (copy-recursively "_site" #$output))))))
  (native-inputs (list emacs-no-x racket))
  (home-page "https://github.com/avit-io/garzoncello")
  (synopsis "SICP per gradi, in Emacs Lisp con Racket accanto")
  (description "The site of the book, built after its examples have been evaluated.")
  (license license:cc-by-sa4.0))
