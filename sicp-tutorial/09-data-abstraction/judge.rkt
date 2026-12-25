#lang racket
;; 09 数据抽象 —— 本地评测器（评测 problemN/yourcode.rkt）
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
   (list "problem1" "有理数批处理计算器"
         (list
          (list #<<EOS
6
norm 6 -8
add 1 2 1 3
sub 5 6 1 4
mul -2 3 9 4
div 1 2 3 4
cmp 1 3 2 6
EOS
                #<<EOS
-3/4
5/6
7/12
-3/2
2/3
0
EOS
                )
          (list #<<EOS
7
norm 0 5
norm 0 -7
norm 6 3
norm -4 -8
add 0 1 0 9
mul 0 -3 7 -5
sub 3 4 3 4
EOS
                #<<EOS
0/1
0/1
2/1
1/2
0/1
0/1
0/1
EOS
                )
          (list #<<EOS
6
norm -12 -18
add 1 -2 1 -3
sub 1 -2 1 3
mul -3 4 8 -9
div 1 -3 2 -9
cmp 1 -2 -1 2
EOS
                #<<EOS
2/3
-5/6
-5/6
2/3
3/2
0
EOS
                )
          (list #<<EOS
8
norm 1 0
add 1 2 1 3
sub 1 2 1 0
mul 2 3 3 2
div 1 2 0 3
cmp 1 2 3 4
div 1 2 0 0
norm 10 -15
EOS
                #<<EOS
ERROR
5/6
ERROR
1/1
ERROR
-1
ERROR
-2/3
EOS
                )
          (list #<<EOS
7
cmp 1 3 2 6
cmp 1 3 1 2
cmp 2 3 1 2
cmp -1 2 1 3
cmp -1 2 -2 3
cmp 3 -4 -3 4
cmp 0 5 1 -5
EOS
                #<<EOS
0
-1
1
-1
1
0
1
EOS
                )
          (list #<<EOS
6
add 999999 1000000 1 1000000
sub 1 7 2 7
mul 14 15 25 21
div 14 15 25 21
norm 12 -18
cmp 14 15 98 125
EOS
                #<<EOS
1/1
-1/7
10/9
98/125
-2/3
1
EOS
                )
          (list "0" "")))
   (list "problem2" "带标签图形系统"
         (list
          (list #<<EOS
3
square 3
rect 4 5
circle 1
EOS
                #<<EOS
square area=9 perimeter=12
rect area=20 perimeter=18
circle area=22/7 perimeter=44/7
TOTAL area=225/7 perimeter=254/7
EOS
                )
          (list "0" "TOTAL area=0 perimeter=0")
          (list #<<EOS
1
circle 7
EOS
                #<<EOS
circle area=154 perimeter=44
TOTAL area=154 perimeter=44
EOS
                )
          (list #<<EOS
4
square 2
square 5
rect 3 4
rect 1 7
EOS
                #<<EOS
square area=4 perimeter=8
square area=25 perimeter=20
rect area=12 perimeter=14
rect area=7 perimeter=16
TOTAL area=48 perimeter=58
EOS
                )
          (list #<<EOS
2
circle 2
circle 3
EOS
                #<<EOS
circle area=88/7 perimeter=88/7
circle area=198/7 perimeter=132/7
TOTAL area=286/7 perimeter=220/7
EOS
                )
          (list #<<EOS
4
rect 10 20
square 5
circle 3
rect 1 2
EOS
                #<<EOS
rect area=200 perimeter=60
square area=25 perimeter=20
circle area=198/7 perimeter=132/7
rect area=2 perimeter=6
TOTAL area=1787/7 perimeter=734/7
EOS
                )))
   (list "problem3" "复数批处理计算器"
         (list
          (list #<<EOS
4
add 1 2 3 4
sub 1 2 3 4
mul 1 2 3 4
conj 5 -3
EOS
                #<<EOS
real=4 imag=6
real=-2 imag=-2
real=-5 imag=10
real=5 imag=3
EOS
                )
          (list #<<EOS
6
add 0 0 0 0
sub 0 0 5 6
mul 0 0 7 8
mul 3 4 0 0
conj 0 0
sub 5 6 5 6
EOS
                #<<EOS
real=0 imag=0
real=-5 imag=-6
real=0 imag=0
real=0 imag=0
real=0 imag=0
real=0 imag=0
EOS
                )
          (list #<<EOS
6
add -1 -2 -3 -4
sub -1 -2 3 -4
mul -2 3 4 -5
mul -1 -1 -1 -1
conj -7 -8
add 0 -1 0 1
EOS
                #<<EOS
real=-4 imag=-6
real=-4 imag=2
real=7 imag=22
real=0 imag=2
real=-7 imag=8
real=0 imag=0
EOS
                )
          (list #<<EOS
7
mul 1 0 5 6
mul 5 6 1 0
mul 0 1 0 1
mul 0 1 1 0
conj 4 0
conj 0 1
add -3 4 3 -4
EOS
                #<<EOS
real=5 imag=6
real=5 imag=6
real=-1 imag=0
real=0 imag=1
real=4 imag=0
real=0 imag=-1
real=0 imag=0
EOS
                )
          (list #<<EOS
4
add 100000 200000 300000 400000
sub 100000 200000 300000 400000
mul 100 200 300 400
conj -100000 -200000
EOS
                #<<EOS
real=400000 imag=600000
real=-200000 imag=-200000
real=-50000 imag=100000
real=-100000 imag=200000
EOS
                )
          (list "0" "")
          (list #<<EOS
7
conj 1 2
conj 1 -2
add 1 2 3 4
mul 4 6 1 2
sub -8 14 2 4
mul 1 1 1 1
conj 0 -2
EOS
                #<<EOS
real=1 imag=-2
real=1 imag=2
real=4 imag=6
real=-8 imag=14
real=-10 imag=10
real=0 imag=2
real=0 imag=2
EOS
                )))))

;; 需要源码级禁用/要求定义的标识符
(define forbidden-ids
  (hash))

(define required-ids
  (hash "problem1" '(make-rat numer denom add-rat sub-rat mul-rat div-rat)
        "problem2" '(attach-tag type-tag contents make-square make-rect
                                 make-circle shape-area shape-perimeter)
        "problem3" '(make-complex real-part imag-part add-complex
                                  sub-complex mul-complex conjugate)))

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
