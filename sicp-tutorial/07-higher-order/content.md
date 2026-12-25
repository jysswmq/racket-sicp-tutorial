# 07 高阶函数（函数指针的对应物）

> 对应 C 语言：函数指针、回调函数（如 `qsort` 的比较函数）
> 对应 SICP：1.3 用高阶过程进行抽象（1.3.1 过程作为参数、1.3.2 用 lambda 构造过程、1.3.4 用高阶过程做抽象）

## 先记住一句话

函数不仅能算数，还能当参数传、当结果返回；这种“把函数当数据用”的函数就叫高阶函数。

## 本节目标

- 知道「过程」可以像数字一样作为参数传入、作为返回值返回
- 会用 `lambda` 现场写匿名函数
- 掌握 `map`、`for-each`，会自己写 `filter`、`accumulate`
- 理解闭包：返回的函数能「记住」定义时的变量

## 1. 过程作为参数

过程（函数）和数字一样是值，可以作为参数传给另一个过程：

```racket
(define (apply-twice f x) (f (f x)))   ; f 是一个过程参数
(apply-twice inc 5)                    ; 7
(apply-twice (lambda (x) (* x 2)) 3)   ; 12
```

注意：传的是**过程本身**，不要加调用括号：`(apply-twice inc 5)` 对，`(apply-twice (inc 5) ...)` 错——后者传的是 `(inc 5)` 的**结果**。

SICP 1.3.1 的经典抽象是「求和模板」：求什么和（term）、从哪到哪（a、b）、下一项怎么走（next）都可以做成参数。`demo.rkt` 里的 `(sum term a next b)` 就是这样的模板，用它可以一行写出平方和、裂项和等不同求和。

## 2. `lambda` 与过程作为返回值（闭包）

```racket
(lambda (参数...) 函数体...)
```

`lambda` 不只是匿名函数字面量，它还能**作为返回值**：

```racket
(define (make-fixed n)
  (lambda (x) (+ x n)))      ; 返回一个“记住了 n”的新函数
```

`(make-fixed 5)` 返回的过程连同它引用到的 `n=5` 一起被保存下来，这种「函数 + 它捕获的环境」叫做**闭包**。C 里想实现类似效果需要「结构体存状态 + 函数指针」，而 Racket 里 lambda 自动捕获定义处的变量。

- 闭包里的变量是**定义时**的值，之后外部变量怎么变不影响已创建的闭包（直到第 08 章用可变状态）。
- 过程可以作为参数传给另一个过程、可以作为返回值、也可以存进变量或表里。
- `identity` 是自带的恒等函数（返回参数本身）：`(identity 7)` → `7`。

把「先做 g 再做 f」抽象成 `compose`、把「把 f 重复做 n 次」抽象成 `repeat`，返回值都是一个**新过程**——这两个都是本章题目会用到的核心工具，建议先自己写一遍。

## 3. `map` 与 `for-each`

| 用法 | 效果 |
| --- | --- |
| `(map f lst)` | 对每个元素应用 f，返回由结果组成的新表 |
| `(map f lst1 lst2 ...)` | 多个表按位置配对，f 接收多个参数 |
| `(for-each f lst)` | 对每个元素调用 f，只为副作用（打印等），返回空值 |

```racket
(map inc '(1 2 3))     ; (2 3 4)
```

- `map` 有返回值（新表），适合「变换」；
- `for-each` 没有有意义的返回值，适合「逐个执行动作」。

## 4. `filter` 与 `accumulate`（自己实现）

`#lang sicp` 方言**没有**内置 `filter`，但它的接口很清晰：`(filter pred lst)` 返回一个新表，只保留让 `(pred x)` 为真的元素，顺序不变；`pred` 是一个返回真/假的过程（如 `odd?`、`even?`，或 `(lambda (x) (> x 3))`）。

`accumulate`（也叫 fold / reduce）把整个表「折叠」成一个值，约定为**右折叠**：

`(accumulate op initial '(x1 x2 ... xn))` = `(op x1 (op x2 (... (op xn initial))))`

- 空表返回 `initial`；
- 非空表 = 用 `op` 把首元素和「剩余表的折叠结果」组合起来；
- 因此 `op` 的参数顺序是「当前元素，已折叠的剩余部分」，用 `cons` 也能把表原样拼回来。

有了过滤能力，统计满足条件的个数就是「过滤后取长度」的思路。这些能力都可以自己实现，并在本章的综合题里组合使用。

## 5. 演示与题目

- **`demo.rkt`**：一个「成绩单与函数小工厂」场景——把求和模板传给不同的 term（平方和、裂项和）、用闭包造出不同问候语、`twice` 包装函数、`map` 变换成绩表、`for-each` 逐个打印。先预测输出再运行。
- **`problem1/`**：成绩加分流水线——用 `map`、自写 `my-filter`、自写 `my-accumulate` 完成提分、及格判断、总分和最高分统计。
- **`problem2/`**：函数工厂与过程组合——根据输入的操作符号造出函数，组合成一条流水线后作用于初始值。
- **`problem3/`**：通用排序与比较器——用比较器工厂生成 `asc`/`desc`/`abs-asc` 规则，自己实现接收比较器的 `my-sort`。

每道题的题面在 `problemN/problem&goal.md`，你在 `problemN/yourcode.rkt` 中写程序；`judge.rkt` 用题面样例和隐藏测试点评测，不提供参考答案。部分题目会检查题面指定的接口函数名是否已经 `define`。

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
| [problem1](problem1/problem&goal.md) | 成绩加分流水线 | `map`、自写 `my-filter` / `my-accumulate`、闭包参数 |
| [problem2](problem2/problem&goal.md) | 函数工厂与过程组合 | 返回过程、`compose`、过程表/符号分派 |
| [problem3](problem3/problem&goal.md) | 通用排序与比较器 | 比较器工厂、高阶排序、`abs-asc` 平局规则 |

## C 语言对照

| C | Racket |
| --- | --- |
| `int apply(int (*f)(int), int x) { return f(x); }` | `(define (apply-proc f x) (f x))` |
| `qsort(a, n, size, cmp)` 传入比较函数 | `(map f lst)` / `(filter pred lst)` 把函数当参数 |
| 函数指针数组、回调 | 过程直接当参数 / 返回值 |
| 结构体存状态 + 函数指针 | 闭包：返回的 lambda 自动记住定义处的变量 |
| 同一个循环换个函数反复用 | 高层抽象：`sum` 模板、`map`、`accumulate` |
| C 没有直接对应的「匿名函数」 | `(lambda (x) ...)` |

## 常见错误

1. **传函数时加了调用括号**：`(map (f x) lst)` 错，应为 `(map f lst)` 或 `(map (lambda (x) (f x)) lst)`。
2. **`lambda` 忘了参数表**：`(lambda (x) (* x 2))`，参数表即使空也要写 `(lambda () ...)`。
3. **以为 `for-each` 会返回新表**：它返回空值，只做副作用；要结果用 `map`。
4. **调用过程参数忘了加括号**：`(pred x)` 才是调用，单独的 `pred` 只是过程本身。
5. **闭包变量搞混**：每次调用创建函数都会捕获各自的环境，互不影响。
6. **`accumulate` 的参数顺序**：`(accumulate op initial lst)`——操作、初始值、表；`op` 接收（当前元素，已折叠结果）。
