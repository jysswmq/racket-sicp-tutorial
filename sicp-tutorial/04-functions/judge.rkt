#lang racket
;; 04 函数 —— 本地评测器（评测 problemN/yourcode.rkt）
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
   (list "problem1" "工资单核算器"
         (list
          (list "Ada 8000 10 100 10" #<<EOS
name=Ada
overtime=1000
gross=9000
insurance=900
tax=100
net=8000
level=mid
EOS
                )
          (list "Bob 4000 0 50 0" #<<EOS
name=Bob
overtime=0
gross=4000
insurance=0
tax=0
net=4000
level=low
EOS
                )
          (list "Cara 12000 20 100 10" #<<EOS
name=Cara
overtime=2000
gross=14000
insurance=1400
tax=550
net=12050
level=high
EOS
                )
          (list "Dan 5200 10 80 10" #<<EOS
name=Dan
overtime=800
gross=6000
insurance=600
tax=12
net=5388
level=mid
EOS
                )
          (list "Eve 10000 0 100 10" #<<EOS
name=Eve
overtime=0
gross=10000
insurance=1000
tax=190
net=8810
level=mid
EOS
                )
          (list "Frank 3000 20 20 0" #<<EOS
name=Frank
overtime=400
gross=3400
insurance=0
tax=0
net=3400
level=low
EOS
                )
          (list "Grace 20000 0 0 20" #<<EOS
name=Grace
overtime=0
gross=20000
insurance=4000
tax=890
net=15110
level=high
EOS
                )
          (list "Hank 9000 0 0 0" #<<EOS
name=Hank
overtime=0
gross=9000
insurance=0
tax=190
net=8810
level=mid
EOS
                )))
   (list "problem2" "几何命令计算器"
         (list
          (list "rect 3 4" #<<EOS
area=12
perimeter=14
EOS
                )
          (list "rect 5 5" #<<EOS
area=25
perimeter=20
EOS
                )
          (list "box 2 3 4" #<<EOS
surface=52
volume=24
EOS
                )
          (list "box 1 1 1" #<<EOS
surface=6
volume=1
EOS
                )
          (list "tri 5 5 5" #<<EOS
perimeter=15
kind=equilateral
EOS
                )
          (list "tri 5 5 8" #<<EOS
perimeter=18
kind=isosceles
EOS
                )
          (list "tri 3 4 5" #<<EOS
perimeter=12
kind=scalene
EOS
                )
          (list "points 0 0 3 4" #<<EOS
manhattan=7
distance2=25
axis=no
EOS
                )
          (list "points -2 5 4 5" #<<EOS
manhattan=6
distance2=36
axis=yes
EOS
                )
          (list "points 3 -1 3 -7" #<<EOS
manhattan=6
distance2=36
axis=yes
EOS
                )
          (list "points -1 -2 0 0" #<<EOS
manhattan=3
distance2=5
axis=no
EOS
                )))
   (list "problem3" "三科成绩报告"
         (list
          (list "Alice 92 78 55" #<<EOS
student=Alice
s1=A(4)
s2=C(2)
s3=F(0)
total=225
average=75
status=FAIL
honors=no
EOS
                )
          (list "Bob 90 80 70" #<<EOS
student=Bob
s1=A(4)
s2=B(3)
s3=C(2)
total=240
average=80
status=PASS
honors=no
EOS
                )
          (list "Cara 100 100 100" #<<EOS
student=Cara
s1=A(4)
s2=A(4)
s3=A(4)
total=300
average=100
status=PASS
honors=yes
EOS
                )
          (list "Dan 59 60 89" #<<EOS
student=Dan
s1=F(0)
s2=D(1)
s3=B(3)
total=208
average=208/3
status=FAIL
honors=no
EOS
                )
          (list "Eve 85 90 95" #<<EOS
student=Eve
s1=B(3)
s2=A(4)
s3=A(4)
total=270
average=90
status=PASS
honors=yes
EOS
                )
          (list "Finn 0 100 100" #<<EOS
student=Finn
s1=F(0)
s2=A(4)
s3=A(4)
total=200
average=200/3
status=FAIL
honors=no
EOS
                )
          (list "Gina 89 90 91" #<<EOS
student=Gina
s1=B(3)
s2=A(4)
s3=A(4)
total=270
average=90
status=PASS
honors=yes
EOS
                )
          (list "Hugo 60 60 60" #<<EOS
student=Hugo
s1=D(1)
s2=D(1)
s3=D(1)
total=180
average=60
status=PASS
honors=no
EOS
                )))))

;; 需要源码级禁用/要求定义的标识符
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

;; 返回 (list 判定 说明 stdout stderr)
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
