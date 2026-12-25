;; make-libraries.scm
;; Skint version , from the one of Scheme+ for s7
;;
;; expands the libraries of Scheme+ (run by make , from the directory of the repository) : the files given are
;;   lib/scheme+.scm : what a converted program loads : r7rs.scm , writer.scm , reader.scm and the code of the libraries of (Scheme+)
;;   lib/parser.scm  : the expander , and the code of the other libraries : the parser of SRFI 105 , the type annotation , SRFI 110
;;   lib/curly-infix2prefix4skint.scm , lib/sweet-infix2prefix4skint.scm : the converters
;;   lib/tables.scm  : the tables of the expander for all these libraries
;; and each of these files compiled (.code) : these are the ones loaded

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


(define sources '("expander/r7rs.scm" "expander/writer.scm" "expander/ports.scm" "expander/reader.scm"))
(define parser-sources '("expander/expander.scm" "expander/standard.scm" "expander/dump.scm"))
(for-each (lambda (f) (load (string-append "../" f))) (append sources parser-sources))
(import (only (skint hidden) compile-to-thunk-code expand))

(define libraries '((Scheme+) (Scheme+ match) (Scheme+ array) (Scheme+ source-locations)
		    (SRFI-105 SRFI-105-curly-infix) (SRFI-105 annot+) (SRFI-105 parser-common) (SRFI-105 skint-writer) (SRFI-110 kernel)))
(define status 0)
(for-each
 (lambda (name)
   (guard (e (#t (set! status 1) (x:warning name ":" (if (or (error-object? e) (failure-object? e)) (r7:error-text e) e))))
     (if (not (x:find-library name)) (error "unknown library"))))
 libraries)
(if (> status 0) (exit status))

(define runtime (x:needed '((Scheme+))))
(define all (x:needed libraries))

(define (show port . l) (for-each (lambda (x) (display x port)) l) (newline port))
(define (copy-file file port)
  (call-with-input-file file (lambda (in) (let loop ((line (read-line in))) (if (not (eof-object? line)) (begin (show port line) (loop (read-line in))))))))
(define (write-title file port) (show port ";; " file " : made by make , from the sources of Scheme+ for Skint ; do not edit") (newline port))
(define (write-libraries file sources libraries)
  (call-with-output-file file
    (lambda (port)
      (write-title file port)
      (for-each (lambda (f) (copy-file f port)) sources)
      (for-each (lambda (l) (newline port) (show port ";; " (vector-ref l 1)) (for-each (lambda (form) (x:write-code form port)) (vector-ref l 4))) libraries))))
(write-libraries "lib/scheme+.scm" sources runtime)
(write-libraries "lib/parser.scm" parser-sources (r7:filter (lambda (l) (not (memq l runtime))) all))
(for-each
 (lambda (file)
   (call-with-output-file (string-append "lib/" file)
     (lambda (port)
       (write-title (string-append "lib/" file) port)
       (for-each (lambda (f) (show port "(load (string-append (get-environment-variable \"SCHEME_PLUS_SKINT_HOME\") \"/lib/" f "\"))"))
		 '("scheme+.code" "parser.code" "tables.code"))
       (show port "(set! x:evaluate? #f)")
       (x:program (x:read-file file) (lambda (form) (x:write-code form port))))))
 '("curly-infix2prefix4skint.scm" "sweet-infix2prefix4skint.scm"))
(call-with-output-file "lib/tables.scm" (lambda (port) (x:dump-tables all runtime port)))


;; ---------- file.scm -> file.code : the code that the compiler of Skint gives , a string for each form , read much faster than the
;; source (0.03 s in place of 0.5 s for lib/scheme+.scm). A definition is written as an assignment of the global location.

(define (location name) (cadr (expand name)))
(define (cores c)
  (case (and (pair? c) (car c))
    ((begin) (apply append (map cores (cdr c))))
    ((define) (list (list 'set! (location (cadr c)) (caddr c))))
    (else (list c))))
(define (compile-file name)
  (let ((in (open-input-file (string-append "lib/" name ".scm"))) (file (string-append "lib/" name ".code")))
    (call-with-output-file file
      (lambda (port)
	(write-title file port)
	(show port "(import (only (skint hidden) closure deserialize-code))")
	(let loop ()
	  (let ((form (read in)))
	    (if (not (eof-object? form))
		(begin
		  (if (not (and (pair? form) (eq? (car form) 'import))) ; the imported names are already replaced by their locations
		      (for-each (lambda (core) (display "((closure (deserialize-code " port) (write (compile-to-thunk-code core) port) (show port ")))")) (cores (expand form))))
		  (loop)))))))
    (close-port in)))
(for-each compile-file '("scheme+" "parser" "tables" "curly-infix2prefix4skint" "sweet-infix2prefix4skint"))
(show (current-output-port) (length all) " libraries expanded")
(exit 0)
