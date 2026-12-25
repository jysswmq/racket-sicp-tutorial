#lang sicp
;; 02 输入输出与字符串 —— 演示程序：个人名片与票务小工具
;; 本文件不调用 (read)，运行时不会等待键盘输入。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 输出：拼一张名片 ----------
(define name "Ada")
(define role "Racket Learner")
(define age 18)

(display "======== 名片 ========") (newline)
(display "Name: ") (display name) (newline)
(display "Role: ") (display role) (newline)
(display "Age : ") (display (number->string age)) (newline)
(display "======================") (newline)

;; display 给人看，write 给“读数据的程序”看
(display "display 字符串: ") (display name) (newline)   ; Ada
(display "write   字符串: ") (write name) (newline)     ; "Ada"
(display "display 字符  : ") (display #\#) (newline)     ; #
(display "write   字符  : ") (write #\#) (newline)       ; #\#
(write-char #\!) (newline)                               ; !

;; ---------- 2. 字符串截取：学号 ----------
(define id "2026-0427")
(show "学号长度" (string-length id))           ; 9
(show "年份部分" (substring id 0 4))           ; "2026"
(show "编号部分" (substring id 5 9))           ; "0427"
(show "分隔符" (string-ref id 4))              ; #\-

;; ---------- 3. 数字 <-> 字符串 ----------
(define ticket-count 3)
(define ticket-price 29)
(show "购票提示"
      (string-append "买 " (number->string ticket-count)
                     " 张票，共 " (number->string (* ticket-count ticket-price)) " 元"))
;; "买 3 张票，共 87 元"
(show "87 的十六进制" (number->string 87 16))            ; "57"
(show "\"ff\" 按十六进制解析" (string->number "ff" 16))  ; 255
(show "非法数字串解析" (string->number "12ab"))           ; #f
(show "符号转字符串" (symbol->string 'racket))           ; "racket"
(show "字符串转符号" (string->symbol "racket"))          ; racket

;; ---------- 4. 字符操作 ----------
(define letter #\R)
(show "ASCII 码" (char->integer letter))                        ; 82
(show "下一个字符" (integer->char (+ (char->integer letter) 1))) ; #\S
(show "转大写" (char-upcase #\r))                               ; #\R
(show "两个字符相等?" (char=? #\a #\a))                         ; #t

;; ---------- 5. 字符串比较 ----------
(show "相等" (string=? "racket" "racket"))   ; #t
(show "字典序" (string<? "apple" "banana"))  ; #t
(show "字典序反例" (string<? "zoo" "apple")) ; #f
