#lang racket
;; 03 条件与判断 —— 本地评测器（评测 problemN/yourcode.rkt）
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
   (list "problem1" "坐标与门票分类器"
         (list
          (list "3 4 15" "quadrant=Q1\nticket=child")
          (list "-3 4 5" "quadrant=Q2\nticket=free")
          (list "-3 -4 6" "quadrant=Q3\nticket=child")
          (list "3 -4 17" "quadrant=Q4\nticket=child")
          (list "0 0 18" "quadrant=origin\nticket=adult")
          (list "0 5 64" "quadrant=y-axis\nticket=adult")
          (list "0 -5 65" "quadrant=y-axis\nticket=senior")
          (list "-5 0 120" "quadrant=x-axis\nticket=senior")
          (list "5 0 0" "quadrant=x-axis\nticket=free")))
   (list "problem2" "校园日程助手"
         (list
          (list "sat 2024 85" "day=weekend\nleap=YES\ngrade=B")
          (list "mon 2023 90" "day=workday\nleap=NO\ngrade=A")
          (list "fri 1900 80" "day=workday\nleap=NO\ngrade=B")
          (list "thu 2000 70" "day=workday\nleap=YES\ngrade=C")
          (list "tue 2100 60" "day=workday\nleap=NO\ngrade=D")
          (list "wed 4 59" "day=workday\nleap=YES\ngrade=F")
          (list "xyz 2026 0" "day=unknown\nleap=NO\ngrade=F")
          (list "sun 2400 100" "day=weekend\nleap=YES\ngrade=A")))
   (list "problem3" "小蚂蚁的绕路"
         (list
          (list "0 0 3 0 1 0" "5\nURRRD")
          (list "0 0 3 0 5 2" "3\nRRR")
          (list "2 -1 2 3 2 1" "6\nRUUUUL")
          (list "0 0 3 2 1 0" "5\nUURRR")
          (list "0 0 3 2 1 1" "5\nRRRUU")
          (list "5 5 2 1 4 3" "7\nLLLDDDD")
          (list "2 2 2 2 0 0" "0\n")
          (list "0 0 3 0 -1 0" "3\nRRR")
          (list "-2 -3 2 3 0 0" "10\nRRRRUUUUUU")
          (list "4 -2 4 -8 4 -5" "8\nRDDDDDDL")))))

;; 需要源码级禁用/要求定义的标识符
(define forbidden-ids
  (hash))

(define required-ids
  (hash))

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

;; problem3 特殊检查器：验证步数最少、路径合法、不经过 C、终点为 B
(define (ant-simulate path xA yA xB yB xC yC)
  (define n (string-length path))
  (let loop ([i 0] [x xA] [y yA])
    (cond
      [(= i n)
       (if (and (= x xB) (= y yB))
           (cons #t "")
           (cons #f (format "路径终点 (~a, ~a) 不是 B(~a, ~a)" x y xB yB)))]
      [else
       (let* ([c (string-ref path i)]
              [nx (cond ((char=? c #\U) x)
                        ((char=? c #\D) x)
                        ((char=? c #\L) (- x 1))
                        ((char=? c #\R) (+ x 1))
                        (else #f))]
              [ny (cond ((char=? c #\U) (+ y 1))
                        ((char=? c #\D) (- y 1))
                        ((char=? c #\L) y)
                        ((char=? c #\R) y)
                        (else #f))])
         (cond
           [(not nx)
            (cons #f (format "路径第 ~a 个字符不是 U/D/L/R：~a" (+ i 1) c))]
           [(and (= nx xC) (= ny yC))
            (cons #f (format "第 ~a 步移动到了障碍点 C(~a, ~a)" (+ i 1) xC yC))]
           [else (loop (+ i 1) nx ny)]))])))

(define (ant-check input-str expected-str actual-str)
  (define in-tokens (string-split input-str))
  (define exp-tokens (string-split expected-str))
  (define nums (map string->number in-tokens))
  (define expected-n
    (and (pair? exp-tokens) (string->number (car exp-tokens))))
  (define act-tokens (string-split actual-str))
  (cond
    [(not (and (= (length nums) 6)
               (andmap integer? nums)
               expected-n
               (integer? expected-n)))
     (cons #f "评测数据格式错误")]
    [else
     (define xA (list-ref nums 0))
     (define yA (list-ref nums 1))
     (define xB (list-ref nums 2))
     (define yB (list-ref nums 3))
     (define xC (list-ref nums 4))
     (define yC (list-ref nums 5))
     (cond
       [(null? act-tokens) (cons #f "输出为空")]
       [(> (length act-tokens) 2)
        (cons #f "输出多于两段内容（应为两行：第一行步数，第二行路径）")]
       [else
        (define cand-n (string->number (car act-tokens)))
        (define path (if (>= (length act-tokens) 2) (cadr act-tokens) ""))
        (cond
          [(not (and cand-n (integer? cand-n) (>= cand-n 0)))
           (cons #f "第一行不是非负整数步数")]
          [(not (= cand-n expected-n))
           (cons #f (format "最少步数应为 ~a，实际输出 ~a" expected-n cand-n))]
          [(not (= (string-length path) cand-n))
           (cons #f (format "路径长度应为 ~a，实际为 ~a" cand-n (string-length path)))]
          [else (ant-simulate path xA yA xB yB xC yC)])])]))

(define (judge-case id answer-path in-str exp-str)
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
    [(equal? id "problem3")
     (define r (ant-check in-str exp-str out-str))
     (if (car r)
         (list 'AC "" out-str err-str)
         (list 'WA (cdr r) out-str err-str))]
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
               [r (judge-case id answer-path in-str exp-str)]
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
