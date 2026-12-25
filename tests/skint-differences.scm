;; skint-differences.scm : the known differences of Skint in the tests of Scheme+ (with Racket , the reference)
;; Each entry is (reason form expected actual) , the texts that (tests rackunit) writes for a failed check. A failed check
;; equal to an entry is counted as a known difference of Skint , not as a failure ; a check that fails with another value is a
;; failure.
;; This file is part of Scheme+ for Skint

