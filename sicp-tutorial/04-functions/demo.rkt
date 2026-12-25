#lang sicp
;; 04 函数 —— 演示程序：烘焙配方换算器
;; 场景：把 4 人份的配方换算成任意人数，再加上价格与几何小工具。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 基本函数：按人数缩放 ----------
(define (scale amount people)          ; 原配方是 4 人份
  (* amount (/ people 4)))

(show "200g 面粉给 6 人" (scale 200 6))     ; 300

;; ---------- 2. 多表达式函数体：中间是副作用，最后一个是返回值 ----------
(define (announce-scale amount people)
  (display "scaling ") (display amount)
  (display "g for ") (display people) (display " people")
  (newline)
  (scale amount people))

(show "换算结果" (announce-scale 120 8))   ; 先打印一行，再输出 换算结果: 240

;; ---------- 3. lambda：匿名函数 ----------
(define double (lambda (x) (* 2 x)))
(show "double 21" (double 21))                                   ; 42
(show "匿名调用" ((lambda (a b) (+ (* a a) (* b b))) 3 4))       ; 25

;; ---------- 4. let：同时绑定两个中间结果 ----------
(define (ring-area r1 r2)               ; 外圆半径 r1，内圆半径 r2
  (let ((outer (* 3.14 r1 r1))
        (inner (* 3.14 r2 r2)))
    (- outer inner)))
(show "圆环面积 3,1" (ring-area 3 1))   ; 25.119999999999997（浮点误差）

;; ---------- 5. let*：后一步依赖前一步 ----------
(define (final-price price)
  (let* ((discounted (* price 4/5))        ; 先打 8 折
         (with-tax (* discounted 21/20)))  ; 再加 5% 税
    with-tax))
(show "100 元最终价" (final-price 100))    ; 84

;; ---------- 6. 内部 define：只在本函数里用的小工具 ----------
(define (hypotenuse a b)
  (define (sq x) (* x x))
  (sqrt (+ (sq a) (sq b))))
(show "斜边 6,8" (hypotenuse 6 8))          ; 10

;; ---------- 7. 作用域与遮蔽 ----------
(define title "Racket")
(define (greet title)                   ; 参数 title 遮蔽全局 title
  (string-append "Hello, " title))
(show "greet" (greet "Ada"))            ; "Hello, Ada"
(show "全局 title 没变" title)          ; "Racket"
