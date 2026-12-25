# 11 迷你解释器（自己写一个能算数、能用函数的小语言）

> 对应 C 语言：没有直接对应；可以理解成“自己写一个小型计算器 / 脚本引擎”
> 对应 SICP：4.1 元循环求值器

## 先记住一句话

解释器就是一个**“读程序、算结果”的程序**。这一章我们用 Racket 写一个很小的解释器：它能算四则运算，能使用变量、`let`、`if`、函数和递归。

打个比方：普通程序是“直接做菜”；解释器是“先读菜谱，再照着菜谱做菜”。

## 本节目标

- 知道 Racket 里“程序”和“数据”其实是同一种东西：表
- 会写一个最简单的求值器：数字、符号、四则运算
- 会用“查表”实现变量环境，并实现 `let`
- 理解函数调用：先算参数，再把参数放进新环境，最后算函数体
- 能写出带 `define`、`lambda`、`if` 和递归的迷你解释器

## 1. 程序也是数据

在 Racket 里，一段代码本身就是一个括号表。比如：

```racket
(+ 1 2)          ; 这是一个表达式；直接写出来会被求值成 3
'(+ 1 2)         ; 加上单引号，就只是一张表，不会被求值
```

`'(+ 1 2)` 的值是一个表，里面有三个元素：符号 `+`、数字 `1`、数字 `2`。

我们可以像操作普通表一样拆开它：

```racket
(define expr '(+ 1 2))
(car expr)       ; +
(cdr expr)       ; (1 2)
(cadr expr)      ; 1
(caddr expr)     ; 2
```

解释器要做的第一件事，就是**把这个表当成程序来理解**：

- 第一个元素 `+` 表示“要做什么操作”；
- 后面的元素 `1`、`2` 是“操作数”。

## 2. 最简单的求值器：只会算数

先不管变量和函数，只支持数字和 `+ - * /`：

```racket
(define (evaluate expr)
  (cond
    ((number? expr) expr)              ; 数字：答案就是它自己
    ((pair? expr)                      ; 表：先拆出操作符和参数
     (let ((op (car expr))
           (args (map evaluate (cdr expr))))   ; 先把所有参数算出来
       (cond ((eq? op '+) (apply + args))
             ((eq? op '-) (apply - args))
             ((eq? op '*) (apply * args))
             ((eq? op '/) (apply / args))
             (else (error "unknown operator" op)))))
    (else (error "cannot evaluate" expr))))
```

试几个例子：

```racket
(evaluate '(+ 1 (* 2 3)))      ; 7
(evaluate '(- 5))              ; -5
(evaluate '(/ 1 2))            ; 1/2
```

这里用了 `map`：对参数表里的每个元素都调用一次 `evaluate`。所以 `(+ 1 (* 2 3))` 会先算出 `1` 和 `(* 2 3)`，再把它们交给 `+`。

## 3. 环境：一张“名字 → 值”的对照表

如果表达式里出现变量 `x`，求值器就要知道 `x` 现在是多少。保存这些对应关系的东西叫**环境**（environment）。

最简单的环境是一张表，每一项是 `（名字 . 值）`：

```racket
(define env '((x . 3) (y . 4)))
```

查找变量：

```racket
(define (lookup-variable name env)
  (if (null? env)
      (error "unbound variable" name)
      (let ((pair (assoc name env)))
        (if pair
            (cdr pair)
            (error "unbound variable" name)))))

(lookup-variable 'x '((x . 3) (y . 4)))    ; 3
```

往环境里加一批新变量（新变量放在最前面，这样同名的新变量会先被找到，也就是“遮蔽”旧变量）：

```racket
(define (extend-environment names values env)
  (if (null? names)
      env
      (cons (cons (car names) (car values))
            (extend-environment (cdr names) (cdr values) env))))

(extend-environment '(a b) '(10 20) '((x . 3)))
; ((a . 10) (b . 20) (x . 3))
```

## 4. 加入 `let`：让表达式有局部变量

`(let ((x 2) (y 3)) (+ (* x x) y))` 的意思是：

1. 在**当前环境**里算出 `2` 和 `3`；
2. 建一个新环境，把 `x = 2`、`y = 3` 放进去；
3. 在新环境里依次求 `let` 体内的表达式，最后一个的值就是整个 `let` 的值。

```racket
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
```

注意：`let` 的各个初值是在**旧环境**里算的，所以它们互相看不见，这叫“并行绑定”。后面的初值想用前面的变量时，要写成嵌套的 `let`。

## 5. 加入函数：`lambda`、`define` 和调用

函数在解释器里怎么表示？可以把它记成一张带标签的小表：

```racket
(list 'closure 参数表 函数体 定义时的环境)
```

- `'closure` 只是一个标签，表示“这是一个函数”；
- 参数表是一个符号表，比如 `(x y)`；
- 函数体是一个表达式表，比如 `((+ x y))`；
- 定义时的环境用来查找函数外面用到的变量（这就是闭包）。

先写一个小构造函数，以后创建闭包都用它：

```racket
(define (make-closure params body env)
  (list 'closure params body env))
```

调用一个函数分四步：

1. 算出函数名对应的函数对象；
2. 算出所有实参的值；
3. 把参数和实参一一配对，放进一个新环境（后面接上函数定义时的环境）；
4. 在新环境里依次算函数体，最后一个值就是返回值。

```racket
(define (apply-procedure proc args)
  (cond
    ((procedure? proc) (apply proc args))        ; Racket 自带的函数，直接用
    ((and (pair? proc) (eq? (car proc) 'closure))
     (let ((params (cadr proc))
           (body (caddr proc))
           (env (cadddr proc)))
       (eval-sequence body (extend-environment params args env))))
    (else (error "not a procedure" proc))))
```

`define` 有两种写法：

- `(define x 10)`：算出右边的值，把 `x` 绑定到它；
- `(define (square n) (* n n))`：等价于 `(define square (lambda (n) (* n n)))`。

## 6. 递归为什么能工作：共享的全局环境

如果要写递归函数：

```racket
(define (fact n)
  (if (= n 0) 1 (* n (fact (- n 1)))))
```

函数 `fact` 的函数体里又用到了 `fact`。定义函数时，`fact` 这个绑定还没添加；如果闭包只保存自己定义那一刻的环境，等调用时就找不到自己了。

解决办法：环境不只是一张表，而是**一叠表**（每一张叫一个 frame）：

```text
全局 frame：(+ - * / = < > ...) (fact . 函数)
局部 frame：  (n . 5)
```

- 查变量时，从最上面（最近）的 frame 开始找，找不到再看下一层；
- 定义变量时，把新绑定加到最底下的**全局 frame** 里；
- 所有闭包共享同一个全局 frame，所以函数定义后，`fact` 就能查到它自己，也能查到之后才定义的其他函数。

下面是一种简单实现。每个 frame 长成 `(frame . 绑定表)`：

```racket
(define (make-frame bindings)
  (cons 'frame bindings))

(define (extend-environment names values env)
  (cons (make-frame (map cons names values)) env))

(define (lookup-variable name env)
  (if (null? env)
      (error "unbound variable" name)
      (let ((pair (assoc name (cdr (car env)))))
        (if pair
            (cdr pair)
            (lookup-variable name (cdr env))))))

(define (define-variable! name value env)
  (let ((frame (car env)))
    (let ((pair (assoc name (cdr frame))))
      (if pair
          (set-cdr! pair value)
          (set-cdr! frame (cons (cons name value) (cdr frame)))))))
```

因为 `define-variable!` 会**原地修改**全局 frame，已经创建好的闭包也能看到后来添加的函数。第 08 章学过的 `set!` 和共享结构，在这里派上了用场。

## 7. 把 `evaluate` 拼起来

有了环境、`let`、函数和 `define`，主求值函数就是一个大的 `cond`：

```racket
(define (evaluate expr env)
  (cond
    ((or (number? expr) (boolean? expr) (string? expr)) expr)
    ((symbol? expr) (lookup-variable expr env))
    ((pair? expr)
     (let ((op (car expr)))
       (cond
         ((eq? op 'quote) (cadr expr))
         ((eq? op 'if)
          (if (evaluate (cadr expr) env)
              (evaluate (caddr expr) env)
              (if (null? (cdddr expr))
                  #f
                  (evaluate (cadddr expr) env))))
         ((eq? op 'begin) (eval-sequence (cdr expr) env))
         ((eq? op 'let) (eval-let (cadr expr) (cddr expr) env))
         ((eq? op 'lambda) (make-closure (cadr expr) (cddr expr) env))
         ((eq? op 'define) (eval-define expr env))
         (else
          (let ((proc (evaluate op env))
                (args (map (lambda (e) (evaluate e env)) (cdr expr))))
            (apply-procedure proc args))))))
    (else (error "cannot evaluate" expr))))
```

这里的 `eval-define` 负责处理两种定义：

```racket
(define (eval-define expr env)
  (let ((target (cadr expr)))
    (if (pair? target)
        ;; (define (函数名 参数...) 体...)
        (let ((name (car target))
              (params (cdr target))
              (body (cddr expr)))
          (define-variable! name (make-closure params body env) env)
          name)
        ;; (define 名字 表达式)
        (let ((name target)
              (value (evaluate (caddr expr) env)))
          (define-variable! name value env)
          name))))
```

完整的程序还需要一个读取循环：把所有顶层表达式读进来；遇到 `define` 只执行不输出，遇到其他表达式就 `display` 结果并换行。

## 8. 演示与题目

- **`demo.rkt`**：一个很小的“算术 + let”求值器，展示如何把表当成表达式来计算。先预测输出再运行：`racket demo.rkt`。
- **`problem1/`**：四则运算求值器——读入一个四则运算表达式，算出精确结果。
- **`problem2/`**：带变量和 `let` 的求值器——支持变量、并行绑定、嵌套 `let` 和变量遮蔽。
- **`problem3/`**：带函数的迷你解释器——读入整段程序，支持 `define`、`lambda`、`if`、`begin`、`quote`、递归和闭包，并输出每条非定义语句的值。

每道题的题面在 `problemN/problem&goal.md`，你在 `problemN/yourcode.rkt` 中写程序；`judge.rkt` 用题面样例和隐藏测试点评测，不提供参考答案。题目会检查题面列出的必做函数名是否已经 `define`。

### 本地评测

在本章目录下运行（Git Bash）：

```bash
racket judge.rkt                  # 评测全部题目
racket judge.rkt problem1         # 只评测 problem1/yourcode.rkt
racket judge.rkt problem1 某文件.rkt   # 评测指定文件
racket judge.rkt --help           # 查看用法
```

评测结果包括 `AC`（通过）、`WA`（输出不一致）、`RE`（运行时错误）、`CE`（语法错误或未满足代码要求）、`TLE`（超过 3 秒）。全部题目 `AC` 时命令退出码为 0。

## 题目清单

| 题号 | 任务 | 考察点 |
| --- | --- | --- |
| [problem1](problem1/problem&goal.md) | 四则运算求值器 | 递归遍历表达式、`map`、精确除法 |
| [problem2](problem2/problem&goal.md) | 带变量与 `let` 的求值器 | 环境查表、并行绑定、遮蔽 |
| [problem3](problem3/problem&goal.md) | 带函数的迷你解释器 | `define`、`lambda`、闭包、递归、全局环境 |

## C 语言对照

| C 语言里的想法 | 迷你解释器里的对应 |
| --- | --- |
| 递归下降解析表达式 | 直接把括号表当成语法树，递归拆开求值 |
| 符号表 / 变量作用域 | 环境：名字到值的表 |
| 函数调用压栈保存局部变量 | `extend-environment` 创建新环境 |
| 函数指针 | 过程作为值传进 `apply-procedure` |
| `switch` 按类型分派 | `cond` 判断表达式是数字、符号还是表 |

## 常见错误

1. **把 `(+ 1 2)` 和 `'(+ 1 2)` 搞混**：前者会立刻算成 3，后者才是待解释的表。
2. **参数表写错**：`(cdr expr)` 才是操作数；`(caddr expr)` 是第三个元素。
3. **`let` 初值用了同组变量**：`let` 是并行绑定；需要依次依赖时用嵌套 `let` 或 `let*`（本题只要求 `let`）。
4. **忘了先算参数**：调用函数前，每个实参都要用当前环境 `evaluate` 一次。
5. **递归函数找不到自己**：全局 frame 必须是共享且可原地添加的，否则闭包里看不到后来定义的绑定。
6. **`if` 只认 `#f` 为假**：`0`、`'()`、`""` 在 `if` 里都算真，和 Racket 的规则一致。
7. **`apply-procedure` 把 Racket 函数和闭包搞混**：Racket 自带的函数用 `procedure?` 判断，闭包是带 `'closure` 标签的表。
