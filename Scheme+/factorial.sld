;; Translated from Scheme+ for s7 (factorial.sld) for Skint.

(define-library (Scheme+ factorial)

  (import
	(scheme base)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(Scheme+ skint-compat))

  (export
	!)

  (begin



  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

  ) ; end begin
) ; end library
