#lang racket
;; 08 赋值与局部状态 —— 本地评测器（评测 problemN/yourcode.rkt）
;; 用法：racket judge.rkt [--help | 题号 [答案文件]]
(require racket/string
         racket/list
         racket/file
         racket/path
         racket/runtime-path)

(define-runtime-path here-raw ".")
(define here (simple-form-path here-raw))

(define (here-path . parts)
  (apply build-path here parts))

(define racket-exe (find-system-path 'exec-file))
(define timeout-ms 3000)

;; ============================================================
;; 题目与测试数据
;; ============================================================

(define problems
  (list
   (list "problem1" "银行账户批处理"
         (list
          (list #<<EOS
100 5
deposit 50
withdraw 30
withdraw 200
balance
stats
EOS
                #<<EOS
OK balance=150
OK balance=120
INSUFFICIENT balance=120
BALANCE 120
STATS deposits=1 withdrawals=1 balance=120
EOS
                )
          (list #<<EOS
0 4
deposit 0
balance
withdraw 0
stats
EOS
                #<<EOS
OK balance=0
BALANCE 0
OK balance=0
STATS deposits=1 withdrawals=1 balance=0
EOS
                )
          (list #<<EOS
500 3
deposit 500
withdraw 1500
stats
EOS
                #<<EOS
OK balance=1000
INSUFFICIENT balance=1000
STATS deposits=1 withdrawals=0 balance=1000
EOS
                )
          (list #<<EOS
500 5
withdraw 200
withdraw 300
withdraw 1
balance
stats
EOS
                #<<EOS
OK balance=300
OK balance=0
INSUFFICIENT balance=0
BALANCE 0
STATS deposits=0 withdrawals=2 balance=0
EOS
                )
          (list #<<EOS
1000 4
stats
deposit 200
withdraw 400
stats
EOS
                #<<EOS
STATS deposits=0 withdrawals=0 balance=1000
OK balance=1200
OK balance=800
STATS deposits=1 withdrawals=1 balance=800
EOS
                )
          (list "0 0" "")
          (list #<<EOS
100 6
deposit 50
withdraw 70
deposit 20
withdraw 100
stats
balance
EOS
                #<<EOS
OK balance=150
OK balance=80
OK balance=100
OK balance=0
STATS deposits=2 withdrawals=2 balance=0
BALANCE 0
EOS
                )))
   (list "problem2" "可变座位表指令系统"
         (list
          (list #<<EOS
5 6
1 2 3 4 5
add 1 10
swap 0 4
rotate 1
get 2
sum 1 3
dump
EOS
                #<<EOS
GET 12
SUM 20
DUMP 1 5 12 3 4
EOS
                )
          (list #<<EOS
3 4
1 2 3
set 0 10
max
reverse
dump
EOS
                #<<EOS
MAX 10
DUMP 3 2 10
EOS
                )
          (list #<<EOS
4 6
1 2 3 4
rotate 0
dump
rotate 5
dump
rotate 2
dump
EOS
                #<<EOS
DUMP 1 2 3 4
DUMP 4 1 2 3
DUMP 2 3 4 1
EOS
                )
          (list #<<EOS
3 5
-5 0 5
add 0 10
sum 0 2
swap 0 2
get 1
dump
EOS
                #<<EOS
SUM 10
GET 0
DUMP 5 0 5
EOS
                )
          (list #<<EOS
1 6
7
swap 0 0
add 0 -2
rotate 3
get 0
sum 0 0
dump
EOS
                #<<EOS
GET 5
SUM 5
DUMP 5
EOS
                )
          (list #<<EOS
2 0
1 2
EOS
                "")
          (list #<<EOS
6 9
3 1 4 1 5 9
reverse
rotate 2
set 2 8
add 4 -1
swap 0 5
sum 0 2
max
get 4
dump
EOS
                #<<EOS
SUM 15
MAX 8
GET 0
DUMP 4 3 8 5 0 1
EOS
                )
          (list #<<EOS
3 4
-5 -2 -9
max
add 2 20
max
dump
EOS
                #<<EOS
MAX -2
MAX 11
DUMP -5 -2 11
EOS
                )))
   (list "problem3" "可变库存管理器"
         (list
          (list #<<EOS
3
apple 3 20
milk 12 5
bread 5 10
7
sale apple 6
sale milk 7
restock milk 4
set-price apple 4
query apple
sale bread 10
total
EOS
                #<<EOS
OK apple price=3 stock=14
NO-STOCK milk stock=5
OK milk price=12 stock=9
OK apple price=4 stock=14
ITEM apple price=4 stock=14
OK bread price=5 stock=0
TOTAL 164
EOS
                )
          (list #<<EOS
2
pen 2 3
book 10 4
4
query book
restock pen 5
total
query pen
EOS
                #<<EOS
ITEM book price=10 stock=4
OK pen price=2 stock=8
TOTAL 56
ITEM pen price=2 stock=8
EOS
                )
          (list #<<EOS
1
eraser 1 0
4
sale eraser 1
sale eraser 0
set-price eraser 3
total
EOS
                #<<EOS
NO-STOCK eraser stock=0
OK eraser price=1 stock=0
OK eraser price=3 stock=0
TOTAL 0
EOS
                )
          (list #<<EOS
2
a 5 2
b 7 3
8
sale a 2
sale a 1
restock a 4
set-price b 9
sale b 2
total
query b
restock a 0
EOS
                #<<EOS
OK a price=5 stock=0
NO-STOCK a stock=0
OK a price=5 stock=4
OK b price=9 stock=3
OK b price=9 stock=1
TOTAL 29
ITEM b price=9 stock=1
OK a price=5 stock=4
EOS
                )
          (list #<<EOS
1
x 1 1
0
EOS
                "")
          (list #<<EOS
2
tea 4 5
coffee 6 2
6
sale tea 5
sale tea 0
restock tea 0
set-price coffee 8
sale coffee 1
total
EOS
                #<<EOS
OK tea price=4 stock=0
OK tea price=4 stock=0
OK tea price=4 stock=0
OK coffee price=8 stock=2
OK coffee price=8 stock=1
TOTAL 8
EOS
                )))))

;; 需要源码级禁用/要求定义的标识符
(define forbidden-ids
  (hash))

(define required-ids
  (hash "problem1" '(make-account)))

;; ============================================================
;; 源码检查
;; ============================================================

(define (sexp-symbols v)
  (cond
    [(symbol? v) (list v)]
    [(pair? v) (append (sexp-symbols (car v)) (sexp-symbols (cdr v)))]
    [(vector? v) (apply append (map sexp-symbols (vector->list v)))]
    [else '()]))

(define (collect-symbols src)
  (define cleaned (regexp-replace #rx"^#lang[^\r\n]*\r?\n" src ""))
  (with-handlers ([exn:fail? (lambda (e) '())])
    (let loop ([in (open-input-string cleaned)] [acc '()])
      (define v (read in))
      (if (eof-object? v)
          acc
          (loop in (append (sexp-symbols v) acc))))))

(define (collect-defined-names src)
  (define cleaned (regexp-replace #rx"^#lang[^\r\n]*\r?\n" src ""))
  (define names '())
  (define (walk v)
    (cond
      [(pair? v)
       (when (and (eq? (car v) 'define) (pair? (cdr v)))
         (define target (cadr v))
         (define nm (cond [(symbol? target) target]
                          [(and (pair? target) (symbol? (car target))) (car target)]
                          [else #f]))
         (when nm (set! names (cons nm names))))
       (for-each walk v)]
      [else (void)]))
  (with-handlers ([exn:fail? (lambda (e) (void))])
    (let loop ([in (open-input-string cleaned)])
      (define v (read in))
      (unless (eof-object? v)
        (walk v)
        (loop in))))
  (remove-duplicates names))

(define (banned-used src id)
  (define banned (hash-ref forbidden-ids id '()))
  (define syms (collect-symbols src))
  (for/list ([b (in-list banned)] #:when (memq b syms)) b))

(define (missing-required src id)
  (define req (hash-ref required-ids id '()))
  (define defined (collect-defined-names src))
  (for/list ([r (in-list req)] #:unless (memq r defined)) r))

;; ============================================================
;; 运行答案与输出比较
;; ============================================================

(define (wait-process proc timeout)
  (define start (current-inexact-milliseconds))
  (let loop ()
    (define status (subprocess-status proc))
    (cond
      [(not (eq? status 'running)) (values status #f)]
      [(>= (- (current-inexact-milliseconds) start) timeout)
       (subprocess-kill proc #t)
       (let kill-loop ()
         (define s2 (subprocess-status proc))
         (cond
           [(not (eq? s2 'running)) (values s2 #t)]
           [(> (- (current-inexact-milliseconds) start) (+ timeout 1500))
            (values s2 #t)]
           [else (sleep 0.01) (kill-loop)]))]
      [else (sleep 0.005) (loop)])))

(define (run-answer answer-path input-str)
  (define tmp (make-temporary-file "oj-in-~a.txt"))
  (call-with-output-file tmp #:exists 'truncate/replace
    (lambda (op) (display input-str op)))
  (define ip (open-input-file tmp))
  (define-values (proc out _in err)
    (subprocess #f ip #f racket-exe (path->string answer-path)))
  (define out-box (box ""))
  (define err-box (box ""))
  (define t-out (thread (lambda () (set-box! out-box (port->string out)))))
  (define t-err (thread (lambda () (set-box! err-box (port->string err)))))
  (define-values (status timed-out?) (wait-process proc timeout-ms))
  (with-handlers ([exn:fail? (lambda (e) (void))])
    (close-input-port ip))
  (thread-wait t-out)
  (thread-wait t-err)
  (with-handlers ([exn:fail? (lambda (e) (void))])
    (delete-file tmp))
  (values status timed-out? (unbox out-box) (unbox err-box)))

(define (normalize-output s)
  (define lf (regexp-replace* #rx"\r\n?" s "\n"))
  (define lines (map (lambda (l) (regexp-replace #rx"[ \t]+$" l ""))
                     (string-split lf "\n" #:trim? #f)))
  (regexp-replace #rx"\n+$" (string-join lines "\n") ""))

(define (shorten s [limit 240])
  (if (> (string-length s) limit)
      (string-append (substring s 0 limit) "...(已截断)")
      s))

(define (first-line s)
  (let loop ([lines (string-split s "\n" #:trim? #f)])
    (cond
      [(null? lines) ""]
      [(string=? (string-trim (car lines)) "") (loop (cdr lines))]
      [else (string-trim (car lines))])))

(define (syntax-error? err)
  (define low (string-downcase err))
  (or (string-contains? low "syntax")
      (string-contains? low "read:")
      (string-contains? low "parse")
      (string-contains? low "unterminated")
      (string-contains? low "expected a")))

(define (judge-case answer-path in-str exp-str)
  (define-values (status timed-out? out-str err-str)
    (run-answer answer-path in-str))
  (cond
    [timed-out?
     (list 'TLE "运行超过 3 秒（超时）" out-str err-str)]
    [(not (equal? status 0))
     (define msg (shorten (first-line err-str) 300))
     (if (syntax-error? err-str)
         (list 'CE (format "语法/读取错误：~a" msg) out-str err-str)
         (list 'RE (format "退出码 ~a：~a" status msg) out-str err-str))]
    [(equal? (normalize-output out-str) (normalize-output exp-str))
     (list 'AC "" out-str err-str)]
    [else
     (list 'WA "输出与期望不一致" out-str err-str)]))

;; ============================================================
;; 判题与汇总
;; ============================================================

(define (print-field label s)
  (display "     ")
  (display label)
  (display ": ")
  (write (shorten s))
  (newline))

(define (judge-all-cases id answer-path cases)
  (let loop ([cs cases] [i 1] [passed 0] [first-fail #f])
    (if (null? cs)
        (let ([verdict (or first-fail 'AC)])
          (displayln (format "  结果：~a（~a/~a 测试点通过）"
                             verdict passed (length cases)))
          (list id verdict passed (length cases)))
        (let* ([c (car cs)]
               [in-str (car c)]
               [exp-str (cadr c)]
               [r (judge-case answer-path in-str exp-str)]
               [v (car r)]
               [reason (cadr r)]
               [out-str (caddr r)])
          (if (eq? v 'AC)
              (begin
                (displayln (format "  [AC] 测试点 ~a" i))
                (loop (cdr cs) (+ i 1) (+ passed 1) first-fail))
              (begin
                (displayln (format "  [~a] 测试点 ~a" v i))
                (print-field "输入" in-str)
                (print-field "期望" exp-str)
                (print-field "实际" out-str)
                (unless (string=? reason "")
                  (displayln (format "     说明：~a" reason)))
                (if (or (eq? v 'TLE) (eq? v 'CE))
                    (begin
                      (displayln (format "  检测到 ~a，停止本题剩余测试点。" v))
                      (let ([verdict (or first-fail v)])
                        (displayln (format "  结果：~a（~a/~a 测试点通过）"
                                           verdict passed (length cases)))
                        (list id verdict passed (length cases))))
                    (loop (cdr cs) (+ i 1) passed (or first-fail v)))))))))
 
(define (find-problem id)
  (let loop ([ps problems])
    (cond
      [(null? ps) #f]
      [(equal? (car (car ps)) id) (car ps)]
      [else (loop (cdr ps))])))

(define (judge-problem id answer-path)
  (define p (find-problem id))
  (cond
    [(not p)
     (displayln (format "未知题号：~a" id))
     (list id 'CE 0 0)]
    [else
     (define title (cadr p))
     (define cases (caddr p))
     (displayln (format "\n===== ~a（~a） =====" id title))
     (cond
       [(not (file-exists? answer-path))
        (displayln (format "找不到答案文件：~a" answer-path))
        (list id 'CE 0 (length cases))]
       [else
        (define src (with-handlers ([exn:fail? (lambda (e) "")])
                      (file->string answer-path)))
        (define banned (banned-used src id))
        (define missing (missing-required src id))
        (cond
          [(pair? banned)
           (displayln (format "[CE] 使用了禁用标识符：~a"
                              (string-join (map symbol->string banned) " ")))
           (displayln "  结果：CE（0 分）")
           (list id 'CE 0 (length cases))]
          [(pair? missing)
           (displayln (format "[CE] 缺少要求定义的接口：~a"
                              (string-join (map symbol->string missing) " ")))
           (displayln "  结果：CE（0 分）")
           (list id 'CE 0 (length cases))]
          [else (judge-all-cases id answer-path cases)])])]))

(define (print-summary results)
  (displayln "\n===== 汇总 =====")
  (for ([r (in-list results)])
    (define id (car r))
    (define verdict (cadr r))
    (define passed (caddr r))
    (define total (cadddr r))
    (displayln (format "~a~a~a  ~a/~a"
                       id
                       (make-string (max 1 (- 14 (string-length id))) #\space)
                       verdict passed total)))
  (define total-probs (length results))
  (define ac-probs
    (length (filter (lambda (r) (eq? (cadr r) 'AC)) results)))
  (define total-cases (apply + (map cadddr results)))
  (define passed-cases (apply + (map caddr results)))
  (displayln (format "总评：~a / ~a 题全通过；测试点 ~a / ~a"
                     ac-probs total-probs passed-cases total-cases)))

(define (usage)
  (displayln "用法：")
  (displayln "  racket judge.rkt                         评测各 problemN/yourcode.rkt")
  (displayln "  racket judge.rkt <题号>                  评测该题 yourcode.rkt")
  (displayln "  racket judge.rkt <题号> <答案文件.rkt>   评测指定的答案文件")
  (displayln "  racket judge.rkt --help                  显示本帮助")
  (displayln "可用题号：")
  (for ([p (in-list problems)])
    (displayln (format "  ~a  ~a" (car p) (cadr p)))))

(define (main)
  (define args (vector->list (current-command-line-arguments)))
  (cond
    [(null? args)
     (define results
       (for/list ([p (in-list problems)])
         (judge-problem (car p) (here-path (car p) "yourcode.rkt"))))
     (print-summary results)
     (exit (if (andmap (lambda (r) (eq? (cadr r) 'AC)) results) 0 1))]
    [(and (= (length args) 1) (member (car args) '("--help" "-h")))
     (usage)]
    [(= (length args) 1)
     (define id (car args))
     (if (find-problem id)
         (let ([res (judge-problem id (here-path id "yourcode.rkt"))])
           (print-summary (list res))
           (exit (if (eq? (cadr res) 'AC) 0 1)))
         (begin
           (displayln (format "未知题号：~a。可用题号：~a"
                              id (string-join (map car problems) ", ")))
           (exit 1)))]
    [(= (length args) 2)
     (define id (car args))
     (if (find-problem id)
         (let ([res (judge-problem id (path->complete-path (cadr args)))])
           (print-summary (list res))
           (exit (if (eq? (cadr res) 'AC) 0 1)))
         (begin
           (displayln (format "未知题号：~a。可用题号：~a"
                              id (string-join (map car problems) ", ")))
           (exit 1)))]
    [else
     (usage)
     (exit 1)]))

(main)
