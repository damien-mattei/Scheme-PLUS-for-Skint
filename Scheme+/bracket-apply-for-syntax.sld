;; Translated from Scheme+ for s7 (bracket-apply-for-syntax.sld) for Skint.
;; The procedures used by the macros of (Scheme+ bracket-apply) at expansion time.

(define-library (Scheme+ bracket-apply-for-syntax)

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
	(Scheme+ skint-compat)
	(Scheme+ parse-square-brackets)
	(Scheme+ for-next-step)
	(Scheme+ array)
	(Scheme+ slice)
	(Scheme+ overload)
	(Scheme+ block)
	(Scheme+ syntax-case)
	(only (Scheme+ skint-names)
	      fx* fx+ fx-))

  (export
	typed-indexes)

  (begin



  ;; the indexes between [ ] , parsed as by $bracket-apply-vector$ (an infix expression in [ ] : {v[i + 1]})
  (define (typed-indexes arg-brackets)
    (parse-square-brackets-arguments-lister-syntax arg-brackets
                                                   (list (cons '* (syntax fx*))
                                                         (cons '- (syntax fx-))
                                                         (cons '+ (syntax fx+))
                                                         (cons '/ (syntax fxquotient)))))

  ) ; end begin
) ; end library
