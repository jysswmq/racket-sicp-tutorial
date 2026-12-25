#lang racket
;; 05 递归与迭代 —— 本地评测器（评测 problemN/yourcode.rkt）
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
   (list "problem1" "整数数位体检报告"
         (list
          (list "12321" #<<EOS
digits=5
sum=9
product=12
even-digits=2
odd-digits=3
reverse=12321
palindrome=yes
digital-root=9
EOS
                )
          (list "0" #<<EOS
digits=1
sum=0
product=0
even-digits=1
odd-digits=0
reverse=0
palindrome=yes
digital-root=0
EOS
                )
          (list "7" #<<EOS
digits=1
sum=7
product=7
even-digits=0
odd-digits=1
reverse=7
palindrome=yes
digital-root=7
EOS
                )
          (list "10" #<<EOS
digits=2
sum=1
product=0
even-digits=1
odd-digits=1
reverse=1
palindrome=no
digital-root=1
EOS
                )
          (list "1001" #<<EOS
digits=4
sum=2
product=0
even-digits=2
odd-digits=2
reverse=1001
palindrome=yes
digital-root=2
EOS
                )
          (list "20261224" #<<EOS
digits=8
sum=19
product=0
even-digits=7
odd-digits=1
reverse=42216202
palindrome=no
digital-root=1
EOS
                )
          (list "999999999999" #<<EOS
digits=12
sum=108
product=282429536481
even-digits=0
odd-digits=12
reverse=999999999999
palindrome=yes
digital-root=9
EOS
                )
          (list "1234567890" #<<EOS
digits=10
sum=45
product=0
even-digits=5
odd-digits=5
reverse=987654321
palindrome=no
digital-root=9
EOS
                )
          (list "1200" #<<EOS
digits=4
sum=3
product=0
even-digits=3
odd-digits=1
reverse=21
palindrome=no
digital-root=3
EOS
                )
          (list "1000000000000" #<<EOS
digits=13
sum=1
product=0
even-digits=12
odd-digits=1
reverse=1
palindrome=no
digital-root=1
EOS
                )))
   (list "problem2" "进制转换与回文"
         (list
          (list "255 16" #<<EOS
base=FF
digits=30
palindrome=yes
EOS
                )
          (list "0 2" #<<EOS
base=0
digits=0
palindrome=yes
EOS
                )
          (list "9 2" #<<EOS
base=1001
digits=2
palindrome=yes
EOS
                )
          (list "10 2" #<<EOS
base=1010
digits=2
palindrome=no
EOS
                )
          (list "255 2" #<<EOS
base=11111111
digits=8
palindrome=yes
EOS
                )
          (list "255 8" #<<EOS
base=377
digits=17
palindrome=no
EOS
                )
          (list "1000 10" #<<EOS
base=1000
digits=1
palindrome=no
EOS
                )
          (list "585 16" #<<EOS
base=249
digits=15
palindrome=no
EOS
                )
          (list "255 3" #<<EOS
base=100110
digits=3
palindrome=no
EOS
                )
          (list "4095 16" #<<EOS
base=FFF
digits=45
palindrome=yes
EOS
                )
          (list "123456 16" #<<EOS
base=1E240
digits=21
palindrome=no
EOS
                )))
   (list "problem3" "数学工具箱"
         (list
          (list "gcd 48 18" #<<EOS
gcd=6
lcm=144
EOS
                )
          (list "gcd 1071 462" #<<EOS
gcd=21
lcm=23562
EOS
                )
          (list "gcd 17 13" #<<EOS
gcd=1
lcm=221
EOS
                )
          (list "gcd 1000000000 250000000" #<<EOS
gcd=250000000
lcm=1000000000
EOS
                )
          (list "collatz 1" #<<EOS
steps=0
peak=1
EOS
                )
          (list "collatz 6" #<<EOS
steps=8
peak=16
EOS
                )
          (list "collatz 7" #<<EOS
steps=16
peak=52
EOS
                )
          (list "collatz 27" #<<EOS
steps=111
peak=9232
EOS
                )
          (list "power 2 10" #<<EOS
result=1024
EOS
                )
          (list "power 0 0" #<<EOS
result=1
EOS
                )
          (list "power 0 5" #<<EOS
result=0
EOS
                )
          (list "power 3 20" #<<EOS
result=3486784401
EOS
                )
          (list "power 5 0" #<<EOS
result=1
EOS
                )
          (list "moves 0" #<<EOS
moves=0
EOS
                )
          (list "moves 3" #<<EOS
moves=7
EOS
                )
          (list "moves 10" #<<EOS
moves=1023
EOS
                )
          (list "moves 20" #<<EOS
moves=1048575
EOS
                )
          (list "moves 50" #<<EOS
moves=1125899906842623
EOS
                )))))

(define forbidden-ids (hash))
(define required-ids (hash))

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
