#lang sicp
;; 07 高阶函数 —— 演示程序：成绩单与函数小工厂
;; 场景：把“对每一项做什么”做成参数，现场造出各种专用函数。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 过程作为参数：抽象的求和模板 ----------
(define (sum term a next b)
  (if (> a b)
      0
      (+ (term a)
         (sum term (next a) next b))))

(show "1..10 平方和" (sum (lambda (x) (* x x)) 1 inc 10))               ; 385
(show "1..10 裂项和" (sum (lambda (x) (/ 1 (* x (+ x 1)))) 1 inc 10))   ; 10/11

;; ---------- 2. 过程作为返回值：闭包记住配置 ----------
(define (make-greeter greeting)
  (lambda (name) (string-append greeting ", " name "!")))

(define hello (make-greeter "Hello"))
(define hi (make-greeter "Hi"))
(show "hello Ada" (hello "Ada"))            ; "Hello, Ada!"
(show "hi Ada" (hi "Ada"))                  ; "Hi, Ada!"
(show "hello Alan" (hello "Alan"))          ; "Hello, Alan!"

;; ---------- 3. 返回的函数可以再包装：twice ----------
(define (twice f)
  (lambda (x) (f (f x))))
(show "twice inc 5" ((twice inc) 5))                            ; 7
(show "twice square 3" ((twice (lambda (x) (* x x))) 3))        ; 81

;; ---------- 4. map：对成绩表逐项变换 ----------
(define scores (list 58 72 95 40 88))
(show "map 平方" (map (lambda (x) (* x x)) '(1 2 3 4)))          ; (1 4 9 16)
(show "map + 多个表" (map + '(1 2 3) '(10 20 30)))               ; (11 22 33)
(show "不及格加 5 分后" (map (lambda (s) (if (>= s 60) s (+ s 5))) scores))

;; ---------- 5. for-each：逐个打印，不产生新表 ----------
(display "原始成绩: ")
(for-each (lambda (s) (display s) (display " ")) scores)
(newline)
