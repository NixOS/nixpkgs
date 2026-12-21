(declare-const x Int)

(assert (> x 0))
(assert (< x 2))

(check-sat)

(eval x)
