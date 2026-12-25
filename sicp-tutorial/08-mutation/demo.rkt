#lang sicp
;; 08 赋值与局部状态 —— 演示程序：走廊电灯与座位表
;; 场景：用可变状态管理电灯开关、座位表和分数。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. set!：修改全局变量 ----------
(define score 0)
(show "初始 score" score)                   ; 0
(set! score (+ score 10))
(show "加 10 后 score" score)               ; 10
(set! score (* score 2))
(show "翻倍后 score" score)                 ; 20

;; ---------- 2. 闭包封装局部状态：一盏灯 ----------
(define (make-light initial)
  (let ((on? initial))                      ; 每盏灯自己的状态
    (lambda (action)
      (cond ((eq? action 'toggle) (set! on? (not on?)) on?)
            ((eq? action 'status) on?)
            (else (error "unknown action" action))))))

(define lamp-a (make-light #f))
(define lamp-b (make-light #t))
(show "lamp-a 初始" (lamp-a 'status))       ; #f
(show "lamp-a toggle" (lamp-a 'toggle))     ; #t
(show "lamp-a toggle" (lamp-a 'toggle))     ; #f
(show "lamp-b 还是" (lamp-b 'status))       ; #t

;; ---------- 3. begin：顺序执行多个副作用 ----------
(define (step-demo)
  (begin
    (display "step 1") (newline)
    (display "step 2") (newline)
    (display "step 3") (newline)
    'finished))
(define steps-result (step-demo))
(show "step-demo 返回" steps-result)        ; finished

;; ---------- 4. 共享序对：三个人的座位表 ----------
(define alice (list 1 'seat-a))
(define bob (list 2 'seat-b))
(define carol (list 3 'seat-c))
(show "alice 的票" alice)                   ; (1 seat-a)
(show "alice 和 bob 同一个对象?" (eq? alice bob))  ; #f

(set! bob alice)                            ; 让 bob 也指向 alice 的表
(show "现在同一个对象?" (eq? alice bob))    ; #t
(set-car! alice 99)
(show "改动后 alice" alice)                 ; (99 seat-a)
(show "改动后 bob" bob)                     ; (99 seat-a)
(show "carol 没受影响" carol)               ; (3 seat-c)

;; ---------- 5. 可变向量：座位表的向量实现 ----------
(define seats (make-vector 4 'empty))
(show "seats 初始" seats)                   ; #(empty empty empty empty)
(show "长度" (vector-length seats))         ; 4
(vector-set! seats 1 'apple)
(vector-set! seats 3 'milk)
(show "写入后" seats)                       ; #(empty apple empty milk)
(show "下标 3" (vector-ref seats 3))        ; milk
(show "转成表" (vector->list seats))        ; (empty apple empty milk)
