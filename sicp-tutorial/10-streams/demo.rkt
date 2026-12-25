#lang sicp
;; 10 流与惰性求值 —— 演示程序
;; 运行：racket demo.rkt

(define (stream-car s) (car s))
(define (stream-cdr s) (force (cdr s)))

(define (integers-from n)
  (cons-stream n (integers-from (+ n 1))))

(define (stream-map proc s)
  (if (stream-null? s)
      the-empty-stream
      (cons-stream (proc (stream-car s))
                   (stream-map proc (stream-cdr s)))))

(define (stream-filter pred s)
  (cond ((stream-null? s) the-empty-stream)
        ((pred (stream-car s))
         (cons-stream (stream-car s)
                      (stream-filter pred (stream-cdr s))))
        (else (stream-filter pred (stream-cdr s)))))

(define (stream-map2 proc s1 s2)
  (if (or (stream-null? s1) (stream-null? s2))
      the-empty-stream
      (cons-stream (proc (stream-car s1) (stream-car s2))
                   (stream-map2 proc (stream-cdr s1) (stream-cdr s2)))))

(define (stream-take s n)
  (if (or (= n 0) (stream-null? s))
      '()
      (cons (stream-car s)
            (stream-take (stream-cdr s) (- n 1)))))

(define (stream-ref s n)
  (if (= n 0)
      (stream-car s)
      (stream-ref (stream-cdr s) (- n 1))))

(define (stream-fold proc init s n)
  (if (= n 0)
      init
      (stream-fold proc
                   (proc init (stream-car s))
                   (stream-cdr s)
                   (- n 1))))

(define (print-list lst)
  (if (null? lst)
      (newline)
      (begin (display (car lst))
             (if (null? (cdr lst))
                 (newline)
                 (begin (display " ")
                        (print-list (cdr lst)))))))

(define (show label lst)
  (display label)
  (display ": ")
  (print-list lst))

(define (square x) (* x x))

(define integers (integers-from 1))
(define evens (stream-filter even? integers))
(define even-squares (stream-map square evens))

(define (sieve s)
  (cons-stream (stream-car s)
               (sieve (stream-filter
                       (lambda (x)
                         (not (= 0 (remainder x (stream-car s)))))
                       (stream-cdr s)))))

(define primes (sieve (integers-from 2)))

(define fibs
  (cons-stream 0
               (cons-stream 1
                            (stream-map2 + fibs (stream-cdr fibs)))))

(display "===== 流与惰性求值 =====\n")
(show "自然数前 8 项" (stream-take integers 8))
(show "偶数前 5 项" (stream-take evens 5))
(show "偶数平方前 5 项" (stream-take even-squares 5))
(show "素数前 10 项" (stream-take primes 10))
(display "偶数平方前 5 项之和: ")
(display (stream-fold + 0 even-squares 5))
(newline)
(show "斐波那契前 10 项" (stream-take fibs 10))
(display "斐波那契第 20 项: ")
(display (stream-ref fibs 20))
(newline)
