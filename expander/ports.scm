;; ports.scm
;; Skint version , written for Scheme+ for Skint (from chibi-ports.sld of Scheme+ for Chibi)

;; The texts read by the readers of SRFI 105 and SRFI 110 , and by r7:read (reader.scm). A port of Skint does not give its place : the
;; converters open the file with r7:open-input-text , that gives a text port , which knows the line , the column and the index of its
;; next character. The procedures r7:read-char , r7:peek-char ... read a text port , or a port of Skint.
;; The characters are in a vector : string-ref of Skint goes through the string when it has a character outside ASCII.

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


(define-record-type r7:text-port
  (r7:make-text-port characters index line column)
  r7:text-port?
  (characters r7:port-characters)
  (index r7:port-index r7:set-port-index!)
  (line r7:port-line r7:set-port-line!) ; from 1
  (column r7:port-column r7:set-port-column!)) ; from 0

(define (r7:open-input-text text) (r7:make-text-port (r7:string->vector text) 0 1 0))
(define (r7:open-input-text-file file)
  (r7:make-text-port (list->vector (call-with-input-file file (lambda (port) (r7:read-characters port #f)))) 0 1 0))

(define (r7:peek-text port)
  (let ((v (r7:port-characters port)) (i (r7:port-index port))) (if (< i (vector-length v)) (vector-ref v i) (eof-object))))
(define (r7:read-text port)
  (let ((c (r7:peek-text port)))
    (if (char? c)
	(begin
	  (r7:set-port-index! port (+ (r7:port-index port) 1))
	  (if (char=? c #\newline)
	      (begin (r7:set-port-line! port (+ (r7:port-line port) 1)) (r7:set-port-column! port 0))
	      (r7:set-port-column! port (+ (r7:port-column port) 1)))))
    c))

(define (r7:read-char . port)
  (cond ((null? port) (read-char)) ((r7:text-port? (car port)) (r7:read-text (car port))) (else (read-char (car port)))))
(define (r7:peek-char . port)
  (cond ((null? port) (peek-char)) ((r7:text-port? (car port)) (r7:peek-text (car port))) (else (peek-char (car port)))))
(define (r7:read-line . port)
  (cond ((null? port) (read-line))
	((not (r7:text-port? (car port))) (read-line (car port)))
	((eof-object? (r7:peek-text (car port))) (eof-object))
	(else
	 (let loop ((l '()))
	   (let ((c (r7:read-text (car port)))) (if (or (eof-object? c) (char=? c #\newline)) (list->string (reverse l)) (loop (cons c l))))))))

;; the string s , just read on the text port , will be read again
(define (r7:unread-string s port)
  (let ((v (r7:port-characters port)))
    (let loop ((n (string-length s)))
      (if (> n 0)
	  (let ((i (- (r7:port-index port) 1)))
	    (r7:set-port-index! port i)
	    (if (char=? (vector-ref v i) #\newline)
		(begin
		  (r7:set-port-line! port (- (r7:port-line port) 1))
		  (r7:set-port-column! port (let back ((j i)) (if (or (= j 0) (char=? (vector-ref v (- j 1)) #\newline)) (- i j) (back (- j 1))))))
		(r7:set-port-column! port (- (r7:port-column port) 1)))
	    (loop (- n 1)))))))

;; the line , the column and the position (from 1) of the next character , #f #f #f for a port of Skint
(define (r7:port-next-location port)
  (if (r7:text-port? port) (values (r7:port-line port) (r7:port-column port) (+ (r7:port-index port) 1)) (values #f #f #f)))
