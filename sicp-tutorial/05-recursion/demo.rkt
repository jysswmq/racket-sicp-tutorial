#lang sicp
;; 05 递归与迭代（循环）—— 演示程序：折纸登珠峰与循环小工具
;; 一张 0.1mm 厚的纸不断对折，折多少次能超过珠穆朗玛峰的高度（8848860 mm）？

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. named let：不断翻倍直到超过目标 ----------
(define (paper-folds thickness target)
  (let loop ((t thickness) (n 0))
    (if (>= t target)
        n
        (loop (* t 2) (+ n 1)))))
(show "0.1mm 纸折到 8848860mm 需要次数" (paper-folds 0.1 8848860))  ; 27

;; ---------- 2. 快速幂：指数减半 ----------
(define (square x) (* x x))
(define (fast-expt b n)
  (cond ((= n 0) 1)
        ((even? n) (square (fast-expt b (quotient n 2))))
        (else (* b (fast-expt b (- n 1))))))
(show "3^20" (fast-expt 3 20))                  ; 3486784401

;; ---------- 3. 普通递归：各位数字之和 ----------
(define (digit-sum n)
  (if (< n 10)
      n
      (+ (remainder n 10) (digit-sum (quotient n 10)))))
(show "20261224 的数位和" (digit-sum 20261224)) ; 19

;; ---------- 4. do 循环：打印 1~6 的平方 ----------
(display "1~6 的平方: ")
(do ((i 1 (+ i 1)))
    ((> i 6))
  (display (* i i)) (display " "))
(newline)                                        ; 1 4 9 16 25 36

;; ---------- 5. for-each：逐个打招呼 ----------
(for-each (lambda (name)
            (display "Hello, ")
            (display name)
            (newline))
          '("Ada" "Grace" "Alan"))

;; ---------- 6. 汉诺塔：树形递归 ----------
(define (hanoi n from to via)
  (if (> n 0)
      (begin
        (hanoi (- n 1) from via to)
        (display "move disk ") (display n)
        (display ": ") (display from) (display " -> ") (display to)
        (newline)
        (hanoi (- n 1) via to from))))

(display "汉诺塔 3 层：") (newline)
(hanoi 3 "A" "C" "B")
