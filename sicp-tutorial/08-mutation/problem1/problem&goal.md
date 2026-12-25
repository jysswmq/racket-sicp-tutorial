# problem1：银行账户批处理

## 这道题要做什么

请用闭包 + 局部状态模拟一个银行账户，并批量处理若干条账户指令。账户需要记住三样东西：当前余额、成功存款次数、成功取款次数。

这题对应 SICP 3.1 的「用赋值和局部状态构造对象」：外面看不到余额变量，只能通过调用账户过程（发送消息）来存取款、查询余额和统计。

## 输入格式

输入第一行两个整数：

```
initial n
```

- `initial`：初始余额，`initial >= 0`
- `n`：随后指令的行数，`n >= 0`

接下来有 `n` 行指令，每行是以下四种之一（字段以空白分隔）：

```
deposit x
withdraw x
balance
stats
```

- 所有金额 `x` 都是 `x >= 0` 的整数。
- `balance` 和 `stats` 没有额外参数。

## 按什么规则处理

账户从 `initial` 开始，存款次数 `deposits = 0`，取款次数 `withdrawals = 0`。按输入顺序逐条执行：

1. `deposit x`
   - 一定成功（`x = 0` 也算一次成功存款）。
   - 余额增加 `x`，`deposits` 加 1。
   - 输出：`OK balance=<当前余额>`

2. `withdraw x`
   - 如果 `x > 当前余额`：余额不足，**余额和所有计数都不变**。
     - 输出：`INSUFFICIENT balance=<当前余额>`
   - 否则（包括 `x = 0` 或恰好取完）：
     - 余额减少 `x`，`withdrawals` 加 1。
     - 输出：`OK balance=<当前余额>`

3. `balance`
   - 不改变状态。
   - 输出：`BALANCE <当前余额>`

4. `stats`
   - 不改变状态。
   - 输出：`STATS deposits=<deposits> withdrawals=<withdrawals> balance=<当前余额>`

`n = 0` 时不输出任何内容。

## 输出格式

每条指令输出一行（`balance` 和 `stats` 各输出一行），字段之间用单个空格或题目给出的格式；数值直接输出整数。行尾不要有多余空格。

## 样例

输入：

```
100 5
deposit 50
withdraw 30
withdraw 200
balance
stats
```

执行过程：

- 存入 50 后余额 150；
- 取出 30 后余额 120；
- 尝试取 200 超过余额 120，失败，状态不变；
- 查询余额 120；
- 此时成功存款 1 次、成功取款 1 次、余额 120。

输出：

```
OK balance=150
OK balance=120
INSUFFICIENT balance=120
BALANCE 120
STATS deposits=1 withdrawals=1 balance=120
```

## 必须实现的函数与工程要求

请在源码中**必须** `define` 以下过程（名称完全一致，评测器会检查）：

- `(make-account initial)`：创建一个账户对象（返回一个可调用的过程）。

账户对象的内部状态（余额、成功存款次数、成功取款次数）必须保存在闭包内的局部变量中，通过 `set!` 修改，不能放在全局变量里。返回的过程按以下消息协议工作（消息是符号）：

- `(acct 'deposit x)`：执行存款并返回新的余额（整数）。
- `(acct 'withdraw x)`：余额足够时扣款并返回新的余额；余额不足时**不修改状态**并返回 `#f`。
- `(acct 'balance)`：返回当前余额。
- `(acct 'stats)`：返回一个三项表 `(list deposits withdrawals balance)`。

主程序应当创建 `(make-account initial)`，用消息分派驱动账户，并根据返回值输出对应格式。未知消息可以用 `(error ...)` 处理。

建议把指令读取、单条指令处理、输出格式化拆成清晰的小函数，避免把所有逻辑堆在顶层一大段代码里。

## 数据范围

- `0 <= n <= 100`
- `0 <= initial, x <= 10^9`，运算结果在整数范围内。

## 完成后怎么提交和评测

在 `problem1/yourcode.rkt` 中完成（保留 `#lang sicp`）。写完后在章节目录运行：

```bash
racket judge.rkt problem1
```
