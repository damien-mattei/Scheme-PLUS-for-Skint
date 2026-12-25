;; r7rs.scm
;; Skint version , written for Scheme+ for Skint

;; What the programs converted by Scheme+ and its libraries use and that Skint does not give : Skint has all of R7RS , with its own
;; names , that the expander (expander.scm) keeps as they are ; here are a part of SRFI 1 , 13 and 69 , and what the libraries
;; of Scheme+ ask of (skint base). r7:f is written for the f of a library when r7:f exists.
;; make compiles this file at the beginning of lib/scheme+.scm , that every converted program loads.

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


(define r7:aliases '((map-in-order . map) (append! . append) (first . car) (second . cadr) (third . caddr)))


;; the value of (if #f #f) , #f in Skint : an object that is not #f , as in the other Schemes and in Racket (void)
(define r7:void (void))


;; for-each of Skint gives #f too
(define (r7:for-each f l . more)
  (if (null? more)
      (let loop ((l l)) (if (null? l) r7:void (begin (f (car l)) (loop (cdr l)))))
      (begin (apply for-each f l more) r7:void)))
(define (r7:vector-for-each f . vectors) (apply vector-for-each f vectors) r7:void)


;; ---------- numbers

;; exact-integer? and exact? of Skint are an error for an object that is not a number
(define (r7:exact-integer? x) (and (number? x) (integer? x) (exact? x)))

;; the fixnums of Racket , that the type annotation of Scheme+ knows (61 bits) ; the fixnums of Skint have 30 bits , its integers have
;; no limit , and the annotated code uses its generic operations
(define r7:greatest-fixnum (- (expt 2 60) 1))
(define (r7:fixnum? x) (or (fixnum? x) (and (bignum? x) (<= (- -1 r7:greatest-fixnum) x r7:greatest-fixnum))))

;; string->number of Skint is an error for some texts that are not numbers (1+)
(define (r7:string->number s . radix) (guard (e (#t #f)) (apply string->number s radix)))


;; ---------- SRFI 1

(define (r7:xcons a b) (cons b a))
(define (r7:any pred l . ls)
  (if (null? ls)
      (let loop ((l l)) (and (pair? l) (if (null? (cdr l)) (pred (car l)) (or (pred (car l)) (loop (cdr l))))))
      (let loop ((ls (cons l ls))) (and (r7:every1 pair? ls) (or (apply pred (map car ls)) (loop (map cdr ls)))))))
(define (r7:every1 pred l) (or (null? l) (and (pred (car l)) (r7:every1 pred (cdr l)))))
(define (r7:every pred l . ls)
  (if (null? ls)
      (let loop ((l l)) (or (not (pair? l)) (if (null? (cdr l)) (pred (car l)) (and (pred (car l)) (loop (cdr l))))))
      (let loop ((ls (cons l ls)) (last #t))
	(if (r7:every1 pair? ls) (let ((v (apply pred (map car ls)))) (and v (loop (map cdr ls) v))) last))))
(define (r7:fold f acc l . ls)
  (if (null? ls)
      (let loop ((l l) (acc acc)) (if (pair? l) (loop (cdr l) (f (car l) acc)) acc))
      (let loop ((ls (cons l ls)) (acc acc))
	(if (r7:every1 pair? ls) (loop (map cdr ls) (apply f (append (map car ls) (list acc)))) acc))))
(define (r7:fold-right f acc l . ls)
  (if (null? ls)
      (let loop ((l (reverse l)) (acc acc)) (if (pair? l) (loop (cdr l) (f (car l) acc)) acc))
      (let loop ((ls (cons l ls)))
	(if (r7:every1 pair? ls) (apply f (append (map car ls) (list (loop (map cdr ls))))) acc))))
(define (r7:reduce f default l) (if (null? l) default (r7:fold f (car l) (cdr l))))
(define (r7:reduce-right f default l)
  (if (null? l) default (let loop ((l l)) (if (pair? (cdr l)) (f (car l) (loop (cdr l))) (car l)))))
(define (r7:unfold stop? mapper successor seed . tail)
  (let loop ((seed seed) (acc '()))
    (if (stop? seed) (append (reverse acc) (if (pair? tail) ((car tail) seed) '())) (loop (successor seed) (cons (mapper seed) acc)))))
(define (r7:unfold-right stop? mapper successor seed . tail)
  (let loop ((seed seed) (acc (if (pair? tail) (car tail) '()))) (if (stop? seed) acc (loop (successor seed) (cons (mapper seed) acc)))))
(define (r7:filter pred l) (let loop ((l l) (acc '())) (if (pair? l) (loop (cdr l) (if (pred (car l)) (cons (car l) acc) acc)) (reverse acc))))
(define (r7:remove pred l) (r7:filter (lambda (x) (not (pred x))) l))
(define (r7:partition pred l) (values (r7:filter pred l) (r7:remove pred l)))
(define (r7:filter-map f l . ls) (r7:filter values (apply map (lambda args (apply f args)) l ls)))
(define (r7:append-map f l . ls) (apply append (apply map (lambda args (apply f args)) l ls)))
(define (r7:find-tail pred l) (let loop ((l l)) (and (pair? l) (if (pred (car l)) l (loop (cdr l))))))
(define (r7:find pred l) (let ((t (r7:find-tail pred l))) (and t (car t))))
(define (r7:list-index pred l . ls)
  (let loop ((ls (cons l ls)) (i 0)) (and (r7:every1 pair? ls) (if (apply pred (map car ls)) i (loop (map cdr ls) (+ i 1))))))
(define (r7:count pred l . ls)
  (let loop ((ls (cons l ls)) (n 0)) (if (r7:every1 pair? ls) (loop (map cdr ls) (if (apply pred (map car ls)) (+ n 1) n)) n)))
(define (r7:iota n . r)
  (let ((start (if (pair? r) (car r) 0)) (step (if (and (pair? r) (pair? (cdr r))) (cadr r) 1)))
    (do ((i (- n 1) (- i 1)) (l '() (cons (+ start (* i step)) l))) ((< i 0) l))))
(define (r7:last l) (car (last-pair l)))
(define (r7:take l k) (let loop ((l l) (k k) (acc '())) (if (= k 0) (reverse acc) (loop (cdr l) (- k 1) (cons (car l) acc)))))
(define (r7:drop l k) (if (= k 0) l (r7:drop (cdr l) (- k 1))))
(define (r7:proper-length l) (let loop ((l l) (n 0)) (if (pair? l) (loop (cdr l) (+ n 1)) n)))
(define (r7:take-right l k) (r7:drop l (- (r7:proper-length l) k)))
(define (r7:drop-right l k) (r7:take l (- (r7:proper-length l) k)))
(define (r7:split-at l k) (values (r7:take l k) (r7:drop l k)))
(define (r7:take-while pred l) (let loop ((l l) (acc '())) (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (reverse acc))))
(define (r7:drop-while pred l) (let loop ((l l)) (if (and (pair? l) (pred (car l))) (loop (cdr l)) l)))
(define (r7:span pred l) (values (r7:take-while pred l) (r7:drop-while pred l)))
(define (r7:break pred l) (r7:span (lambda (x) (not (pred x))) l))
(define (r7:delete x l . same) (let ((same? (if (pair? same) (car same) equal?))) (r7:remove (lambda (y) (same? x y)) l)))
(define (r7:delete-duplicates l . same)
  (let ((same? (if (pair? same) (car same) equal?)))
    (let loop ((l l) (acc '()))
      (if (pair? l) (loop (cdr l) (if (r7:any (lambda (y) (same? y (car l))) acc) acc (cons (car l) acc))) (reverse acc)))))
(define (r7:concatenate ls) (apply append ls))
(define (r7:append-reverse a b) (if (pair? a) (r7:append-reverse (cdr a) (cons (car a) b)) b))
(define (r7:alist-cons a b l) (cons (cons a b) l))
(define (r7:alist-copy l) (map (lambda (p) (if (pair? p) (cons (car p) (cdr p)) p)) l))
(define (r7:alist-delete x l . same) (let ((same? (if (pair? same) (car same) equal?))) (r7:remove (lambda (p) (same? x (car p))) l)))
(define (r7:list-tabulate n f) (map f (r7:iota n)))
(define (r7:make-initialized-list n f) (r7:list-tabulate n f))
(define (r7:proper-list? x) (list? x))
(define (r7:list? x) (r7:proper-list? x)) ; list? of Skint is true for an improper list
(define (r7:dotted-list? x) (cond ((pair? x) (r7:dotted-list? (cdr x))) (else (not (null? x)))))
(define (r7:null-list? x) (null? x))
(define (r7:not-pair? x) (not (pair? x)))
(define (r7:fourth l) (list-ref l 3))
(define (r7:fifth l) (list-ref l 4))
(define (r7:unzip1 l) (map car l))
(define (r7:zip l . ls) (apply map list l ls))
(define (r7:lset-adjoin same? l . xs) (r7:fold (lambda (x l) (if (r7:any (lambda (y) (same? y x)) l) l (cons x l))) l xs))
(define (r7:lset-union same? . ls)
  (r7:reduce (lambda (l acc) (r7:fold (lambda (x acc) (if (r7:any (lambda (y) (same? y x)) acc) acc (cons x acc))) acc l)) '() ls))
(define (r7:lset-intersection same? l . ls) (r7:filter (lambda (x) (r7:every1 (lambda (m) (r7:any (lambda (y) (same? x y)) m)) ls)) l))
(define (r7:lset-difference same? l . ls)
  (r7:filter (lambda (x) (r7:every1 (lambda (m) (not (r7:any (lambda (y) (same? x y)) m))) ls)) l))


;; ---------- hash tables (SRFI 69) : an own one , the eq? tables of (srfi 69) of Skint do not accept a procedure as key and find the
;; place of a pair from its contents. A key that is not a symbol , a number , a character or a string (compared by equal?) has no
;; number in Skint (the objects move in memory) : such keys (procedures , ports , pairs with eq?) are in one list.
;; a table : #(entries number-of-entries) , entries : a vector of lists ((key . value) ...) , the last one : the keys without number

(import (only (skint hidden) immediate-hash))

(define-record-type hash-table
  (r7:new-table same? equal entries count)
  hash-table?
  (same? r7:table-same?)
  (equal r7:table-equal?)
  (entries r7:table-entries r7:set-table-entries!)
  (count r7:hash-table-size r7:set-table-count!))

(define r7:table-size 64)
(define (r7:make-hash-table . args) ; [comparison , or its name] ...
  (let ((same? (cond ((null? args) equal?) ((procedure? (car args)) (car args)) (else (case (car args) ((eq?) eq?) ((eqv?) eqv?) (else equal?))))))
    (r7:new-table (cond ((eq? same? eq?) eq?) ((eq? same? eqv?) eqv?) (else same?)) (not (or (eq? same? eq?) (eq? same? eqv?))) (make-vector (+ r7:table-size 1) '()) 0)))

(define (r7:hash-code x n) ; from 0 to n - 1
  (cond ((symbol? x) (immediate-hash x n))
	((fixnum? x) (immediate-hash x n))
	((char? x) (immediate-hash x n))
	((string? x)
	 (let ((l (string->list x))) ; string-ref goes through a string that has characters outside ASCII
	   (let loop ((l l) (h 31)) (if (pair? l) (loop (cdr l) (remainder (+ (* h 37) (char->integer (car l))) 13999981)) (remainder h n)))))
	((pair? x) (let loop ((x x) (h 7) (k 8)) (if (and (pair? x) (> k 0)) (loop (cdr x) (remainder (+ (* h 31) (r7:hash-code (car x) 9973)) 9973) (- k 1)) (remainder h n))))
	((vector? x) (remainder (vector-length x) n))
	((number? x) (if (and (exact? x) (integer? x)) (remainder (abs x) n) 0))
	(else 0)))
(define (r7:place table key) ; the index of the list of the key
  (let ((n (- (vector-length (r7:table-entries table)) 1)))
    (cond ((or (symbol? key) (fixnum? key) (char? key)) (immediate-hash key n))
	  ((r7:table-equal? table) (if (or (procedure? key) (hash-table? key)) n (r7:hash-code key n)))
	  (else n))))
(define (r7:entry table key)
  (let ((l (vector-ref (r7:table-entries table) (r7:place table key))) (same? (r7:table-same? table)))
    (if (or (eq? same? eq?) (symbol? key)) (assq key l) (let loop ((l l)) (and (pair? l) (if (same? key (caar l)) (car l) (loop (cdr l))))))))
(define (r7:add-entry! table entry)
  (let ((i (r7:place table (car entry))) (v (r7:table-entries table))) (vector-set! v i (cons entry (vector-ref v i)))))
(define (r7:hash-table-set! table key value)
  (let ((p (r7:entry table key)))
    (if p
	(set-cdr! p value)
	(let ((count (+ (r7:hash-table-size table) 1)) (v (r7:table-entries table)))
	  (r7:set-table-count! table count)
	  (if (> count (* 2 (vector-length v))) ; four times larger
	      (begin
		(r7:set-table-entries! table (make-vector (+ (* 4 (- (vector-length v) 1)) 1) '()))
		(vector-for-each (lambda (l) (for-each (lambda (p) (r7:add-entry! table p)) l)) v)))
	  (r7:add-entry! table (cons key value))))
    r7:void))
;; the value , or #f (the expander) ; r7:hash-table-ref is the one of SRFI 69
(define (hash-table-ref table key) (let ((p (r7:entry table key))) (and p (cdr p))))
(define (r7:hash-table-ref table key . r)
  (let ((p (r7:entry table key)))
    (cond (p (if (and (pair? r) (pair? (cdr r))) ((cadr r) (cdr p)) (cdr p)))
	  ((pair? r) ((car r)))
	  (else (error "hash-table-ref: no value for the key" key)))))
(define (r7:hash-table-ref/default table key default) (let ((p (r7:entry table key))) (if p (cdr p) default)))
(define (r7:hash-table-exists? table key) (and (r7:entry table key) #t))
(define r7:hash-table-contains? r7:hash-table-exists?)
(define (r7:hash-table-delete! table key)
  (let ((p (r7:entry table key)))
    (if p
	(let ((v (r7:table-entries table)) (i (r7:place table key)))
	  (vector-set! v i (r7:filter (lambda (q) (not (eq? p q))) (vector-ref v i)))
	  (r7:set-table-count! table (- (r7:hash-table-size table) 1))))
    r7:void))
(define (r7:hash-table->alist table) (apply append (map (lambda (l) (map (lambda (p) (cons (car p) (cdr p))) l)) (vector->list (r7:table-entries table)))))
(define (r7:hash-table-keys table) (map car (r7:hash-table->alist table)))
(define (r7:hash-table-values table) (map cdr (r7:hash-table->alist table)))
(define (r7:hash-table-walk table f) (for-each (lambda (p) (f (car p) (cdr p))) (r7:hash-table->alist table)))
(define (r7:hash-table-fold table f acc) (r7:fold (lambda (p acc) (f (car p) (cdr p) acc)) acc (r7:hash-table->alist table)))
(define (r7:hash-table-update! table key f . r) (r7:hash-table-set! table key (f (apply r7:hash-table-ref table key r))))
(define (r7:hash-table-update!/default table key f default) (r7:hash-table-set! table key (f (r7:hash-table-ref/default table key default))))
(define (r7:hash-table-copy table . ignored)
  (let ((new (r7:make-hash-table (r7:table-same? table)))) (for-each (lambda (p) (r7:hash-table-set! new (car p) (cdr p))) (r7:hash-table->alist table)) new))
(define (r7:alist->hash-table l . args)
  (let ((table (apply r7:make-hash-table args))) (for-each (lambda (p) (if (not (r7:entry table (car p))) (r7:hash-table-set! table (car p) (cdr p)))) l) table))
(define (r7:hash x . bound) (r7:hash-code x (if (pair? bound) (car bound) 15760399)))
(define r7:string-hash r7:hash)


;; ---------- SRFI 13 , a part

(define (r7:string-null? s) (= (string-length s) 0))
(define (r7:string-prefix? p s) (and (<= (string-length p) (string-length s)) (string=? p (substring s 0 (string-length p)))))
(define (r7:string-suffix? p s) (let ((n (string-length s)) (m (string-length p))) (and (<= m n) (string=? p (substring s (- n m))))))
(define (r7:string-join l . r)
  (let ((sep (if (pair? r) (car r) " ")))
    (if (null? l) "" (apply string-append (car l) (r7:append-map (lambda (s) (list sep s)) (cdr l))))))
(define (r7:string-contains s p) (string-position p s))
(define (r7:string-take s n) (substring s 0 n))
(define (r7:string-drop s n) (substring s n))
(define (r7:string-take-right s n) (substring s (- (string-length s) n)))
(define (r7:string-drop-right s n) (substring s 0 (- (string-length s) n)))



;; ---------- errors : an error of Skint itself is not an error object of R7RS , it is a failure (failure-object?)

(define (r7:error-object? e) (or (error-object? e) (failure-object? e)))
(define (r7:error-object-message e) (if (failure-object? e) (failure-object-message e) (error-object-message e)))
(define (r7:error-object-irritants e) (if (failure-object? e) (failure-object-irritants e) (error-object-irritants e)))
(define (r7:error-text e) ; the message and the irritants
  (let ((port (open-output-string)) (message (r7:error-object-message e)))
    (if (string? message) (display message port) (write message port))
    (for-each (lambda (x) (write-char #\space port) (write x port)) (r7:error-object-irritants e))
    (get-output-string port)))

;; the value of a variable that is defined nowhere is in Skint a symbol , repl://?name , without any error : the converter writes
;; (r7:defined name 'repl://?name) in place of a name that the program does not define
(define (r7:defined value undefined) (if (eq? value undefined) (error "undefined variable:" (r7:source-name (string-copy (symbol->string undefined) 8))) value))
(define (r7:source-name s) (string->symbol (if (and (> (string-length s) 5) (string=? (substring s 0 5) "user:")) (string-copy s 5) s)))


;; ---------- records : the ones of Skint , that keeps neither the name nor the fields of a type : the expander writes a call of
;; r7:record-type! after each define-record-type

(define r7:record-types '()) ; ((type name field ...) ...)
(define (r7:record-type! type name fields) (set! r7:record-types (cons (cons type (cons name fields)) r7:record-types)))
(define (r7:rtd-name type) (let ((p (assq type r7:record-types))) (and p (cadr p))))
(define (r7:rtd-field-names type) (let ((p (assq type r7:record-types))) (if p (cddr p) '())))
(define (r7:rtd-field type field) ; the index of a field
  (let loop ((l (r7:rtd-field-names type)) (i 0))
    (cond ((null? l) (error "record: unknown field" field)) ((eq? (car l) field) i) (else (loop (cdr l) (+ i 1))))))
(define (r7:rtd-accessor type field) (let ((i (r7:rtd-field type field))) (lambda (record) (record-ref record i))))
(define (r7:rtd-mutator type field) (let ((i (r7:rtd-field type field))) (lambda (record value) (record-set! record i value))))


;; ---------- strings , symbols , ports

;; the characters of a string that has some outside ASCII are long to reach in Skint (string-ref , string->list , string->vector and
;; read-string , list->string go through the string for each one : 0.5 s for 15000 characters) ; read-char of a port is not
(define (r7:read-characters port k) ; the list of the next characters , k at most when k is a number
  (let loop ((l '()) (k k))
    (let ((c (if (eqv? k 0) (eof-object) (read-char port)))) (if (eof-object? c) (reverse! l) (loop (cons c l) (and k (- k 1)))))))
(define (r7:string->list s . range) (if (pair? range) (r7:string->list (apply string-copy s range)) (r7:read-characters (open-input-string s) #f)))
(define (r7:string->vector s . range) (list->vector (apply r7:string->list s range)))
(define (r7:list->string l) ; the same for a long string
  (if (< (length l) 64)
      (list->string l)
      (let ((port (open-output-string))) (for-each (lambda (c) (write-char c port)) l) (get-output-string port))))
(define (r7:read-string k . port)
  (let ((l (r7:read-characters (if (pair? port) (car port) (current-input-port)) k))) (if (and (null? l) (> k 0)) (eof-object) (r7:list->string l))))

(define r7:symbol-count 0)
(define (gensym . prefix) ; a new symbol , that a program can not write by chance
  (set! r7:symbol-count (+ r7:symbol-count 1))
  (string->symbol (string-append "{" (if (pair? prefix) (car prefix) "g") "}-" (number->string r7:symbol-count))))
(define (with-output-to-string thunk)
  (let ((port (open-output-string))) (parameterize ((current-output-port port)) (thunk)) (get-output-string port)))
(define (object->string x . write?)
  (let ((port (open-output-string))) (if (and (pair? write?) (not (car write?))) (display x port) (write x port)) (get-output-string port)))


;; ---------- the names of the operators : Skint does not keep the name of a procedure , the libraries of Scheme+ give those of the operators

(define r7:procedure-names '()) ; ((procedure . name) ...)
(define (r7:name-procedures! procedures names) (set! r7:procedure-names (append (map cons procedures names) r7:procedure-names)))
(define (r7:procedure-name p) (let ((a (assq p r7:procedure-names))) (and a (cdr a))))
(r7:name-procedures! (list + - * / < > <= >= = expt equal? quotient remainder modulo) '(+ - * / < > <= >= = expt equal? quotient remainder modulo))


;; ---------- the environment of the programs

(define r7:environment (interaction-environment))
(define (rootlet) r7:environment)
;; the value of a name that is bound nowhere is the symbol repl://?name ; the name of a macro is an error
(define (r7:binding name) ; #f (not bound) , variable or syntax
  (guard (e (#t 'syntax))
    (let ((v (eval name r7:environment)))
      (if (and (symbol? v) (string=? (symbol->string v) (string-append "repl://?" (symbol->string name)))) #f 'variable))))
(define (defined? name . environment) (eq? (r7:binding name) 'variable))
(define (symbol->value name . environment) (and (defined? name) (eval name r7:environment)))


;; ---------- the identifiers renamed by the macros (expander.scm) : syntax->datum of Scheme+ takes away the renaming

(define x:aliases (r7:make-hash-table eq?)) ; alias -> (symbol . environment)
(define (x:base id) (let ((a (hash-table-ref x:aliases id))) (if a (x:base (car a)) id)))

(define (x:strip x) ; a datum without alias ; the same object when there is none
  (cond ((symbol? x) (x:base x))
	((pair? x) (let ((a (x:strip (car x))) (d (x:strip (cdr x)))) (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x) (let* ((l (vector->list x)) (new (map x:strip l))) (if (r7:every eq? new l) x (list->vector new))))
	(else x)))
