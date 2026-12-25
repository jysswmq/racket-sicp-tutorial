#lang racket

(displayln "Hello, Racket!")

(define (square x)
  (* x x))

(displayln (square 7))

(define (sum-list lst)
  (if (empty? lst)
      0
      (+ (first lst) (sum-list (rest lst)))))

(displayln (sum-list '(1 2 3 4 5)))
