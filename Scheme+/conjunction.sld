;; Translated from Scheme+ for s7 (conjunction.sld) for Skint.

(define-library (Scheme+ conjunction)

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
	&&)

  (begin



	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

  ) ; end begin
) ; end library
