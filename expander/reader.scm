;; reader.scm
;; Skint version , from the one of Scheme+ for s7
;;
;; (r7:read [port]) : a reader of the data of R7RS , on a text port (ports.scm) , the ones of the programs that the parser converts. It
;; reads what the sources of Scheme+ contain and that the read of Skint does not know : #'x #`x #,x , #%app , #:key , 1+ ,
;; a|b c|d ... [ ] and { } are read as parentheses. A port of Skint is read by the read of Skint.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;; the characters given to the port of the procedure , a string
(define (r7:output write-to) (let ((out (open-output-string))) (write-to out) (get-output-string out)))

(define r7:read
  (let ((delimiters (list #\space #\tab #\newline #\return #\page #\( #\) #\[ #\] #\{ #\} #\" #\; #\'))
	(closing (list 'closing)) ; unique objects
	(dot (list 'dot))
	(nothing (list 'nothing))
	(names '(("space" . 32) ("newline" . 10) ("tab" . 9) ("return" . 13) ("null" . 0) ("nul" . 0) ("alarm" . 7) ("backspace" . 8)
		 ("delete" . 127) ("escape" . 27) ("altmode" . 27) ("linefeed" . 10) ("page" . 12) ("rubout" . 127))))

    (define (fail port message . args)
      (let ((o (open-output-string)))
	(display message o)
	(for-each (lambda (x) (display " " o) (display x o)) args)
	(if (r7:text-port? port) (begin (display " , line " o) (display (r7:port-line port) o)))
	(error (get-output-string o))))

    (define (delimiter? c) (or (eof-object? c) (memv c delimiters)))

    (define (blanks port) ; goes to the next character of a datum
      (let ((c (r7:peek-char port)))
	(cond ((eof-object? c) c)
	      ((char-whitespace? c) (r7:read-char port) (blanks port))
	      ((char=? c #\;) (do ((c (r7:read-char port) (r7:read-char port))) ((or (eof-object? c) (char=? c #\newline)))) (blanks port))
	      (else c))))

    (define (block-comment port)
      (let loop ((c (r7:read-char port)) (depth 1))
	(cond ((eof-object? c) (fail port "end of the file in a comment #|"))
	      ((and (char=? c #\|) (eqv? (r7:peek-char port) #\#))
	       (r7:read-char port)
	       (if (> depth 1) (loop (r7:read-char port) (- depth 1))))
	      ((and (char=? c #\#) (eqv? (r7:peek-char port) #\|)) (r7:read-char port) (loop (r7:read-char port) (+ depth 1)))
	      (else (loop (r7:read-char port) depth)))))

    (define (token port) ; the characters up to a delimiter ; a part between | | is taken as it is
      (let ((symbol? #f))
	(let ((s (r7:output
		  (lambda (out)
		    (let loop ()
		      (let ((c (r7:peek-char port)))
			(cond ((delimiter? c))
			      ((char=? c #\|) (r7:read-char port) (set! symbol? #t) (display (string-until port #\|) out) (loop))
			      (else (write-char (r7:read-char port) out) (loop)))))))))
	  (cons s symbol?))))

    (define (string-until port end)
      (r7:output
       (lambda (out)
	 (let loop ()
	   (let ((c (r7:read-char port)))
	     (cond ((eof-object? c) (fail port "end of the file in a string or a symbol"))
		   ((char=? c end))
		   ((char=? c #\\)
		    (let ((e (r7:read-char port)))
		      (case e
			((#\n) (newline out)) ((#\t) (write-char #\tab out)) ((#\r) (write-char #\return out))
			((#\a) (write-char (integer->char 7) out)) ((#\b) (write-char (integer->char 8) out))
			((#\0) (write-char (integer->char 0) out))
			((#\x #\X)
			 (let ((hex (let digits ((l '())) (let ((d (r7:read-char port))) (if (or (eof-object? d) (char=? d #\;)) (list->string (reverse l)) (digits (cons d l)))))))
			   (write-char (integer->char (or (r7:string->number hex 16) (fail port "bad \\x escape"))) out)))
			((#\newline) (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip)))))
			((#\space #\tab)
			 (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip))))
			 (if (eqv? (r7:peek-char port) #\newline) (r7:read-char port))
			 (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip)))))
			(else (write-char e out))))
		    (loop))
		   (else (write-char c out) (loop))))))))

    (define (number-of s) ; most of the names begin with a letter
      (and (> (string-length s) 0) (let ((c (string-ref s 0))) (or (char-numeric? c) (memv c '(#\+ #\- #\. #\#)))) (r7:string->number s)))

    (define (atom port)
      (let* ((t (token port)) (s (car t)))
	(cond ((cdr t) (string->symbol s))
	      ((string=? s ".") dot)
	      ((number-of s))
	      (else (string->symbol s)))))

    (define (read-list port end)
      (let loop ((l '()))
	(let ((x (datum port)))
	  (cond ((eof-object? x) (fail port "end of the file in a list"))
		((and (pair? x) (eq? (car x) closing))
		 (if (char=? (cdr x) end) (reverse l) (fail port "a parenthesis is closed by another one :" (cdr x))))
		((eq? x dot)
		 (let* ((tail (one port)) (e (let next () (let ((e (datum port))) (if (eq? e nothing) (next) e)))))
		   (if (and (pair? e) (eq? (car e) closing)) (append (reverse l) tail) (fail port "bad dotted list"))))
		((eq? x nothing) (loop l))
		(else (loop (cons x l)))))))

    (define (one port) ; one datum , not a closing parenthesis
      (let ((x (datum port)))
	(cond ((eq? x nothing) (one port))
	      ((eof-object? x) (fail port "end of the file : a datum is missing"))
	      ((or (eq? x dot) (and (pair? x) (eq? (car x) closing))) (fail port "a datum is missing"))
	      (else x))))

    (define (sharp port) ; after #
      (let ((c (r7:peek-char port)))
	(cond
	 ((eof-object? c) (fail port "end of the file after #"))
	 ((char=? c #\() (r7:read-char port) (apply vector (read-list port #\))))
	 ((char=? c #\|) (r7:read-char port) (block-comment port) nothing)
	 ((char=? c #\;) (r7:read-char port) (one port) nothing)
	 ((char=? c #\!) (token port) nothing) ; #!fold-case , #!curly-infix ...
	 ((char=? c #\\)
	  (r7:read-char port)
	  (let* ((first (r7:read-char port)) (rest (if (delimiter? (r7:peek-char port)) "" (car (token port)))) (s (string-append (string first) rest)))
	    (cond ((= (string-length s) 1) first)
		  ((assoc s names) => (lambda (p) (integer->char (cdr p))))
		  ((and (memv first '(#\x #\U #\u)) (r7:string->number (substring s 1 (string-length s)) 16)) =>
		   integer->char)
		  (else (fail port "unknown character" (string-append "#\\" s))))))
	 ((char=? c #\') (r7:read-char port) (list 'syntax (one port)))
	 ((char=? c #\`) (r7:read-char port) (list 'quasisyntax (one port)))
	 ((char=? c #\,) (r7:read-char port)
	  (if (eqv? (r7:peek-char port) #\@) (begin (r7:read-char port) (list 'unsyntax-splicing (one port))) (list 'unsyntax (one port))))
	 (else
	  (let ((s (car (token port))))
	    (cond ((member s '("t" "true")) #t)
		  ((member s '("f" "false")) #f)
		  ((and (string=? s "u8") (eqv? (r7:peek-char port) #\()) (r7:read-char port) (apply bytevector (read-list port #\))))
		  ((r7:string->number (string-append "#" s)))
		  (else (string->symbol (string-append "#" s))))))))) ; #%app , #:key ...

    (define (datum port) ; a datum , or (closing . character) , dot , nothing (a comment)
      (let ((c (blanks port)))
	(case c
	  ((#\() (r7:read-char port) (read-list port #\)))
	  ((#\[) (r7:read-char port) (read-list port #\]))
	  ((#\{) (r7:read-char port) (read-list port #\}))
	  ((#\) #\] #\}) (cons closing (r7:read-char port)))
	  ((#\") (r7:read-char port) (string-until port #\"))
	  ((#\') (r7:read-char port) (list 'quote (one port)))
	  ((#\`) (r7:read-char port) (list 'quasiquote (one port)))
	  ((#\,) (r7:read-char port)
	   (if (eqv? (r7:peek-char port) #\@) (begin (r7:read-char port) (list 'unquote-splicing (one port))) (list 'unquote (one port))))
	  ((#\#) (r7:read-char port) (sharp port))
	  (else (if (eof-object? c) c (atom port))))))

    (lambda port
      (if (and (pair? port) (r7:text-port? (car port)))
	  (let ((port (car port)))
	    (let loop ()
	      (let ((x (datum port)))
		(cond ((eq? x nothing) (loop))
		      ((or (eq? x dot) (and (pair? x) (eq? (car x) closing))) (fail port "unexpected" (if (eq? x dot) "." (cdr x))))
		      (else x)))))
	  (apply read port))))) ; a port of Skint : its own read
