#lang sicp
;; 01 变量与基本类型 —— 演示程序：周末采购与时间换算
;; 运行：racket demo.rkt，或 DrRacket 里点 Run。

;; 打印带标签的值（write 能看出类型：字符串带引号，字符带 #\）
(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 定义变量并计算账单 ----------
(define apple-price 6)          ; 苹果 6 元一个
(define apple-count 3)
(define milk-price 12)          ; 牛奶 12 元一盒
(define milk-count 2)
(define bread-price 8)

(define total (+ (* apple-price apple-count)
                 (* milk-price milk-count)
                 bread-price))
(define paid 100)
(define change (- paid total))

(show "总价" total)                      ; 50
(show "找零" change)                     ; 50
(show "4 人均摊（精确）" (/ total 4))    ; 25/2

;; ---------- 2. 精确数与浮点数 ----------
(show "3 人分 2 个披萨（精确）" (/ 2 3))       ; 2/3
(show "3 人分 2 个披萨（浮点）" (/ 2.0 3))     ; 0.6666666666666666
(show "7/2 转成浮点" (exact->inexact 7/2))     ; 3.5

;; ---------- 3. 商、余数、模 ----------
(define seconds 10000)
(show "小时" (quotient seconds 3600))                 ; 2
(show "分钟" (quotient (remainder seconds 3600) 60))  ; 46
(show "秒" (remainder seconds 60))                    ; 40

(show "(-7) 除 3 的商" (quotient -7 3))      ; -2
(show "(-7) 除 3 的余数" (remainder -7 3))   ; -1
(show "(-7) 模 3" (modulo -7 3))             ; 2

;; ---------- 4. 大整数与数学函数 ----------
(show "2 的 64 次方" (expt 2 64))            ; 18446744073709551616（不溢出）
(show "|-24|" (abs -24))                     ; 24
(show "48 和 18 的最大公约数" (gcd 48 18))   ; 6
(show "16 的平方根" (sqrt 16))               ; 4
(show "3.7 下取整" (floor 3.7))              ; 3.0

;; ---------- 5. 类型与谓词 ----------
(show "total 是数字?" (number? total))            ; #t
(show "1/3 是整数?" (integer? 1/3))               ; #f
(show "1/3 是精确数?" (exact? 1/3))               ; #t
(show "3.14 是精确数?" (exact? 3.14))             ; #f
(show "\"Racket\" 是字符串?" (string? "Racket"))  ; #t
(show "'apple 是符号?" (symbol? 'apple))          ; #t
