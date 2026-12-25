# 10 流与惰性求值（需要多少，就算多少）

> 对应 C 语言：没有直接对应；可以把流想成“按需生成下一个元素的序列”
> 对应 SICP：3.5 流（3.5.1 流作为延迟表、3.5.2 无穷流、3.5.3 流范式）

## 先记住一句话

普通表会**一次把所有元素都算出来**；流（stream）**只在需要某个元素时才计算它**。所以流可以表示“无穷长的序列”。

打个比方：

- 普通表：先把整本菜单全部打印出来；
- 流：你点一道，厨房才做一道。

## 本节目标

- 知道「延迟求值」是什么：先不计算，等用的时候再算
- 会用 `delay`、`force`、`cons-stream` 写出流
- 会写 `stream-map`、`stream-filter`、`stream-take`、`stream-ref`
- 能看懂两个经典例子：素数流、斐波那契流

## 1. 为什么需要流

假设要表示“所有正整数的平方”：

```racket
(define (square x) (* x x))
(map square '(1 2 3 4 5))     ; (1 4 9 16 25)
```

但正整数有无穷多个，`'(1 2 3 4 5 ...)` 根本写不完。普通表要求我们一开始就把长度定下来，所以没法表示无穷序列。

流换了一个想法：**先只给出第一个元素，剩下的元素先不计算，存成一个“以后再做”的任务**。等程序要第二个元素时，再把这个任务执行一点，得到第二个元素和下一个“以后再做”的任务。

## 2. `delay` 和 `force`：把计算先装进盒子

- `(delay 表达式)`：把表达式装进一个盒子，**现在不计算**，这个盒子叫“承诺”（promise）。
- `(force 盒子)`：打开盒子，真正计算里面的表达式，并交出结果。

```racket
(define p (delay (+ 1 2)))    ; 现在没有算
(force p)                     ; 3，这时才算
```

Racket 的 `delay` 还会**记住结果**：同一个盒子第一次 `force` 时算一次，以后再 `force` 就直接返回上次的结果，不会重复计算。

## 3. 用 `cons-stream` 写流

`#lang sicp` 提供了 `cons-stream` 和空流 `the-empty-stream`。一个流长这样：

```racket
(cons-stream 第一个元素 剩下的流)
```

它等价于：

```racket
(cons 第一个元素 (delay 剩下的流))
```

也就是说：**第一个元素已经算好；后面的部分先装进盒子，用到时才算。**

取下第一个元素、取剩下的流，需要两个小函数（`#lang sicp` 没有内置，自己定义一次就能一直用）：

```racket
(define (stream-car s) (car s))
(define (stream-cdr s) (force (cdr s)))
```

注意 `stream-cdr` 里一定要写 `force`，不然拿到的是一个还没计算的盒子，不是流。

## 4. 构造无穷流

从 `n` 开始的所有整数：

```racket
(define (integers-from n)
  (cons-stream n (integers-from (+ n 1))))

(define integers (integers-from 1))
```

看起来像无限递归，其实不会无限算下去：`cons-stream` 会把 `(integers-from (+ n 1))` 延迟起来，只有调用 `stream-cdr` 时才算下一项。

只取前 5 项：

```racket
(stream-car integers)                         ; 1
(stream-car (stream-cdr integers))            ; 2
```

这样一个个取太麻烦，所以下面写几个常用工具。

## 5. 常用流操作

**`stream-take`：取前 n 项，放进一个普通表。**

```racket
(define (stream-take s n)
  (if (or (= n 0) (stream-null? s))
      '()
      (cons (stream-car s)
            (stream-take (stream-cdr s) (- n 1)))))

(stream-take integers 5)      ; (1 2 3 4 5)
```

**`stream-ref`：取第 n 项，下标从 0 开始。**

```racket
(define (stream-ref s n)
  (if (= n 0)
      (stream-car s)
      (stream-ref (stream-cdr s) (- n 1))))

(stream-ref integers 0)       ; 1
(stream-ref integers 4)       ; 5
```

**`stream-map`：对每一项做同一个变换，返回新流。**

```racket
(define (stream-map proc s)
  (if (stream-null? s)
      the-empty-stream
      (cons-stream (proc (stream-car s))
                   (stream-map proc (stream-cdr s)))))
```

有时要把**两个流按位置配对**（第 a 个配第 a 个），这时用 `stream-map2`：

```racket
(define (stream-map2 proc s1 s2)
  (if (or (stream-null? s1) (stream-null? s2))
      the-empty-stream
      (cons-stream (proc (stream-car s1) (stream-car s2))
                   (stream-map2 proc (stream-cdr s1) (stream-cdr s2)))))

(stream-map2 + (integers-from 1) (integers-from 10))   ; 11, 13, 15, ...
```

**`stream-filter`：只留下满足条件的项，返回新流。**

```racket
(define (stream-filter pred s)
  (cond ((stream-null? s) the-empty-stream)
        ((pred (stream-car s))
         (cons-stream (stream-car s)
                      (stream-filter pred (stream-cdr s))))
        (else (stream-filter pred (stream-cdr s)))))
```

**`stream-fold`：把前 n 项“折叠”成一个值。**

```racket
(define (stream-fold proc init s n)
  (if (= n 0)
      init
      (stream-fold proc
                   (proc init (stream-car s))
                   (stream-cdr s)
                   (- n 1))))

(stream-fold + 0 integers 5)  ; 15
```

这里 `proc` 的第一个参数是当前累积值，第二个参数是流里的下一个元素。

## 6. 经典例子：素数流

先用 `integers-from 2` 得到 `2, 3, 4, 5, ...`，再用筛法：

- 取第一个数（一定是素数）；
- 把后面所有能被它整除的数都过滤掉；
- 对剩下的流继续做同样的事。

```racket
(define (sieve s)
  (cons-stream (stream-car s)
               (sieve (stream-filter
                       (lambda (x)
                         (not (= 0 (remainder x (stream-car s)))))
                       (stream-cdr s)))))

(define primes (sieve (integers-from 2)))
(stream-take primes 5)        ; (2 3 5 7 11)
```

因为过滤和递归都被 `cons-stream` 延迟了，这段代码不会试图把所有素数算完，只算你取走的部分。

## 7. 经典例子：斐波那契流

斐波那契数列：`0, 1, 1, 2, 3, 5, 8, ...`，从第三项开始，每一项等于前两项之和。

```racket
(define fibs
  (cons-stream 0
               (cons-stream 1
                            (stream-map2 + fibs (stream-cdr fibs)))))
```

怎么理解最后一行：

- `fibs` 是 `0, 1, 1, 2, 3, ...`
- `(stream-cdr fibs)` 是 `1, 1, 2, 3, 5, ...`
- 把两个流按位置相加，正好得到 `1, 2, 3, 5, 8, ...`
- 接在 `0, 1` 后面，就是完整的斐波那契流

因为 `delay` 会记住已经算过的结果，取 `(stream-ref fibs 100)` 时不会把前面的项反复算很多遍，速度很快。

## 8. 演示与题目

- **`demo.rkt`**：展示自然数流、偶数流、素数流、平方流和斐波那契流，先预测输出再运行：`racket demo.rkt`。
- **`problem1/`**：偶数平方流——用延迟的数字流生成偶数平方，输出前 5 项、第 n 项与和。
- **`problem2/`**：素数流——用筛法生成素数流，输出前 n 个素数、第 n 个素数与它们的和。
- **`problem3/`**：斐波那契流——用自引用的流生成斐波那契数列，输出第 n 项、前 10 项与前 n 项之和。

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
| [problem1](problem1/problem&goal.md) | 偶数平方流 | `integers-from`、`stream-map`、`stream-filter`、`stream-ref`、`stream-fold` |
| [problem2](problem2/problem&goal.md) | 素数流 | `sieve`、`stream-take`、`stream-ref`、惰性递归 |
| [problem3](problem3/problem&goal.md) | 斐波那契流 | 自引用流、`stream-map2`、记忆化带来的速度 |

## 和 C 语言对照

| C 语言里的想法 | 流里的对应 |
| --- | --- |
| 数组 / 链表一次放好所有元素 | 流可以边用边算 |
| 循环每轮算下一个值 | `cons-stream` + `stream-cdr` 按需算下一项 |
| 生成器 / 迭代器（如果学过） | 思路接近：一次给出下一个元素 |
| 没法用数组表示无穷序列 | 流可以表示无穷序列，取多少算多少 |

## 常见错误

1. **`stream-cdr` 忘了 `force`**：拿到的是“盒子”而不是流，后面会报错。
2. **用普通 `cons` 代替 `cons-stream`**：后面的部分会立刻被递归算完，无穷流会卡死或内存爆掉。
3. **自己把整个流转成普通表**：流可能是无穷的，只能先 `stream-take` 取有限个再处理。
4. **`stream-take` 返回的是普通表**：要打印前几项时，用 `display` 逐个输出即可。
5. **`stream-ref` 下标从 0 开始**：第 1 项是 `(stream-ref s 0)`。
6. **递归函数没有写终止条件**：`stream-take` 和 `stream-ref` 都必须有 `n = 0` 的情况；`stream-map`、`stream-filter` 要先用 `stream-null?` 判断空流。
