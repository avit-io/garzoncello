;;; libro.el --- The examples of the book, evaluated  -*- lexical-binding: t; -*-

;;; Commentary:
;; The book (libro/*.org) shows examples in Emacs Lisp and, beside them, in Racket, with what each
;; language answered under them, in the #+RESULTS: that Org writes.  The answers are not typed by
;; hand: this file evaluates every block again and either writes the answers back (make libro) or
;; checks that they are still the ones written (make check).  So the text cannot drift away from
;; the code, in either language.
;;
;; Emacs Lisp runs in this Emacs, started with -Q: the language, without anyone's configuration.
;; The chapters are evaluated in order, in one Emacs, so a definition made in chapter 2 is there in
;; chapter 5, as in a session that lasts the whole book.
;;
;; Racket runs in a racket process for each block, as at the prompt: every form is evaluated and its
;; value printed, an error is printed and the session goes on.  Before the block, the Racket blocks
;; that come before it in the same chapter are evaluated in silence, so that its definitions are
;; there.  Reading the book in Emacs, a Racket block runs with C-c C-c once this file is loaded:
;;
;;   M-x load-file RET tools/libro.el RET
;;
;; In batch:
;;
;;   emacs --batch -Q -l tools/libro.el -f garzoncello-libro-update   # write the answers
;;   emacs --batch -Q -l tools/libro.el -f garzoncello-libro-check    # check them
;;   emacs --batch -Q -l tools/libro.el -f garzoncello-libro-site     # the site, in _site/

;;; Code:

(require 'org)
(require 'ob-emacs-lisp)
(require 'ox-html)
(require 'seq)
(require 'subr-x)                       ; named-let

(defconst garzoncello-libro-dir
  (expand-file-name "../libro/" (file-name-directory (or load-file-name buffer-file-name)))
  "The directory of the book.")

(defvar garzoncello-racket (or (getenv "RACKET") "racket")
  "The Racket that evaluates the Racket blocks.")

;; The last chapters use bottega itself: a language written in Emacs Lisp, whose modules (.bot
;; files in libro/bottega/) the examples check with `bottega-load'.  Its sources are found in
;; $BOTTEGA, or beside this repository; its cache goes in a fresh directory, so that every
;; evaluation of the book checks the modules again.
(defvar garzoncello-bottega-dir
  (file-name-as-directory
   (or (getenv "BOTTEGA") (expand-file-name "../../bottega/" garzoncello-libro-dir)))
  "Where bottega's sources are.")

(when (file-directory-p (expand-file-name "lisp" garzoncello-bottega-dir))
  (add-to-list 'load-path (expand-file-name "lisp" garzoncello-bottega-dir)))

(with-eval-after-load 'bottega
  (setq bottega-cache-directory (make-temp-file "garzoncello-bottega" t)))

;;;; Emacs Lisp, as at the prompt

;; A block of Emacs Lisp is written as #+begin_src elisp, and evaluated as ielm would: every form in
;; turn, with lexical binding, and every value printed on its own line.  An error is printed as
;; ielm prints it, and the block goes on.  (A block written as emacs-lisp is Org's own, and shows
;; only the last value.)

(defun garzoncello-libro--forms (text)
  "The forms written in TEXT, in order."
  (with-temp-buffer
    (insert text)
    (goto-char (point-min))
    (named-let next ((found nil))
      (let ((form (condition-case nil (read (current-buffer)) (end-of-file 'end))))
        (if (eq form 'end) (reverse found) (next (cons form found)))))))

(defun garzoncello-libro--answer (form)
  "What the prompt answers to FORM: its value, printed, or the error."
  (condition-case err
      (prin1-to-string (eval form t))
    (error (concat "*** Eval error ***  " (error-message-string err)))))

(defun org-babel-execute:elisp (body _params)
  "Evaluate BODY as at the ielm prompt: every form, every value on its own line."
  ;; The quotes of the messages, the same in every Emacs and every locale.
  (let ((text-quoting-style 'curve))
    (mapconcat #'garzoncello-libro--answer (garzoncello-libro--forms body) "\n")))

;;;; Racket, as at the prompt

(defconst garzoncello-libro--racket-driver
  "(print-as-expression #f)
(define (run file show?)
  (with-input-from-file file
    (lambda ()
      (let loop ()
        (define form (read))
        (unless (eof-object? form)
          (with-handlers ([exn:fail? (lambda (e) (when show? (displayln (exn-message e))))])
            (call-with-values (lambda () (eval form))
              (lambda vs (when show? (for-each (lambda (v) (unless (void? v) (println v))) vs)))))
          (loop))))))
(define args (current-command-line-arguments))
(parameterize ([current-output-port (open-output-string)]) (run (vector-ref args 0) #f))
(run (vector-ref args 1) #t)"
  "The prompt: run the first file in silence, then the second showing every value.
Pairs print as Scheme writes them, (1 . 2), without the quote Racket would put in front.")

(defun garzoncello-libro--racket-before (begin)
  "The bodies of the Racket blocks of this buffer that start before BEGIN."
  (org-element-map (org-element-parse-buffer) 'src-block
    (lambda (block)
      (and (equal (org-element-property :language block) "racket")
           (< (org-element-property :begin block) begin)
           (not (string-match-p ":eval +no" (or (org-element-property :parameters block) "")))
           (org-element-property :value block)))))

(defun org-babel-execute:racket (body _params)
  "Evaluate BODY as at the Racket prompt, after the Racket blocks before it."
  (let ((before (make-temp-file "garzoncello-before" nil ".rkt"
                                (string-join (garzoncello-libro--racket-before
                                              (org-element-property :begin (org-element-at-point)))
                                             "\n")))
        (block (make-temp-file "garzoncello-block" nil ".rkt" body)))
    (unwind-protect
        (with-temp-buffer
          (call-process garzoncello-racket nil t nil
                        "-I" "racket/base" "-e" garzoncello-libro--racket-driver before block)
          (string-trim-right (buffer-string)))
      (delete-file before)
      (delete-file block))))

;;;; The names the book defines

;; The examples are evaluated in the reader's Emacs, where they define procedures and variables in
;; the one register Emacs has for everyone.  None of them may take a name that Emacs already uses:
;; redefining `length' or `term' would break the editor the reader is working in.  This is checked
;; against a clean Emacs, before anything of the book is evaluated.

(defun garzoncello-libro--defined-names (form)
  "The names FORM defines, if it is a defun, defalias, defvar or defconst."
  (pcase form
    (`(,(or 'defun 'defmacro 'defvar 'defconst) ,(and name (pred symbolp)) . ,_) (list name))
    (`(defalias ',(and name (pred symbolp)) . ,_) (list name))))

(defun garzoncello-libro-clashes ()
  "The names defined by the book's Emacs Lisp that this Emacs already has."
  (seq-uniq
   (seq-filter (lambda (name) (or (fboundp name) (boundp name)))
               (seq-mapcat
                (lambda (file)
                  (with-temp-buffer
                    (insert-file-contents file)
                    (org-mode)
                    (apply #'append
                           (org-element-map (org-element-parse-buffer) 'src-block
                             (lambda (block)
                               (and (equal (org-element-property :language block) "elisp")
                                    (seq-mapcat #'garzoncello-libro--defined-names
                                                (garzoncello-libro--forms
                                                 (org-element-property :value block)))))))))
                (garzoncello-libro-files)))))

(defun garzoncello-libro--no-clashes ()
  "Stop if the book would redefine a name of Emacs."
  (let ((clashes (garzoncello-libro-clashes)))
    (when clashes
      (error "The book would redefine names Emacs already has: %S" clashes))))

;;;; Evaluating and checking

(defun garzoncello-libro-files ()
  "The chapters of the book, in order, then the index."
  (directory-files garzoncello-libro-dir t "\\`[0-9].*\\.org\\'"))

(defun garzoncello-libro--evaluated (file)
  "The text of FILE with every block evaluated again, as a string."
  (with-temp-buffer
    (insert-file-contents file)
    ;; As if visiting the file, as the reader does.
    (rename-buffer (file-name-nondirectory file) t)
    (setq buffer-file-name file
          default-directory (file-name-directory file))
    (let ((org-confirm-babel-evaluate nil))
      (delay-mode-hooks (org-mode))
      (condition-case err
          (org-babel-execute-buffer)
        (error (error "%s, line %d: %s" (file-name-nondirectory file)
                      (line-number-at-pos) (error-message-string err)))))
    (set-buffer-modified-p nil)
    (setq buffer-file-name nil)
    (buffer-string)))

(defun garzoncello-libro-update ()
  "Evaluate every block of the book and write the answers into its files."
  (garzoncello-libro--no-clashes)
  (dolist (file (garzoncello-libro-files))
    (let ((text (garzoncello-libro--evaluated file)))
      (with-temp-file file (insert text))
      (message "%s" (file-name-nondirectory file)))))

(defun garzoncello-libro--first-difference (file)
  "Nil if the answers written in FILE are what the languages answer now.
Otherwise a string: the first line that differs, as written and as evaluated."
  (named-let next ((written (split-string (with-temp-buffer (insert-file-contents file) (buffer-string))
                                         "\n"))
                   (now (split-string (garzoncello-libro--evaluated file) "\n"))
                   (line 1))
    (cond ((and (null written) (null now)) nil)
          ((and written now (string= (car written) (car now)))
           (next (cdr written) (cdr now) (1+ line)))
          (t (format "%s:%d\n  written: %s\n  now:     %s"
                     (file-name-nondirectory file) line (car written) (car now))))))

(defun garzoncello-libro-check ()
  "Exit with an error if some chapter has stale answers (for batch use).
Prints, for each such chapter, the first line that differs."
  (garzoncello-libro--no-clashes)
  (let ((stale (remq nil (mapcar #'garzoncello-libro--first-difference (garzoncello-libro-files)))))
    (princ (if stale (mapconcat #'identity stale "\n") "the book is current"))
    (terpri)
    (kill-emacs (if stale 1 0))))

;;;; The site

(defvar garzoncello-libro-site-dir (expand-file-name "../_site/" garzoncello-libro-dir)
  "Where the site is written.")

(defun garzoncello-libro-site ()
  "Export the book to HTML in `garzoncello-libro-site-dir', in the colours of Ocra.
The answers are those written in the files: nothing is evaluated here, the check does that.
ocra.css, made by bottega, is expected in that directory already."
  (make-directory garzoncello-libro-site-dir t)
  (copy-file (expand-file-name "stile.css" garzoncello-libro-dir)
             (expand-file-name "stile.css" garzoncello-libro-site-dir) t)
  (let ((org-export-use-babel nil)
        (org-html-head-include-default-style nil)
        (org-html-head-include-scripts nil)
        (org-html-htmlize-output-type nil)
        (org-html-validation-link nil)
        (org-html-postamble nil)
        (org-export-with-section-numbers nil)
        (org-export-with-toc nil)
        (org-html-doctype "html5")
        (org-html-html5-fancy t)
        ;; Every chapter has, above its title, the way back to the index; the index sets its own
        ;; link to nothing, and so has none.
        (org-html-link-home "index.html")
        (org-html-link-up "index.html")
        (org-html-home/up-format
         "<nav id=\"org-div-home-and-up\"><a href=\"%s\">Garzoncello</a><!-- %s --></nav>")
        (org-html-head (concat "<link rel=\"stylesheet\" href=\"ocra.css\">\n"
                               "<link rel=\"stylesheet\" href=\"stile.css\">\n"
                               "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">")))
    (dolist (file (cons (expand-file-name "README.org" garzoncello-libro-dir) (garzoncello-libro-files)))
      (with-current-buffer (find-file-noselect file)
        (let ((html (expand-file-name (concat (file-name-base file) ".html") garzoncello-libro-site-dir)))
          (org-export-to-file 'html html)
          (message "%s" (file-name-nondirectory html)))
        (kill-buffer))))
  (copy-file (expand-file-name "README.html" garzoncello-libro-site-dir)
             (expand-file-name "index.html" garzoncello-libro-site-dir) t))

(provide 'libro)
;;; libro.el ends here
