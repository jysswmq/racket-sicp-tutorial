#lang racket
;; 10 流与惰性求值 —— 本地评测器（评测 problemN/yourcode.rkt）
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
   (list "problem1" "偶数平方流"
         (list
          (list "1\n" "first5=4 16 36 64 100\nlast=4\nsum=4")
          (list "3\n" "first5=4 16 36 64 100\nlast=36\nsum=56")
          (list "5\n" "first5=4 16 36 64 100\nlast=100\nsum=220")
          (list "7\n" "first5=4 16 36 64 100\nlast=196\nsum=560")
          (list "10\n" "first5=4 16 36 64 100\nlast=400\nsum=1540")
          (list "100\n" "first5=4 16 36 64 100\nlast=40000\nsum=1353400")
          (list "200000\n" "first5=4 16 36 64 100\nlast=160000000000\nsum=10666746666800000")))
   (list "problem2" "素数流"
         (list
          (list "1\n" "primes=2\nnth=2\nsum=2")
          (list "2\n" "primes=2 3\nnth=3\nsum=5")
          (list "5\n" "primes=2 3 5 7 11\nnth=11\nsum=28")
          (list "10\n" "primes=2 3 5 7 11 13 17 19 23 29\nnth=29\nsum=129")
          (list "50\n" "primes=2 3 5 7 11 13 17 19 23 29 31 37 41 43 47 53 59 61 67 71 73 79 83 89 97 101 103 107 109 113 127 131 137 139 149 151 157 163 167 173 179 181 191 193 197 199 211 223 227 229\nnth=229\nsum=5117")
          (list "100\n" "primes=2 3 5 7 11 13 17 19 23 29 31 37 41 43 47 53 59 61 67 71 73 79 83 89 97 101 103 107 109 113 127 131 137 139 149 151 157 163 167 173 179 181 191 193 197 199 211 223 227 229 233 239 241 251 257 263 269 271 277 281 283 293 307 311 313 317 331 337 347 349 353 359 367 373 379 383 389 397 401 409 419 421 431 433 439 443 449 457 461 463 467 479 487 491 499 503 509 521 523 541\nnth=541\nsum=24133")
          (list "300\n" "primes=2 3 5 7 11 13 17 19 23 29 31 37 41 43 47 53 59 61 67 71 73 79 83 89 97 101 103 107 109 113 127 131 137 139 149 151 157 163 167 173 179 181 191 193 197 199 211 223 227 229 233 239 241 251 257 263 269 271 277 281 283 293 307 311 313 317 331 337 347 349 353 359 367 373 379 383 389 397 401 409 419 421 431 433 439 443 449 457 461 463 467 479 487 491 499 503 509 521 523 541 547 557 563 569 571 577 587 593 599 601 607 613 617 619 631 641 643 647 653 659 661 673 677 683 691 701 709 719 727 733 739 743 751 757 761 769 773 787 797 809 811 821 823 827 829 839 853 857 859 863 877 881 883 887 907 911 919 929 937 941 947 953 967 971 977 983 991 997 1009 1013 1019 1021 1031 1033 1039 1049 1051 1061 1063 1069 1087 1091 1093 1097 1103 1109 1117 1123 1129 1151 1153 1163 1171 1181 1187 1193 1201 1213 1217 1223 1229 1231 1237 1249 1259 1277 1279 1283 1289 1291 1297 1301 1303 1307 1319 1321 1327 1361 1367 1373 1381 1399 1409 1423 1427 1429 1433 1439 1447 1451 1453 1459 1471 1481 1483 1487 1489 1493 1499 1511 1523 1531 1543 1549 1553 1559 1567 1571 1579 1583 1597 1601 1607 1609 1613 1619 1621 1627 1637 1657 1663 1667 1669 1693 1697 1699 1709 1721 1723 1733 1741 1747 1753 1759 1777 1783 1787 1789 1801 1811 1823 1831 1847 1861 1867 1871 1873 1877 1879 1889 1901 1907 1913 1931 1933 1949 1951 1973 1979 1987\nnth=1987\nsum=271061")))
   (list "problem3" "斐波那契流"
         (list
          (list "0\n" "fib=0\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=0")
          (list "1\n" "fib=1\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=0")
          (list "2\n" "fib=1\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=1")
          (list "5\n" "fib=5\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=7")
          (list "10\n" "fib=55\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=88")
          (list "50\n" "fib=12586269025\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=20365011073")
          (list "100\n" "fib=354224848179261915075\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=573147844013817084100")
          (list "500\n" "fib=139423224561697880139724382870407283950070256587697307264108962948325571622863290691557658876222521294125\nfirst10=0 1 1 2 3 5 8 13 21 34\nsum=225591516161936330872512695036072072046011324913758190588638866418474627738686883405015987052796968498625")))))

(define forbidden-ids
  (hash))

(define required-ids
  (hash "problem1" '(integers-from stream-map stream-filter stream-ref stream-fold)
        "problem2" '(integers-from sieve stream-take stream-ref)
        "problem3" '(fibs stream-map2 stream-ref stream-take)))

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
