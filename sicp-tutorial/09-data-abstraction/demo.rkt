#lang sicp
;; 09 数据抽象 —— 演示程序：商品记录、消息分派与仓库向量
;; 场景：用构造器/选择器管理商品，用标签区分消息类型，用向量当货架。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 商品记录：构造器 + 选择器 + 抽象屏障 ----------
(define (make-product name price stock)
  (list name price stock))
(define (product-name p) (car p))
(define (product-price p) (cadr p))
(define (product-stock p) (caddr p))

;; 只通过选择器计算，不关心商品内部怎么存
(define (product-value p)
  (* (product-price p) (product-stock p)))

(define apple (make-product "apple" 3 20))
(define milk (make-product "milk" 12 5))
(show "apple 名称" (product-name apple))        ; "apple"
(show "apple 单价" (product-price apple))       ; 3
(show "apple 库存" (product-stock apple))       ; 20
(show "apple 总值" (product-value apple))       ; 60
(show "milk 总值" (product-value milk))         ; 60
(show "总库存价值" (+ (product-value apple) (product-value milk)))  ; 120

;; ---------- 2. 带标签数据：按标签分派 ----------
(define (attach-tag tag contents) (cons tag contents))
(define (type-tag datum) (car datum))
(define (contents datum) (cdr datum))

(define (make-text-message body)
  (attach-tag 'text body))
(define (make-photo data width height)
  (attach-tag 'photo (list data width height)))

(define (message-info msg)
  (cond ((eq? (type-tag msg) 'text)
         (string-append "text, "
                        (number->string (string-length (contents msg)))
                        " chars"))
        ((eq? (type-tag msg) 'photo)
         (let ((info (contents msg)))
           (string-append "photo "
                          (number->string (cadr info))
                          "x"
                          (number->string (caddr info)))))
        (else (error "unknown message" (type-tag msg)))))

(define m1 (make-text-message "hello"))
(define m2 (make-photo "pixels" 800 600))
(show "m1 类型" (type-tag m1))                  ; text
(show "m1 信息" (message-info m1))              ; "text, 5 chars"
(show "m2 类型" (type-tag m2))                  ; photo
(show "m2 信息" (message-info m2))              ; "photo 800x600"

;; ---------- 3. 向量：仓库货架 ----------
(define slots (make-vector 4 'empty))
(show "货架初始" slots)                         ; #(empty empty empty empty)
(show "货架数量" (vector-length slots))         ; 4
(vector-set! slots 1 'apple)
(vector-set! slots 3 'milk)
(show "放入后" slots)                           ; #(empty apple empty milk)
(show "3 号位" (vector-ref slots 3))            ; milk
(show "转成表" (vector->list slots))            ; (empty apple empty milk)
