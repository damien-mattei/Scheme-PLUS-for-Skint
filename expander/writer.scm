;; writer.scm
;; Skint version , from the one of Scheme+ for s7

;; r7:pretty-print writes code on several lines. The write of Skint writes the numbers , the names and the strings as R7RS.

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


(define r7:abbreviations '((quote . "'") (quasiquote . "`") (unquote . ",") (unquote-splicing . ",@")))
(define (r7:abbreviation x) (and (pair? x) (pair? (cdr x)) (null? (cddr x)) (symbol? (car x)) (let ((a (assq (car x) r7:abbreviations))) (and a (cdr a)))))

(define (r7:put x port)
  (cond ((pair? x)
	 (let ((a (r7:abbreviation x)))
	   (if a
	       (begin (display a port) (r7:put (cadr x) port))
	       (begin
		 (write-char #\( port)
		 (r7:put (car x) port)
		 (let loop ((l (cdr x)))
		   (cond ((pair? l) (write-char #\space port) (r7:put (car l) port) (loop (cdr l)))
			 ((not (null? l)) (display " . " port) (r7:put l port))))
		 (write-char #\) port)))))
	((and (vector? x) (> (vector-length x) 0)) (write-char #\# port) (r7:put (vector->list x) port))
	(else (write x port))))
(define (r7:flat x) (let ((port (open-output-string))) (r7:put x port) (get-output-string port)))

;; what is left of the width limit after x written on one line , or #f when it is wider
(define (r7:left x limit)
  (cond ((< limit 0) #f)
	((pair? x)
	 (let loop ((l x) (limit (- limit 2)))
	   (cond ((not limit) #f)
		 ((pair? l) (let ((left (r7:left (car l) limit))) (loop (cdr l) (and left (- left 1)))))
		 ((null? l) (if (< limit 0) #f limit))
		 (else (r7:left l (- limit 2))))))
	(else (let ((left (- limit (string-length (r7:flat x))))) (if (< left 0) #f left)))))

(define r7:line-width 120)
(define r7:body-forms ; the number of elements on the first line , the body is indented by 2
  '((define . 1) (lambda . 1) (let . 1) (let* . 1) (letrec . 1) (letrec* . 1) (when . 1) (unless . 1) (do . 2) (case . 1) (define-library . 1)
    (define-syntax . 1) (syntax-rules . 1) (def . 1) (let-values . 1) (let*-values . 1) (parameterize . 1) (guard . 1) (begin . 0)))

(define (r7:pretty-print x . port)
  (define out (if (pair? port) (car port) (current-output-port)))
  (define (new-line column) (newline out) (do ((i 0 (+ i 1))) ((= i column)) (write-char #\space out)))
  (define (put x column) ; column : where x begins
    (cond ((or (not (pair? x)) (r7:left x (- r7:line-width column))) (r7:put x out))
	  ((r7:abbreviation x) => (lambda (a) (display a out) (put (cadr x) (+ column (string-length a)))))
	  ((and (symbol? (car x)) (pair? (cdr x)))
	   (let* ((head (r7:flat (car x))) (n (string-length head)) (body (assq (car x) r7:body-forms)))
	     (write-char #\( out)
	     (display head out)
	     (cond (body
		    (let loop ((l (cdr x)) (k (if (and (eq? (car x) 'let) (symbol? (cadr x))) 2 (cdr body))) (c (+ column n 2)))
		      (if (and (> k 0) (pair? l))
			  (begin (write-char #\space out)
				 (put (car l) c)
				 (loop (cdr l) (- k 1) (if (pair? (car l)) c (+ c (string-length (r7:flat (car l))) 1))))
			  (rest l (+ column 2)))))
		   ((< n 24)
		    (write-char #\space out)
		    (put (cadr x) (+ column n 2))
		    (rest (cddr x) (+ column n 2)))
		   (else (rest (cdr x) (+ column 2))))))
	  (else (write-char #\( out) (put (car x) (+ column 1)) (rest (cdr x) (+ column 1)))))
  (define (rest l column)
    (cond ((pair? l) (new-line column) (put (car l) column) (rest (cdr l) column))
	  (else (if (not (null? l)) (begin (new-line column) (display ". " out) (put l (+ column 2)))) (write-char #\) out))))
  (put x 0)
  (newline out))
