#lang sicp
;; 11 迷你解释器 —— 演示程序
;; 运行：racket demo.rkt

(define (lookup-variable name env)
  (if (null? env)
      (error "unbound variable" name)
      (let ((pair (assoc name env)))
        (if pair
            (cdr pair)
            (error "unbound variable" name)))))

(define (extend-environment names values env)
  (if (null? names)
      env
      (cons (cons (car names) (car values))
            (extend-environment (cdr names) (cdr values) env))))

(define (eval-sequence exprs env)
  (if (null? (cdr exprs))
      (evaluate (car exprs) env)
      (begin
        (evaluate (car exprs) env)
        (eval-sequence (cdr exprs) env))))

(define (eval-let bindings body env)
  (eval-sequence body
                 (extend-environment
                  (map car bindings)
                  (map (lambda (b) (evaluate (cadr b) env)) bindings)
                  env)))

(define (evaluate expr env)
  (cond
    ((number? expr) expr)
    ((symbol? expr) (lookup-variable expr env))
    ((pair? expr)
     (let ((op (car expr)))
       (cond
         ((eq? op 'let) (eval-let (cadr expr) (cddr expr) env))
         (else
          (let ((args (map (lambda (e) (evaluate e env)) (cdr expr))))
            (cond ((eq? op '+) (apply + args))
                  ((eq? op '-) (apply - args))
                  ((eq? op '*) (apply * args))
                  ((eq? op '/) (apply / args))
                  (else (error "unknown operator" op))))))))
    (else (error "cannot evaluate" expr))))

(define (show label value)
  (display label)
  (display " => ")
  (display value)
  (newline))

(display "===== 迷你解释器演示 =====\n")
(show "(+ 1 (* 2 3))" (evaluate '(+ 1 (* 2 3)) '()))
(show "(/ (+ 1 5) (* 2 3))" (evaluate '(/ (+ 1 5) (* 2 3)) '()))
(show "(let ((x 2) (y 3)) (+ (* x x) y))"
      (evaluate '(let ((x 2) (y 3)) (+ (* x x) y)) '()))
(show "(let ((x 2)) (let ((x 5) (y x)) (+ x y)))"
      (evaluate '(let ((x 2)) (let ((x 5) (y x)) (+ x y))) '()))
