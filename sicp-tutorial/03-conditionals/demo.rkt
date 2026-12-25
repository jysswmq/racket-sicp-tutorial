#lang sicp
;; 03 条件与判断 —— 演示程序：自动咖啡机的条件判断

;; ---------- 1. 真值陷阱：0 在 Racket 里算真 ----------
(define beans 0)
(display "1. 直接 if beans -> ")
(write (if beans '有豆 '没豆)) (newline)          ; 有豆（坑！）
(display "   正确判断 (> beans 0) -> ")
(write (if (> beans 0) '有豆 '没豆)) (newline)    ; 没豆

;; ---------- 2. 符号与字符串不是一回事 ----------
(define mode 'hot)
(display "2. mode 的值 -> ")
(write mode) (newline)                            ; hot
(display "   (symbol? mode) -> ")
(write (symbol? mode)) (newline)                  ; #t
(display "   (eq? mode 'hot) -> ")
(write (eq? mode 'hot)) (newline)                 ; #t
(display "   (symbol->string mode) -> ")
(write (symbol->string mode)) (newline)           ; "hot"
(display "   (string? \"hot\") -> ")
(write (string? "hot")) (newline)                 ; #t
(display "   (eq? mode \"hot\") -> ")
(write (eq? mode "hot")) (newline)                ; #f

;; ---------- 3. 阶梯判断（cond）：水温 ----------
(define temp 92)
(define water-state
  (cond ((< temp 60) 'cold)
        ((<= temp 80) 'warm)
        ((<= temp 95) 'ready)
        (else 'boiling)))
(display "3. 92 度水温 -> ")
(write water-state) (newline)                     ; ready

;; ---------- 4. 出杯条件（and / or / not）----------
(define has-water? #t)
(define cup-clean? #t)
(define has-beans? #f)
(define has-tea? #t)
(define can-brew?
  (and has-water? cup-clean? (or has-beans? has-tea?)))
(display "4. 可以出杯? -> ")
(write can-brew?) (newline)                       ; #t

;; ---------- 5. 按符号分派（case）：饮品杯型 ----------
(define choice 'latte)
(define cup-size
  (case choice
    ((espresso) 'small)
    ((americano latte) 'medium)
    ((tea) 'large)
    (else 'unknown)))
(display "5. latte 的杯型 -> ")
(write cup-size) (newline)                        ; medium

;; ---------- 6. 短路保护：杯数为 0 时不除以 0 ----------
(define cups 0)
(display "6. cups=0 时检查 -> ")
(write (and (not (zero? cups)) (< (/ 100 cups) 50))) (newline)  ; #f
(define cups2 4)
(display "   cups=4 时检查 -> ")
(write (and (not (zero? cups2)) (< (/ 100 cups2) 50))) (newline) ; #t

;; ---------- 7. case 的数据直接写符号名，不写 ?a，也不加引号 ----------
(display "7. (case 'a ((?a) 'A) ...) -> ")
(write (case 'a ((?a) 'A) ((?b) 'B) (else 'C))) (newline)       ; C
(display "   (case 'a ((a) 'A) ...) -> ")
(write (case 'a ((a) 'A) ((b) 'B) (else 'C))) (newline)          ; A
