# problem3：斐波那契流

## 这道题要做什么

写出斐波那契数列的无穷流：

```text
0, 1, 1, 2, 3, 5, 8, 13, 21, 34, ...
```

规则：`F(0) = 0`，`F(1) = 1`，从 `F(2)` 开始，每一项等于前两项之和。

然后根据输入 `n`，输出第 `n` 项、前 10 项、前 `n` 项的和。

## 输入格式

输入只有一行，一个整数 `n`。

- `0 <= n <= 500`

## 输出格式

输出三行：

```text
fib=<第 n 项>
first10=0 1 1 2 3 5 8 13 21 34
sum=<前 n 项的和>
```

注意：

- 这里的“第 n 项”从 0 开始编号：第 0 项是 0，第 1 项是 1，第 2 项是 1；
- `sum=` 是前 `n` 项的和，即 `F(0) + F(1) + ... + F(n-1)`；
- 当 `n = 0` 时，`sum=0`；
- 每行末尾不要多写空格。

## 样例

输入：

```text
10
```

输出：

```text
fib=55
first10=0 1 1 2 3 5 8 13 21 34
sum=88
```

解释：`F(10) = 55`；前 10 项是 `F(0)` 到 `F(9)`，相加等于 88。

## 必须定义的函数

请在源码中**必须** `define` 下面这些名字（名字要完全一致）：

| 名字 | 作用 |
| --- | --- |
| `fibs` | 斐波那契无穷流，用 `(define fibs ...)` 定义 |
| `(stream-map2 proc s1 s2)` | 把两个流按位置配对，对每一对调用 `proc`，返回新流 |
| `(stream-ref s n)` | 取流 `s` 的第 `n` 项，下标从 0 开始 |
| `(stream-take s n)` | 返回普通表，里面是流 `s` 的前 `n` 项 |

`stream-car`、`stream-cdr` 需要自己定义。核心写法是：

```racket
(define fibs
  (cons-stream 0
               (cons-stream 1
                            (stream-map2 + fibs (stream-cdr fibs)))))
```

## 数据范围

- `0 <= n <= 500`
- `F(500)` 是一个 105 位的大整数，Racket 可以直接算；评测限时 3 秒。

## 小提示

- `stream-map2` 和 `stream-map` 几乎一样，只是每次取两个流的当前元素：
  ```racket
  (define (stream-map2 proc s1 s2)
    (if (or (stream-null? s1) (stream-null? s2))
        the-empty-stream
        (cons-stream (proc (stream-car s1) (stream-car s2))
                     (stream-map2 proc (stream-cdr s1) (stream-cdr s2)))))
  ```
- 不要用普通的递归 `(fib (- n 1))` 和 `(fib (- n 2))` 直接算第 500 项，那样会非常慢；这里要利用流和 `delay` 的“记住结果”特性。
- 求和时可以先 `(stream-take fibs n)` 得到普通表，再递归相加；空表时返回 0。

## 完成后怎么提交和评测

在 `problem3/yourcode.rkt` 中完成（保留第一行 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem3
```
