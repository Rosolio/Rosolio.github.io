---
title: cpp-review
date: 2026-12-18 14:17:10 +0800
categories: []
tags: []
private: false
---

# C++ 期末知识点总梳理（10 份课件合订版）

> 覆盖课件（按周次）：第 1 周 `DataType第一周课件`、第 2 周 `表达式-语句第二周  课件`、第 4–5 周 `C++(part1)-第四五周`、第 7 周 `C++(part1)-指针第7周`、第 10 周 `C++第10周`、第 11 周 `C++第11周`、第 13 周 `C++第13周`、第 14 周 `第14周课件 (2)`、第 15 周 `第15周课件`、第 17 周 `第17周课件`，共 10 份。
> 按知识逻辑重组为 12 个部分，不按课件顺序。默认以 C++17 为基线，C++20 特性单独标注。少部分「补充」为课件外扩展。
> 各小节标题括号内标注来源周次：第 1 周 = DataType 第一周课件；第 2 周 = 表达式-语句第二周课件；第 4–5 周 = C++(part1)-第四五周课件；第 7 周 = 指针第 7 周课件；第 10 周 = C++第10周；第 11 周 = C++第11周；第 13 周 = C++第13周；第 14 周 = 第14周课件；第 15 周 = 第15周课件；第 17 周 = 第17周课件。

## 目录

1. 数据类型与类型系统
2. 表达式、运算符与语句
3. 函数：调用机制、参数、重载
4. 内存、指针与引用
5. 复合类型：数组、结构体、联合
6. 程序结构：多文件、链接性、命名空间、头文件与模块
7. 类与对象：封装、构造析构、静态成员、友元
8. 对象生命周期：拷贝、移动、赋值
9. 继承、虚函数与多态
10. 模板与泛型编程
11. 异常处理
12. 运算符重载、函数对象与 Lambda
13. 附：高频易错速查

---

## 1. 数据类型与类型系统

### 1.1 程序与数据基础（第 1 周）

- 程序组成要素：注释（C 风格 `/* */`、单行 `//`）、头文件包含、命名空间引入、`main` 函数。
- **数据**：名（name）、值（value）、地址（address）、类型（type）、性质（const / constexpr…）；处理方式：算术 / 移位、逻辑、I/O。
- **标识符**：只能由字母、数字、下划线组成；不能以数字开头；区分大小写；不能是 C++ 关键字。
- **存储单位**：最小单位是 bit（0/1）；内存按字节划分、每个字节有地址。
- **数据类型** = 编译器如何解读内存里的内容。

### 1.2 基本类型与修饰符（第 1 周）

| 类型 | 可用修饰符 |
|---|---|
| `int` | `long` / `short` / `signed` / `unsigned` 任意组合 |
| `char` | 只能用 `signed` / `unsigned` |
| `float` | 不能用修饰符 |
| `double` | 只能用 `long` |

- `sizeof`：获取类型/表达式占用的字节数。
  - 操作数是类型时必须加括号：`sizeof(int)`；是变量或表达式时可省略：`sizeof x`。
  - `sizeof` 只作用于紧跟其后的一个表达式：`sizeof x + y` ≡ `sizeof(x) + y`。
  - 加括号的原因：类型可能带空格（`short int`、`struct node`），否则语法分析无法切分。

### 1.3 整数（第 1 周）

- 范围：`numeric_limits<T>::min()` / `max()`（`<limits>`）；`short` −32768~32767，`int` −2147483648~2147483647（32 位）；最高位是符号位。
- 溢出：
  - **有符号整数溢出 = 未定义行为（UB）**。
  - **无符号整数溢出 = 回绕（wrap around）**：`unsigned u = 0; u - 1` 得 `4294967295`。
- **谨慎使用 unsigned**：
  - `-1 > 1u` 为 true（有符号被隐式转换为无符号的巨大值）；
  - 函数参数隐式转换、有符号与无符号混算、两个无符号相减、`if` 比较都会逻辑颠倒；
  - 原则：做数学运算优先用有符号整型（哪怕业务上不会为负），不要混用有符号与无符号。
- 固定宽度整数：`<cstdint>` 的 `intN_t` / `uintN_t`；`int8_t` / `uint8_t` 打印时会被当成字符，需要转换（如 `static_cast<int>`）。

### 1.4 浮点数（IEEE 754，第 1 周）

- 布局：`float` = 1 位符号 + 8 位阶码（偏移 127）+ 23 位尾数；`double` = 1 + 11（偏移 1023）+ 52。
  - 规格化值：`(-1)^s × 1.m × 2^(e - 127)`（以 float 为例）。
  - 极值：`numeric_limits<float>::max()` ≈ 3.40e38；`double::max()` ≈ 1.80e308。
- 精度：`float` 约 6~9 位有效数字，`double` 约 15~18 位；优先 `double`，只有内存非常紧张才用 `float`。
- 舍入误差：
  - `0.1` 的二进制是无限循环小数 → 存的是近似值；
  - 运算会放大误差（0.1 累加 10 次，误差从第 17 位有效数字侵入到第 16 位）；
  - 结论：**永远不要假设浮点数是精确的**；金融/货币数据慎用浮点。
- 输出格式（`<iomanip>`）：`std::fixed`（定点）、`std::scientific`（科学计数）、`std::defaultfloat`（恢复默认）；默认模式下 `setprecision(n)` 是**有效数字总位数**而不是小数位数；`setprecision` 只影响显示，不改变存储精度。
- 特殊值：`inf`（如 `1/0.0`）、`NaN`（Not a Number）；用 `std::isnan` / `std::isinf` 检测（`<cmath>`）；NaN 与任何值比较（含自身）都是 false。
- 比较陷阱：`0.3 == 0.2 + 0.1` 为 false，`9.8f == 9.8` 为 false；用 `fabs(a - b) < eps`；靠近 0 时相对误差失效，应使用绝对误差。

### 1.5 bool 与 char（第 1 周）

- `bool`：`true` 存 1，`false` 存 0；任何非 0 整数隐式转为 `true`。
  - 输出：`std::boolalpha` 打印 `true/false`，`std::noboolalpha` 恢复 `1/0`。
  - 输入：`0` → false，`1` → true；其他数字 → true；非数字（如字符串 `true`）→ false。
- `char`：底层存整数（ASCII 码）；`'a'` 是 char 字面量，`"a"` 是字符串；`'5'` ≠ `5`（`'5'` 的值是 53）；char 是整型，可做加减。
  - `char c = 'ab';` 多字符 → 截断。
  - 转义字符：`\'`、`\"`、`\\`、`\n`、`\0`（空字符，C 字符串结束标志）。
  - `cin >>` 会跳过空白；`cin.get(ch)` 不跳过空白。`cin >> x;` 后缓冲区残留 `'\n'`，紧接着 `cin.get(c)` 会直接读到这个 `'\n'` 而不等待输入。

### 1.6 类型系统与类型转换（第 1 周）

- 静态类型 vs 动态类型：C++ 编译期确定、运行期不变（静态）；Python 运行期确定（动态）。
- 强类型 vs 弱类型：C++ 是强类型，但保留部分隐式转换（JS 是弱类型）。
- 隐式转换：可能精度丢失、截断（`double d = 3.14; int a = d;`）。
- 显式转换：`static_cast<new_type>(expr)`；需要窄化时用 `static_cast` 明确表达意图。
- **窄化转换（narrowing）**：目标类型不能表示源类型的所有值（如 `double → int`）；例外：源是 constexpr 值且该值能被目标精确表示。
  - 花括号初始化禁止窄化：`int c{d};` 编译错误；`int a(d);`、`int b = d;` 允许（可能静默截断）。
- 类型别名：`using 别名 = 原类型;`
  - 不产生新类型、不做封装、无运行时开销（编译期文本替换）；
  - `using` 比 `typedef` 直观，且支持模板别名（typedef 做不到）；
  - 命名习惯：类型别名首字母大写；用途：屏蔽平台差异、简化长类型、减少手误；但不要滥用。

### 1.7 auto 类型推导（第 1 周、第 17 周）

- `auto` 是类型占位符，由初始化表达式推导，**必须初始化**（`auto b;` 报错）。
- 收益：简化迭代器/嵌套模板类型、强制初始化、无隐式转换、底层类型修改后不用改上层代码。
- 推导规则：默认是**值拷贝**——丢弃顶层 `const` 和引用，但**不丢弃底层 const**（`const char*` 仍推导为 `const char*`）。
- 范围 for：`for (auto v : vec) v = v * 2;` 改的是副本；改元素要用 `auto&`；只读用 `const auto&`。
- 与 `{}` 的坑：`auto x{1}` 在 C++11/14 推导为 `std::initializer_list<int>`，C++17 起推导为 `int`；`auto x = {1, 2, 3}` 推导为 `initializer_list<int>`。

### 1.8 const vs constexpr（第 1 周、第 13 周）

| | 初始化器 | 求值时机 | 用途 |
|---|---|---|---|
| `const` | 可为运行期值 | 不一定编译期可知 | 运行期不可修改 |
| `constexpr` | 必须是常量表达式 | 保证编译期求值 | 编译期常量 |

- 初始化器是常量表达式就优先 `constexpr`，只有初始化器含运行期值（如用户输入）时才用 `const`；用 `constexpr` 取代 `#define` 常量宏。
- `constexpr` 函数：实参是常量表达式时编译期求值；也可在运行期调用（`int B = sqr(y);` 合法）。
- `consteval`（C++20）：只能用于函数声明，**必须**在编译期求值，调用点不是常量表达式就报错。
- 适用场景：数组大小、非类型模板实参、`switch` 的 case 标签、查表/位运算。

### 1.9 编译期计算案例（第 13 周）

- `constexpr int operator|(Flags f1, Flags f2)` 让 `BAD | EOF` 成为常量表达式 → 可用于 `case BAD|EOF:`（case 标签必须是整型常量表达式）。
- 常量表达式构造函数与对象：

```cpp
struct Point {
    int x, y;
    constexpr Point(int xx, int yy) : x(xx), y(yy) {}
};
constexpr Point origo(0, 0);
static_assert(origo.x == 0);
constexpr Point a[] = {Point(0,0), Point(1,1), Point(2,2)};
constexpr int x = a[1].x;   // x = 1，编译期得出
```

- `constexpr int sqr(int x) { return x * x; }`：`constexpr int A = sqr(10);` ✅；`int y = 3; int B = sqr(y);` 运行期调用也合法。
- `consteval int pow2(int n) { return 1 << n; }`：`constexpr int M = pow2(8);` ✅；`int r = pow2(y);` ❌（y 不是常量表达式）；`int M = pow2(8);` 合法（结果在编译期算出，M 本身不是常量）。

---

## 2. 表达式、运算符与语句

### 2.1 求值规则总览（第 2 周、第 4–5 周）

- 表达式 = 操作数（operand）+ 运算符（operator）；求值规则：优先级 → 结合性 → 类型转换 → 求值顺序。
- 优先级/结合性例子：
  - `1 + 2 * 3` → `1 + (2 * 3)`；
  - `7 - 4 - 1` ≡ `(7 - 4) - 1`（左结合）；
  - `a = b = c = 1` ≡ `a = (b = (c = 1))`（赋值右结合）；
  - `*++p` ≡ `*(++p)`；`++x++` ≡ `++(x++)`；
  - `x = 2 + 3 << 1`：`+` 优先级高于 `<<`；
  - `5 < x < 10` ≡ `(5 < x) < 10` → 恒为真（0 或 1 都 < 10），必须写 `5 < x && x < 10`。
- **结合性 ≠ 操作数求值顺序**；同一表达式里既修改又读取同一变量（`a + ++a`）是 UB。
- C++17 起有明确求值顺序的运算符：
  - `&&`、`||`：从左到右，**短路求值**；
  - `?:`：先求条件表达式；
  - `,`：从左到右；
  - 赋值 `=`：右侧先于左侧求值（C++17）；
  - 下标 `[]`：左侧先于右侧（C++17）；
  - 移位 `<<`、`>>`：左侧先于右侧（C++17）。
- 综合例子：`x=10, y=3, d=2.0`，`d + x/y*d + ++y` ≡ `(d + ((x/y)*d)) + (++y)` = `2.0 + 3*2.0 + 4` = `12.0`（`x/y` 是整数除法，为 3）。

### 2.2 算术运算符（第 2 周、第 4–5 周）

- `%` 只能用于整数类型，不能用于浮点；`int / int` 结果仍是 int，直接舍去小数部分。
- `1/0` 是 UB；`1/0.0` 按 IEEE 754 得 inf。
- `-7 % 2 == -1`（符号随被除数）→ 判奇数要写 `(x % 2) != 0`，不要写 `(x % 2) == 1`。
- `++` / `--` 只能用于变量（`++5`、`5--` 非法）；**同一条语句中不要既修改又读取同一变量**。

### 2.3 条件运算符 `?:`（第 2 周、第 4–5 周）

- 唯一的三目运算符；**只求值一个分支**。
- 类型规则：两个分支类型相同，或能隐式转换成公共类型；否则手动转换或改 `if-else`。
- **左值规则**：`exp2` 与 `exp3` 类型相同且**均为左值** → 整个表达式是左值；只要有一个分支产出右值（字面量、`x + 1`、非引用返回的函数返回值），整体就是右值，不能赋值：`(x > y ? f() : y) = 99` ❌。
- 嵌套右结合（就近原则）：`x > 0 ? 1 : x == 0 ? 0 : -1`；复杂嵌套可读性差，改 `if-else`。
- 适用场景：变量初始化二选一、赋值二选一、函数实参/返回值二选一、输出二选一；也便于把变量声明为 `constexpr`。

### 2.4 逗号表达式（第 2 周、第 4–5 周）

- `<exp1>, <exp2>, ..., <expn>`：从左到右求值，整个表达式的值是 `<expn>` 的值；`<expn>` 为左值则整个表达式为左值。
- `d = (a = 1, b = a + 2, c = b + 3);` → d = 6。
- 分清声明与逗号：`int z = (x, y);`（逗号表达式） vs `int z = x, y;`（声明 z 和 y） vs `int (z = x), y;`；函数实参里的逗号是分隔符不是逗号运算符。

### 2.5 关系与逻辑（第 2 周、第 4–5 周）

- 布尔变量不要写 `b1 == false`，直接写 `!b1`。
- 浮点比较陷阱见 1.4。
- `!x > y` ≡ `(!x) > y`（`!` 优先级高于关系运算符）；`&&` 优先级高于 `||`；拿不准就加括号。
- 短路：`p && p->x` 当 p 为空时不会求值右侧；`value1 || value2 && value3` 按 `value1 || (value2 && value3)` 结合。

### 2.6 位运算（第 2 周、第 4–5 周）

- `~`（按位取反，单目）、`&`（与）、`|`（或）、`^`（异或）。
- 规律：与全 0 得 0、与全 1 不变；`x ^ x = 0`、`x ^ 0 = x`；异或两次还原。
- 移位：`0011 << 1 = 0110`、`1100 >> 2 = 0011`、`~0100 = 1011`；`x << n` 相当于 `x * 2^n`（注意溢出）；位宽会影响结果。
- 应用：掩码、加密/校验（`x ^ x = 0`）、判断是否同一子网；没有 `~=` 运算符（写 `x = ~x;`）。
- 位标志两种写法：
  - `std::bitset<N>`：`std::bitset<3> perm{0b110}; perm.test(i)`，枚举值当位下标；
  - `enum` 位枚举 + 手写位运算（配合 `constexpr operator|` 才能用于 case）。
  - 对比：原生位运算 vs bitset（运算符 vs 成员函数；极致省空间 vs 省时间；灵活 vs 集成）。

### 2.7 赋值与初始化（第 2 周、第 4–5 周）

- 左值：可放在赋值号左边、具有存储空间的表达式；赋值时右值转换为左值的类型。
- 初始化 vs 赋值：`int x{};` 零初始化为 0；`std::cin >> x;` 用输入覆盖。
- `int x = 1, 2, 3;` 编译错；`int x; x = (1, 2, 3);` 合法（x = 3）。

### 2.8 cout / cin 与缓冲区（第 2 周、第 4–5 周）

- `cout` 是 `ostream` 类的全局对象；`<<` 是重载的流插入运算符，返回 `ostream&`，支持链式输出：`cout << a << b`。
- `endl` = 输出 `'\n'` + **刷新缓冲区**。
- printf 的 `%d/%s/%f` 与实参类型不匹配：编译不报错、运行出错；`cout` 靠运算符重载在编译期确定类型，更安全。
- 缓冲区刷新时机：
  - 显式 `std::flush` / `std::endl`；
  - 程序结束自动刷新；
  - 缓冲区满；
  - 关联流交互：`cin` 读取前会自动刷新 `cout` 缓冲区；
  - 屏幕输出通常遇换行刷新，但**标准不强制**，不能依赖。
- `'\n'` vs `endl`：`'\n'` 不保证立即刷新；`endl` 每次强制刷新，循环中大量使用会频繁 IO 拖慢性能 → 一般用 `'\n'`，需要立刻刷新时才用 `std::endl`/`std::flush`。

| 输入方式 | 跳过前导空白 | 换行符 | 说明 |
|---|---|---|---|
| `cin >> x` | 跳过 | 留在缓冲区 | 格式化提取，`cin >> age` 即 `cin.operator>>(age)` |
| `cin.get()` / `cin.get(ch)` | 不跳过 | 读走一个字符 | 原始字符读取 |
| `cin.getline(buf, n)` | 读整行 | 读走并丢弃 | `cin` 的成员函数，可指定终止字符 |
| `std::getline(cin, str)` | 读整行 | 读走并丢弃 | 全局函数，`<string>`，配 `std::string` |

- 典型坑：`cin >> x` 之后紧接 `getline` / `cin.get` 会读到残留的 `'\n'`，要先 `cin.ignore()` 或 `cin.get()` 吃掉。

### 2.9 语句与控制流（第 2 周、第 4–5 周）

- `if / else`：
  - `else` 与最近的未配对 `if` 结合（dangling else），建议总加 `{}`；
  - `= vs ==`；空语句 `;` 的坑；多个 `if-return` 提前返回；`if-else` 链 vs 两个独立 `if`。
- `if (init; cond)`（C++17）与 `if constexpr`（见 10.5）。
- `switch`：
  - `switch(整型表达式)`，`case 整型常量表达式:`；case 值不能重复、顺序任意；
  - **case 只是标号，不改变执行流程** → 不写 `break` 会 fall-through；
  - 常配 `enum`，`default` 兜底；
  - 选项 ≥ 3 的等值分支优先 `switch`（而非 `if-else if` 链）；
  - enum+switch vs map：map 可在运行期从文件加载（不重编译即可改提示）但编译期查不出遗漏分支；switch 编译期可检查遗漏、执行快；
  - 优化：case 值多且集中时编译器生成**跳转表**（时间换空间），即 table-driven。
- 标号与 `goto`：只能同一函数内跳转；不能跳过带初始化的变量定义；破坏可读性（面条代码）慎用；可接受场景：多重循环直接跳出、统一错误清理。
- 循环：`while`、`do-while`、`for`、范围 `for`（C++11）；`for(;;)` 死循环；注意差一错误；`for (int x{0}, y{9}; x < 10; ++x, --y)`。
- 跳转：`break`（跳出当前循环/switch）、`continue`（进入下一轮循环）、`return`（退出整个函数）。
- 函数退出方式：`return`；`void` 函数和 `main` 可自然走到末尾；抛出未被本地捕获的异常；`noexcept` 函数抛异常 → 程序终止；调用永不返回的函数（`exit()`）。

## 3. 函数

### 3.1 函数基础（第 4–5 周）

- 函数声明（原型）与定义分离；定义不能嵌套；先声明后使用。
- 调用机制：建立被调函数栈空间 → 参数传递 → 保存调用者运行状态 → 控制转移。

### 3.2 栈帧（stack frame）与调用过程（第 4–5 周）

- 栈向低地址增长；`ebp` = 当前栈帧基址（固定），`esp` = 栈顶（动态移动）。
- 局部变量默认分配在 `ebp ~ esp` 之间 → 函数返回后栈空间自动回收（局部变量失效）。
- 课件汇编示例的调用步骤：
  1. 调用者压参数：值传递把值拷到栈（`mov 0x2, (esp+4)`），引用传递传地址（`lea`）；
  2. `call` 把返回地址压栈并跳转；
  3. 被调函数 `push ebp; mov esp→ebp; sub esp, N`（保存旧基址、建新栈帧、开局部空间）；
  4. 执行函数体；
  5. `mov ebp→esp; pop ebp; ret`（释放空间、恢复调用者基址、弹出返回地址）。
- 递归 = 反复压栈调用自身。
- 值传递形参是实参的副本（改形参不影响实参）；引用传递形参是实参的别名（直接改实参）。

### 3.3 参数传递与参数扩展（第 4–5 周）

- 值传递 `T x`、引用传递 `T& x`、常量引用 `const T& x`（大对象只读，推荐）。
- **数组作参数退化为指针**：丢失长度，需显式另传 `void f(int a[], int n)`；模板非类型参数可保留长度；现代 C++ 用 `std::array` / `std::vector`。
- `std::initializer_list<T>`（C++11）：让函数接收 `{}` 包裹的一组同类型值。
- 可变参数：
  - C 风格 `...`：`va_list / va_start / va_arg / va_end`；类型不安全、需手动指定数量；
  - C++11 可变参数模板：类型安全、编译期展开；
  - C++17 折叠表达式（Fold Expressions）：无需递归。
- 默认参数：
  - 在函数原型中给出，或在先定义的函数中给出；
  - 顺序**从右到左、不能间断**（`void f(int a, int b = 1, int c = 2);`）；
  - 与重载配合：`void f(int); void f(int, int = 2);` 之后 `f(1)` 二义（ambiguous）。

### 3.4 函数重载、名字修饰与 extern "C"（第 4–5 周）

- 规则：同名，参数列表不同（个数、类型、顺序）；**返回值类型不能作为区分重载的依据**（`int getValue(); double getValue();` 错误）。
- 匹配顺序：严格匹配 → 内部（标准）转换 → 用户定义转换。
  - `void f(long); void f(double); f(10);` → ambiguous。
- 实现基础：名字修饰（name mangling），`spiff(int)` → 类似 `_spiff_i`，`spiff(double, double)` → 类似 `_spiff_d_d`；靠符号表记录。
- `extern "C"`：按 C 的命名规则导出，用于 C++ 调用 C 库函数（C 无重载）；C 与 C++ 混合编程。

### 3.5 inline 函数（第 4–5 周）

- 目的：提高可读性 + 提高效率；对象是调用频繁的小段代码；实现：编译系统为 inline 函数创建一段代码，每次调用用代码替换。
- 只是对编译系统的**提示**（由编译器控制）：大函数、含循环/switch、取函数地址（函数指针）、递归等通常不内联；`static` 函数与 inline 在链接性上有区别（recompile/link vs rebuild）。
- 缺点：增大目标代码（object code）、病态换页（thrashing）、降低指令缓存（instruction cache）命中率。
- inline 函数、模板、类型定义可放头文件（ODR 例外，见 6.4）。

### 3.6 constexpr 函数（第 4–5 周、第 13 周）

- 详见 1.8 / 1.9：C++11 的 constexpr 函数体基本只能一条 `return`；C++14 放宽为可多条语句、循环、分支。

---

## 4. 内存、指针与引用

### 4.1 三种存储方案（第 7 周）

- 自动变量：栈，进入代码块分配，退出自动销毁，LIFO。
- 静态变量：静态内存区，程序启动分配、程序结束释放。
- `new` 动态内存：堆，什么时候 new 什么时候分配、什么时候 delete 什么时候释放，和函数作用域无关。

### 4.2 指针基础（第 7 周）

- 定义：`int *p;`；`int *p, q;` → p 是指针，q 是 int；`int *p, *q;` 都是指针；`using Pointer = int*; Pointer p, q;` 都是指针。
- 操作符：`&` 取地址、`*` 间接取内容：`p = &x; *p = 1000;`。
- 空指针：`nullptr`（C++ 推荐）/ `NULL` / `0`；**野指针**：未初始化就 `*p = 1000;`。
- 指针运算：
  - `p + n`：结果类型不变，数值加 `n × sizeof(基类型)`；如 `int* p; p++;` 加 4，`double* q; q++;` 加 8；
  - 同类型指针相减：结果整型，= 元素偏移量（`&a[3] - &a[0] == 3`）；不同数组间相减是 UB；
  - 同类型可 `==`、`!=`；一般不使用 `>`、`>=`、`<`、`<=`；
  - 类型必须匹配：`int *p = &d;`（double）编译错；`*p = d;` 会转换；
  - 对未初始化 / 已 delete 的指针解引用是 UB。
- 输出：
  - 一般指针：`cout << p` 输出地址值，`cout << *p` 输出指向的值；
  - 特例 `char*`：`char str[] = "hello"; char *pc = str;` → `cout << pc` 输出 `hello`，`cout << *pc` 输出 `h`，`cout << (void*)pc` 输出地址。
- `void*`：只管理地址的通用指针，任何对象指针可赋值；解引用必须先强转 `*(int*)vp`；`memset(void*, ...)`、`memcpy` 用 `void*`；现代 C++ 优先用模板 / `std::fill`。

### 4.3 const 与指针（第 7 周）

| 写法 | 名称 | 改 `*p` | 改 `p` |
|---|---|---|---|
| `const int *p` | 常量指针（指向常量的指针） | ❌ | ✅ |
| `int *const p` | 指针常量（指针本身是常量，必须初始化） | ✅ | ❌ |
| `const int *const p` | 两者都不可改 | ❌ | ❌ |

- `const_cast<>` 去 const：`int *q = const_cast<int*>(&c); *q = 111;` 能编译，但若 `c` 本身是真正的 const 对象，写入是 UB（课件示例里读 `c` 仍显示 128，不要依赖）。
- 形参写 `const int*` → 函数内只读、消除副作用；原则 "Use const whenever possible"。
- 区分 `int * const r = &a;`（指针常量）与 `int &r = a;`（引用）：引用一旦绑定不能改指向，`r = b` 是赋值不是改绑。

### 4.4 引用（第 7 周）

- `int &r = a;`：引用必须初始化；与被引用变量共享内存；`r = b;` 是给 a 赋值；`r = 0;` 令 a = 0。
- 与指针对比：

| | 引用 | 指针 |
|---|---|---|
| 访问 | 直接访问 | 间接访问 |
| 存储 | 与被引用变量共享内存 | 有自己的内存空间 |
| 实参 | 变量本身 | 变量地址 |
| 可否为空 / 改指向 | 不可 | 可以 |

- 函数返回引用 / 指针：**不要把局部变量（或其地址）作为返回值**；返回引用可作左值：
  - `int &max3(int x[], int n)` → `max3(arr, 3) = 100;` ✅；
  - `int *max2(...)` → `*(max2(arr, 3)) = 100;` ✅；
  - `int max1(...)` 按值返回 → 不能赋值；
  - 常见于 `>>`、`<<`、`++`、`=`、`[]` 等运算符重载返回引用。

### 4.5 数组与指针（第 7 周）

- `a[i]` ≡ `*(a+i)` ≡ `p[i]`；`&a[i]` ≡ `a+i` ≡ `p+i`；`p = &a[0]` ≡ `p = a;`。
- `sizeof(A)`（整个数组字节数） vs `sizeof(A+1)`（`A` 退化为指针后的指针大小）。
- 二维数组 `int b[20][10];`：
  - `b[i][j]` ≡ `*(*(b+i)+j)` ≡ `*(*(p+i)+j)` ≡ `p[i][j]`，其中 `p` 类型 `int (*)[10]`，`p = &b[0] ≡ b`；
  - 展平：`int *q = &b[0][0] ≡ b[0];` → `b[i][j]` ≡ `*(&b[0][0]+i*10+j)` ≡ `q[i*10+j]`。
- 二维数组传参：`void f(int a[][3], int n);`（**第一维可缺省，内层维度必须给**）；或降维 `maximum(&A[0][0], 2*4)` / `maximum(A[0], 8)`；或 `typedef int A1[4]; A1 A[3];`。
- **降维**：二维 → 一维指针 `int*`，元素数 `sizeof(A)/sizeof(A[0][0])`。
- **升维**：一维 → 数组指针：`show((int (*)[2])b, 6);`、`using T = int[2]; show((T*)b, 6);`；
  - 升/降维**不拷贝数组、不重新开内存、内存布局不变**，只是换一种指针类型解释同一块内存；
  - `using A = int[3]; using B = A[2];` → `B` 即 `int[2][3]`。
- 指针数组 vs 二维字符数组：

```cpp
char *s1[] = {"C++", "PASCAL", "FORTRAN"};    // 指针数组：每项一个指针
char s2[][8] = {"C++", "PASCAL", "FORTRAN"};   // 二维数组：每行 8 字节
```

`s1` 每行长度可变、各行独立；`s2` 每行定长 8、整体连续。

### 4.6 结构体与指针、多级指针（第 7 周）

- `(*p).x` ≡ `p->x`；`*p.x` 实际是 `*(p.x)`（`.` 优先级更高）。
- 结构体作函数参数是大块数据拷贝 → 传指针或 `const T&`；结构指针用 `->` 访问成员。
- 多级指针：`void swap(char **p1, char **p2) { char *tmp = *p1; *p1 = *p2; *p2 = tmp; }`，调用 `swap(&p1, &p2);`（p1、p2 是 `char*` 变量）。
  - 若 `char p1[] = "abcd";`，`&p1` 类型是 `char(*)[5]`，不能直接配 `char**`——可另设 `char *q1 = p1, *q2 = p2; swap(&q1, &q2);`。

### 4.7 main 函数参数（第 7 周）

- `int main(int argc, char *argv[], char *env[])`：argc 参数个数；argv 命令行参数；env 环境变量。
- 例：`ping -t 192.168.0.1` → argc = 3，argv[0..2] = `ping`、`-t`、`192.168.0.1`。
- 标准形式：`int main()`、`int main(int argc, char *argv[])`。

### 4.8 动态对象 new / delete（第 11 周、第 17 周）

- `new A` 三步：在堆中申请 `sizeof(A)` 大小 → 调 `A` 的默认构造函数 → 返回地址赋给 p；
- `new A(1)`：调 `A::A(int)`；
- `delete p`：先调 p 所指对象的析构函数 → 再释放对象空间；之后 `p = nullptr`。
- `new A[100]`：对每个元素调默认构造；`delete[] p`：对每个元素调析构；**`[]` 不能省**。
  - C++98/03 动态数组不能显式初始化，且类须有默认构造函数；
  - C++11 起 `new A[5]{A(1), A(2)}`，剩余元素用空初始化列表初始化。
- `malloc/free` 不调用构造/析构；`new/delete` 会调用且**可重载**。
- **重载 new / delete**（第 17 周）：
  - 动机：频繁调用系统存储管理影响效率 → 一次申请大块内存，自行管理分配/回收；
  - `void* operator new(size_t size, ...)`：名字 `operator new`，返回 `void*`，第一个参数 `size_t` 由系统自动传入对象大小，后面可有可无其它参数；`A *p = new (...) A` 的括号参数传给 new；
  - 可以有多个 new 重载；重载后 `new A` 不再调用内置（全局）new；重载的 new/delete 是静态成员、遵循类访问控制、可继承；
  - 标准版本：`void* operator new(std::size_t) throw(std::bad_alloc)`（失败抛 `std::bad_alloc`）；
  - **placement new**：`void* operator new(std::size_t, void*) throw()` —— 不重新分配内存，直接在已有内存地址上构造对象；
  - nothrow 版：`void* operator new(std::size_t, const std::nothrow_t&) throw()` —— 失败返回 `nullptr`；
  - `void operator delete(void *p, size_t size)`：返回 void；第一参数被撤销对象的地址；第二参数可选，有则必须是 `size_t`（对象大小）；**delete 的重载只能有一个**；重载后 `delete p` 不再调用内置 delete。

### 4.9 智能指针与 RAII（第 17 周）

- 内存泄漏场景：`A *p = new A; ... p->f(); ...` 中间 return / 抛异常 → 忘记 delete。
- 包装类（RAII）：

```cpp
class AWrapper {
    A* p;
public:
    AWrapper(A *p) { this->p = p; }
    ~AWrapper() { delete p; }
    A* operator->() { return p; }
};
AWrapper p(new A);
```

生命周期由编译器（作用域）控制，离开作用域自动 delete。
- **auto_ptr**（早期智能指针）：

```cpp
template <class T>
class auto_ptr {
public:
    auto_ptr(T *p = 0) : ptr(p) {}
    ~auto_ptr() { delete ptr; }
    T* operator->() const { return ptr; }
    T& operator*() const { return *ptr; }
private:
    T* ptr;
};
```

用法：`auto_ptr<ALA> pa(readALA(dataSource)); pa->processAdoption();`（即使抛异常也会析构释放）。
- **WindowHandle**：包装非内存资源（窗口句柄）——析构里 `destroyWindow(w)`；`operator WINDOW_HANDLE()` 提供到句柄类型的转换；拷贝构造和赋值声明为 private（禁止复制，防止重复销毁）。
- **`operator->` 重载的特殊规则**：
  - 按一元运算符重载；`a->f()` 被解释为 `a.operator->()->f()`（若 `a` 是类对象）；
  - `operator->` 必须返回指针，或返回一个也重载了 `operator->` 的对象（继续迭代），最终必须得到一个指针；
  - 例：`CPen* operator->() { return &m_pen; }`，于是 `CPanel c; c->setColor(16);` ≡ `c.operator->()->setColor(16)` ≡ `c.m_pen.setColor(16);`
  - 通常同时重载 `operator*` 才像指针。
- 补充（课件外）：C++11 起 `auto_ptr` 已被弃用，由 `unique_ptr`、`shared_ptr` 取代。

### 4.10 可变参数与格式化串（第 7 周）

- C 风格：`void MyPrint(char *s, ...)`；`va_list marker; va_start(marker, s); ... va_arg(marker, double) ... va_end(marker);`
- x86 下宏实现：`typedef char* va_list;`、`_INTSIZEOF(x)` 按 int 对齐向上取整、`va_arg(ap, t)` 以 `_INTSIZEOF(t)` 步进并强转 `t*` 取值。
- **格式化串攻击**：`printf(userInput)` 若格式串可控，`%x`、`%s`、`%n` 可读/写栈数据 → 不要把用户输入直接当格式串。

---

## 5. 复合类型：数组、结构体、联合

### 5.1 数组（第 4–5 周）

- 相同类型、连续存储；`typeName arrayName[arraySize];`。
- 初始化：
  - `int cards[4] = {3, 6, 8, 10};` 全部初始化；`float hotelTips[5] = {5.0, 2.5};` 其余元素补 0；
  - `short things[] = {1, 5, 3, 8};` 自动确定长度；
  - `hand = cards;` ❌ 数组不能整体赋值；`hand[4] = {5, 6, 7, 9};` ❌ 不能对已有数组整体赋初值。
- 字符数组 / C 字符串：
  - `char dog[5] = {'b','e','a','u','x'};` 不是字符串（没有 `'\0'`，输出会越界找结束符）；
  - `char cat[5] = {'f','a','t','s','\0'};` 是字符串；
  - `char bird[10] = "Mr. Cheeps";` 自动含 `'\0'`；`char fish[] = "Bubbles";` 长度 8；
  - `char shirt_size = 'S';` ✅；`char shirt_size = "S";` ❌ 类型不匹配；字符串超长 → 编译错；
  - `char s2[] = {'a','b','c'}; cout << s2;` 有坑（无结束符）；补 `'\0'` 才安全。
- 示例用途：嵌入式/实时系统、高性能数值计算、与 C/系统 API 交互、编译期固定大小查找表。

### 5.2 结构体 struct（第 4–5 周）

- 成员访问 `.`；支持初始化、传参、返回、赋值、默认成员初始化、聚合初始化、临时对象、嵌套结构体（`Company::Employee`）。
- **内存对齐**：
  - 每个成员按自身对齐要求放置；
  - 结构体本身的对齐值 = 所有成员中**最大**的对齐要求；
  - 结构体总大小必须是自身对齐值的整数倍（末尾补 padding）；
  - 手动调整：`__declspec(align(8))` 强制指定对齐；`#pragma pack(n)` 修改/关闭对齐。
  - 直观例（x86-64）：`struct { char c; int i; };` → 8 字节（c 后补 3 字节）；`struct { char c; double d; };` → 16 字节。

### 5.3 联合 union（第 4–5 周）

- 所有成员**共享同一块存储空间**；同一时刻只有一个成员有效；大小 = 最大成员大小（并按最大对齐取整）。
- 用途：
  - 变体类型：有的商品 ID 是整数、有的是字符串（`prize.id_num` / `prize.id_char`）；
  - 搭配 `#pragma pack(1)`；
  - 同一内存的两种视图（矩阵例）：

```cpp
union Matrix {
    struct { double _a11,_a12,_a13, _a21,_a22,_a23, _a31,_a32,_a33; };
    double _element[3][3];
};
```

  `m._a12` 与 `m._element[0][1]` 是同一块内存。
- **带标签的联合（tagged union）**：

```cpp
enum FIGURE_TYPE { LINE, RECTANGLE, ELLIPSE };
struct Line      { FIGURE_TYPE t; int x1, y1, x2, y2; };
struct Rectangle { FIGURE_TYPE t; int lef, top, rig, bot; };
struct Ellipse   { FIGURE_TYPE t; int x, y, r; };
union FIGURE { Line line; Rectangle rect; Ellipse ellipse; };  // 也可把 t 放在 union 里
FIGURE figures[100];
```

  根据 `t` 决定画线 / 矩形 / 椭圆——手工实现了"多态"，也是继承 + 虚函数的替代方案（对比 9.9 的 Figure 例）。

## 6. 程序结构：多文件、链接性、命名空间、头文件与模块

### 6.1 单独编译与链接（第 4–5 周、第 7 周）

- 多文件分别编译，再由链接器合成可执行程序；声明与定义分离。
- ODR（单一定义规则）：同一名称在整个程序中至多只能有一处定义（类、inline 函数、模板等有例外）。
- 函数链接性：默认外部链接；`static` 函数 = 内部链接（仅当前 .cpp 可见）。
- 语言链接性：C++ 会做 name mangling（见 3.4）；`extern "C"` 按 C 方式命名，供 C/C++ 混合编程。

### 6.2 存储持续性、作用域、链接性（第 4–5 周）

| 维度 | 含义 | 种类 |
|---|---|---|
| 存储持续性 | 变量活多久 | 自动、静态、动态 |
| 作用域 | 可见范围 | 局部、全局、类、命名空间 |
| 链接性 | 能否跨文件共享 | 外部链接、内部链接、无链接 |

- 自动存储持续性：函数内部局部变量、形参；局部作用域、无链接；`register` 寄存器变量。
- 静态持续变量：程序启动时创建、程序结束时销毁，放静态内存区；**未初始化自动置 0**。三类：
  1. 函数外直接定义 → 外部链接（全局变量），全项目共享；一个文件定义，其他文件 `extern` 引用；
  2. 函数外 `static` → 内部链接，仅当前 .cpp 可用（隔离命名冲突）；
  3. 函数内 `static` → 无链接，仅函数内可见；**只初始化一次**，跨调用保留数值（每次调用不会重新执行初始化）。
- `extern`：引用声明——只声明不分配内存、不能写初始化；`extern double a = 3.14;` 带初始化实际上变成了定义（全程序只能有一处）。
- 同名隐藏：局部变量隐藏全局变量；内层代码块隐藏外层；`::name` 强制访问全局版本。

### 6.3 命名空间（第 7 周）

- `namespace A { ... }`；同工程、甚至不同文件可以多次打开同一命名空间。
- 访问方式：
  - 限定名 `A::x`（首选）；
  - `using A::x;`（using 声明，只引入单个名字）；
  - `using namespace A;`（using 编译指令，导入整个命名空间，**具有传递性**）。
- 使用规范：
  - 优先用命名空间内的变量而非全局变量；优先命名空间而非静态全局变量；
  - 开发库时把库代码放进自定义命名空间；
  - **不要在头文件里写 `using namespace xxx;`**；
  - `using` 声明优先写在函数内部（局部作用域）；
  - 导入名字的顺序：全限定名 > using 声明。
- 解决的问题：大型项目多库、多文件的名字冲突。

### 6.4 头文件（第 7 周）

- `#include` 是预处理文本包含：`#include <xxx>` 系统/标准库/第三方库；`#include "xxx.h"` 自己项目的本地头文件。
- 头文件内容（遵循 ODR）：
  - 不要放普通函数 / 变量的定义；
  - **可以放**：inline 函数、模板、类型定义（struct/class）、函数声明。
- 不要 `#include .cpp` 源文件。
- include 顺序：当前 cpp 配对的头文件（`add.cpp` 第一行写 `#include "add.h"`）→ 本项目其他自定义头文件 → 第三方库 → C++ 标准库；同组按字母排序。
- 头文件设计：单一职责 + 高内聚、低耦合（如 `student.h` 只放学生结构体/函数声明，`score.h` 只放成绩相关）。
- 防止重复包含：
  - 传统头文件保护宏：`#ifndef XXX_H` / `#define XXX_H` / … / `#endif`；
  - 现代方案：`#pragma once`。

### 6.5 C++20 模块（第 10 周）

- 头文件的问题：文本包含导致重复解析，易受宏和包含顺序影响。
- 模块：显式导出接口，使用者导入已编译的接口信息：
  - `K.cppm`：`export module K;` 声明模块主接口，`export` 指定对外接口；
  - `main.cpp`：`import K;` 按模块名导入（模块名与源文件名是不同概念）。
- 构建：模块接口先编译为 BMI（Built Module Interface，Clang 常用 `.pcm`），再生成目标文件 `.o/.obj`，最后链接；构建顺序由 import 依赖决定（如 M 依赖 K：先 K 的 BMI，再 M 的 BMI，再编译使用者）。
- `export import K;` 再导出：只 `import M;` 能调 `func`，但不能直接调 `square`；需要 `square` 要么自己 `import K;`，要么 M 中写 `export import K;`。

---

## 7. 类与对象：封装、构造析构、静态成员、友元

### 7.1 OOP 动机与基本概念（第 10 周）

- non-OO 的 Stack：`st1.top = -1; st2.top = -1; push(st1, 12);` —— 每个调用都必须记得初始化，且 `st1.buffer[2] = -1;` 能绕过检查 → 数据和操作分离、缺乏保护。
- OO 方案：数据 `private`、操作 `public`、构造自动初始化：`class Stack { private: int top; int buffer[STACK_SIZE]; public: Stack() { top = -1; } bool push(int i); bool pop(int& i); };` → `st1.push(12); st1.pop(x);`
- C++ 成员函数的本质（Cfront 的翻译思路）：`bool Stack::push(int i)` ≙ `bool push(Stack* const this, int i)`，函数体内访问 `this->top`、`this->buffer`。
- 概念：
  - Program = Object1 + Object2 + …；Object = Data + Operation；
  - Message = function call；
  - Class 对对象分类；
  - Object-Oriented = 有继承；Object-Based（无继承，如 Ada）。
- 封装（Encapsulation）/ 信息隐藏（Information Hiding）。
- ADT（抽象数据类型）：`TDate` —— `date.h`（类声明）+ `date.cpp`（成员函数定义），或直接类内定义（隐式 inline）；`SetDate / IsLeapYear`；使用：`TDate g; g.SetDate(2000,1,1); TDate t; t.SetDate(...); TDate *p = new TDate; p->SetDate(...);`
- **软件质量评价标准**：
  - 开发效率（Efficiency of Development）；
  - 外部质量：正确性 Correctness、效率 Efficiency、健壮性 Robustness、可靠性 Reliability、可用性 Usability、可复用性 Reusability；
  - 内部质量：可读性 Readability、可维护性 Maintainability、可移植性 Portability。

### 7.2 构造函数（第 10 周）

- 描述：与类同名、无返回类型；创建对象时自动调用，不可直接调用；可重载。
- 默认构造函数：无参；类中未提供任何构造函数时编译器自动提供；**一旦自定义构造函数，不再提供默认构造函数**。
- 可设为 `private`（接管对象创建，如单例/工厂）；`=default` 显式要默认版本；`=delete` 禁用；委托构造 `C() : C(1) {}`（C++11）。
- `explicit`：禁止隐式转换（见下）。
- 调用形式（设 `A(int)`、`A(const char*)`）：
  - `A a1 = A(1); ⇔ A a1(1); ⇔ A a1 = 1;` → 调 `A(int)`（最后一种为隐式转换，`explicit` 时不行）；
  - `A a2 = A(); ⇔ A a2;` → 调 `A()`；**`A a2();` 是函数声明，不是对象！**（most vexing parse）
  - `A a3 = A("abcd"); ⇔ A a3("abcd"); ⇔ A a3 = "abcd";` → 调 `A(const char*)`；
  - `A a[4];` → 调 4 次 `A()`；
  - `A b[5] = { A(), A(1), A("abcd"), 2, "xyz" };` → 显式构造与隐式转换混用；
  - `void process(A value); process(1);` ❌；`process(A(1));` ✅ 明确表达转换意图。

### 7.3 成员初始化表（第 10 周）

- 执行顺序：**先于构造函数体**执行；初始化顺序按**类中数据成员的声明次序**（不是初始化表的书写顺序）。
- 必须用初始化表：`const` 成员、引用成员、没有默认构造函数的对象成员。
- 经典题：

```cpp
class A {
    int x;
    const int y;
    int& z;
public:
    A() : y(1), z(x), x(0) { x = 100; }
};
```

  实际顺序：`x(0) → y(1) → z(x)`（按声明次序），然后函数体 `x = 100` → 最终 x = 100，y = 1，z 绑定 x（值也是 100）。
- `CString(int x) : size(x), p(new char[size]) {}` —— 注意 size 必须声明在 p 前面，否则 new 时 size 未初始化。
- 成员对象：`B(int x1, int m1) : a(m1) { x = x1; }` 显式调 `A::A(int)`；不写则调 `A::A()`。
- 效率：初始化表直接初始化，比"先默认构造再赋值"效率高；成员太多时可读性下降，不强行。
- 就地成员初值（C++11）：`int x = 0;`、`struct S { int x = 0; S() = default; explicit S(int v) : x(v) {} };`
- 统一初始化（花括号）：`int x{0}; std::vector<int> v{1,2}; S s{1};` —— 相对 `()` / `=` 的差异是**窄化检查**（`int c{d};` 报错），并避免 most vexing parse。

### 7.4 析构函数（第 10 周）

- `~类名()`：对象消亡时系统自动调用；可定义为 `private`。
- RAII（Resource Acquisition Is Initialization）vs GC：
  - GC 有性能障碍；存在不能用 GC 的场合（非内存资源）；C++ 用析构函数确定性释放，RAII 是 C++ 资源管理基石。
- private 析构的用途：`class A { public: A(); private: ~A(); };` → 栈对象 `A aa;`、`new A` 后直接 `delete p` 都编译错；强制"自主控制对象存储分配"：
  - `void destroy() { delete this; }`（不推荐）；
  - 更好：`static void free(A *p) { delete p; }` → `A::free(p);`

### 7.5 静态成员（第 13 周）

- 问题：同一类的不同对象如何共享变量？全局变量缺乏数据保护 + 名字污染 → 静态成员。
- **静态成员变量**：
  - 类内 `static int shared;` 声明，类外定义 `int A::shared = 0;`（C++17：`inline static int shared = 0;`）；
  - 所有类对象共享**唯一一份拷贝**；遵循类访问控制。
  - 例：`static int obj_count;`，构造 `obj_count++`、析构 `obj_count--`，`static int get_num_of_obj() { return obj_count; }` 统计存活对象个数。
- **静态成员函数**：
  - 没有 `this` 指针；**只能存取静态成员变量、调用静态成员函数**；
  - 遵循类访问控制；可用 `A::f()` 或 `a.f()`（"类也是对象"）。
- 类模板的静态成员属于实例化后的类（`Stack<int>` 与 `Stack<double>` 各有一份）。

### 7.6 单件模式 singleton（第 13 周）

```cpp
class singleton {
protected:
    singleton() {}
    singleton(const singleton&);
public:
    static singleton* instance() {
        return m_instance == NULL ? m_instance = new singleton : m_instance;
    }
    static void destroy() { delete m_instance; m_instance = NULL; }
private:
    static singleton* m_instance;
};
singleton* singleton::m_instance = NULL;
```

- 构造、拷贝构造 protected → 外部不能 new、不能拷贝；只能通过 `instance()` 懒汉式取唯一实例。
- 资源控制原则：**谁创建，谁归还** → `destroy()`。

### 7.7 友元 friend（第 13 周、第 14 周）

- 动机：类外部不能访问 private 成员；只用 public 方法访问会降低效率、缺乏灵活性（例：`multiply(Matrix&, Vector&, Vector&)` 要直接访问 `p_data`）。
- 三种形式：`friend void func();`（友元函数）、`friend class B;`（友元类）、`friend void C::f();`（友元类成员函数）。
- 权限：友元函数可访问该类的 private / protected 成员；友元关系**单向、不具有传递性**。
- 声明前提：
  - `friend void C::f();` 需要 `C` 已完整定义（`C::f` 已声明）；
  - 若友元声明里用到尚未声明的类（如 `Vector`），需先前置声明 `class Vector;`，否则编译错（课件"能编译吗？"）。
- 对 protected 的访问限制（经典例）：
```cpp
class Base { protected: int prot_mem; };
class Sneaky : public Base {
    friend void clobber(Sneaky&);
    friend void clobber(Base&);
    int j;
};
void clobber(Sneaky &s) { s.j = s.prot_mem = 0; }  // ✅ 友元能访问 Sneaky 的 private 及继承来的 protected
void clobber(Base &b)  { b.prot_mem = 0; }         // ❌ 不能访问 Base 的 protected 成员
```
- 定位：数据保护与存取效率之间的折中。

### 7.8 接口设计原则（第 13 周）

- 避免将数据成员放在公开接口中；接口要**完备且最小化**。
- `AccessLevels` 的 Get/Set 矩阵：

| 成员 | Get | Set |
|---|---|---|
| readOnly | ✅ | ❌ |
| writeOnly | ❌ | ✅ |
| readWrite | ✅ | ✅ |
| noAccess | ❌ | ❌ |

- Law of Demeter（迪米特法则）：最少知识原则，不要通过一个对象去拿它的内部对象再调用。

### 7.9 const 成员（第 11 周）

- `const` 成员变量：在构造函数的**成员初始化表**中初始化：`class A { const int x; public: A(int c) : x(c) {} };`
- `const` 成员函数：`const A a(0,0); a.f();` ❌（f 非 const）；`a.show();` ✅（show 带 const）。
  - `void f()` 的 this 类型：`A* const this`；
  - `void show() const` 的 this 类型：`const A* const this`。
- const 成员函数可读不可写普通成员；对指针/引用成员只保护指针本身（课件 `indirect_int++` 在 const 成员函数中能编译，改了所指的 int）。
- `mutable`：允许在 const 成员函数里修改的成员。
  - Fib 缓存例：`mutable bool cached = false; mutable int cache = 0; int value() const { if (!cached) { cache = fib(n_); cached = true; } return cache; }`
  - **const 成员函数承诺不改变对象的可观察状态**；缓存只是内部实现细节，对外不可观察。

---

## 8. 对象生命周期：拷贝、移动、赋值

### 8.1 拷贝构造函数（第 11 周）

- 形式：`A(const A& a);` —— 用同类对象初始化新对象时自动调用。
- 三个典型调用时机：
  1. 定义时初始化：`A b = a;`
  2. 值传递：`void f(A a)` → `f(b);`
  3. 值返回：`A f() { A a; ...; return a; }` → `f();`
- 默认拷贝构造函数：**逐个成员初始化（member-wise）**；对象成员递归调用其拷贝构造。
- 何时必须自定义：类里有指针/动态资源 → 默认是**浅拷贝**，两个对象指向同一块内存 → 重复 delete / 悬挂指针。要写**深拷贝**：

```cpp
string::string(const string& s) {
    p = new char[strlen(s.p) + 1];
    strcpy(p, s.p);
}
```

- 禁止拷贝：`A(const A&) = delete;`；显式默认：`B(const B&) = default;`
- **含成员对象的类（经典错题）**：

```cpp
class B {
    int z;
    A a;
public:
    B() { z = 0; }
    B(const B& b) { z = b.z; }   // ❌ 漏了成员对象 a
};
```

  自定义拷贝构造时 `a` 不会自动拷贝，而是调用 `A::A()` 默认构造 → `b2.z == 1` 但 `b2.a.x == 0`。
  修复：`B(const B& b) : a(b.a) { z = b.z; }`。（用默认拷贝构造就没有这个问题。）

- 拷贝赋值运算符 `operator=`（默认逐成员、深拷贝、自我赋值 / 证同测试）见 12.4。

### 8.2 右值引用与值类别（第 11 周）

- 左值 lvalue：有身份、可继续使用的对象（变量、`*p`、`a[0]`、返回引用的函数）；右值 rvalue：临时对象、字面量、非引用返回值。
- 细分：prvalue（纯右值，如 `string("test")`、`generate()` 的返回值）、xvalue（将亡值，`std::move(x)` 的结果）。
- 绑定规则（重点）：

| 写法 | 绑定左值 | 绑定右值 |
|---|---|---|
| `T& r = ...`（非常量左值引用） | ✅ | ❌ |
| `const T& r = ...`（常量左值引用） | ✅ | ✅ |
| `T&& r = ...`（右值引用） | ❌ | ✅ |

- `A&& aa = getA(); aa.setVal(2);` ✅（右值引用变量本身是左值，可修改它绑定的临时对象）。
- **关键点**：具名的右值引用在函数内是**左值**：
```cpp
void process(int&& r) {}
void handle(int&& rvalue) { process(rvalue); }  // ❌ rvalue 是左值，匹配不到 int&&
// 要写：process(std::move(rvalue));
```
- `std::move(x)` 不移动任何东西，只是把 `x` 转成右值引用（xvalue）；需要你保证之后不再使用 x。
- `const string& name = generate();` ✅ 与 `string&& name = generate();` ✅ 都能延长临时对象生命周期。

### 8.3 移动构造函数（第 11 周）

- 形式：`A(A&& other);`
```cpp
MyArray(MyArray&& other) : size(other.size), arr(other.arr) { other.arr = nullptr; }
```
- 语义：**窃取** other 的资源（指针直接赋值），把 other 置空，避免深拷贝；other 析构时 `delete nullptr` 安全。
- 选用：实参是右值（临时对象、`std::move` 结果）时优先移动构造；左值时用拷贝构造。
- `string generate() { return string("test"); } string S = generate();` → 移动构造（C++17 起多为强制复制消除，直接在 S 上构造）。
- `MyArray myArr2 = change_aw(myArr);`：返回值是右值 → 移动构造；若没有移动构造则退化为拷贝构造。
- 补充：`const string& name = generate();` 与 `string&& name = generate();` 都可；之后若想移动 `string&& name` 仍需 `std::move`。

### 8.4 空类与编译器默默生成的函数（第 17 周）

`class Empty {};` —— 编译器会自动生成/调用以下函数：

```cpp
Empty();                         // 默认构造
Empty(const Empty&);             // 拷贝构造
Empty(Empty&&);                  // 移动构造（C++11）
~Empty();                        // 析构
Empty& operator=(const Empty&);  // 拷贝赋值
Empty& operator=(Empty&&);       // 移动赋值（C++11）
Empty* operator&();              // 取地址
const Empty* operator&() const;  // const 取地址
```

- `Empty e2 = e1;` 调拷贝构造；`e2 = e1;` 调拷贝赋值；`&e` 调 `operator&`。
- 空类并非真的空：`sizeof(Empty)` 至少 1 字节。
- 一旦自己声明了拷贝构造 / 拷贝赋值 / 析构等，编译器往往不再提供对应的默认版本（"Rule of Three" 思想的由来：需要自定义其中之一，通常三者都要自定义；C++11 加入移动语义后扩展为 Rule of Five）。

## 9. 继承、虚函数与多态

### 9.1 继承机制与单继承（第 13 周）

- 作用：基于目标代码的复用、对事物分类、以层次结构描述问题、增量开发；派生类是基类的具体化。
- 语法：`class Undergraduate_Student : public Student { ... };`
  - 前置声明只能写 `class U;`；`class U : public Student;` 这种带基类的"声明"是错的。
- 继承方式：`public`（is-a，最常用）、`protected`、`private`；访问控制规定同单继承，派生类拥有基类的全部成员。
- 访问权限：
  - 基类 `private` 成员：派生类内部也不能直接访问；
  - 基类 `protected`：派生类内部、友元可见，类外不可见；
  - 基类 `public`（public 继承）：外部可见。
- 在派生类里调整继承成员的访问权限：`private: using Student::nickname;`
- 继承构造函数（C++11）：`class B : public A { public: using A::A; };`
- 基类的声明次序决定多继承时构造/析构函数的调用次序与数据成员的存储安排。

### 9.2 构造与析构次序（第 13 周）

- 构造顺序：**基类构造函数 → 成员对象的构造函数 → 派生类构造函数体**。
- 析构顺序：与构造相反（派生类析构体 → 成员对象析构 → 基类析构）。
- 基类构造调用：
  - 缺省调用基类默认构造函数；
  - 要调基类非默认构造，必须在派生类构造函数的成员初始化表里指出：

```cpp
class A { int x; public: A() { x = 0; } A(int i) { x = i; } };
class B : public A {
    int y;
public:
    B() { y = 0; }
    B(int i) { y = i; }
    B(int i, int j) : A(i) { y = j; }
};
B b1;       // A::A() + B::B()
B b2(1);    // A::A() + B::B(int)
B b3(0,1);  // A::A(int) + B::B(int,int)
```

- 成员对象同理：`B b3(1,2)` 带 `: a(m1)` 调 `A::A(int)`；`B b1;` 调 `A::A()`。
- 拷贝构造同理：`B(const B&)` 初始化表没写 `a(b.a)` 时，成员对象走默认构造（见 8.1）。

### 9.3 类型相容与赋值相容（第 13 周）

设 `class B : public A`：

| 写法 | 合法性 | 说明 |
|---|---|---|
| `A a; B b; a = b;` | ✅ | 派生类对象赋给基类对象：**对象切片**，派生类新增属性丢失 |
| `b = a;` | ❌ | |
| `A &r_a = b;` | ✅ | 对象身份不变 |
| `A *p_a = &b;` | ✅ | |
| `B &r_b = a;` / `B *p_b = &a;` | ❌ | |
| `func1(b); func2(&b);`（形参 `A&` / `A*`） | ✅ | 基类引用/指针可以引用/指向派生类对象 |

- 通过 `A&` / `A*` 调用函数时：非虚函数按静态类型（`A::f`）；虚函数按实际对象类型分派。

### 9.4 静态绑定 vs 动态绑定（第 13 周）

- 前期绑定（Early Binding）：编译期，依据对象静态类型；效率高、灵活性差（C++ 默认）。
- 后期绑定（Late Binding）：运行期，依据对象实际类型；灵活性高、效率低；需显式 `virtual`。
- 虚函数：`virtual void f();`；基类中为虚函数，则派生类中重定义的同名同参数成员函数**自动也是虚函数**。
- **虚函数的限制**（第 13 周）：
  1. 只有类的成员函数才可以是虚函数；
  2. 静态成员函数不能是虚函数；
  3. 内联成员函数不能是虚函数；
  4. 构造函数不能是虚函数；
  5. 析构函数可以（往往也应该是）虚函数。

### 9.5 虚函数表 vtable（第 13 周、第 14 周）

- 每个多态类有一张**虚函数表**（vtable），表项是该类各虚函数的入口地址；同类多个对象共享同一张表，对象内存中多出一个指向它的指针（vptr）。
- 例（第 13 周）：`A` 有 `virtual f(), virtual g(), h()`；`B` 重定义 `f`、`h`：
  - `A_vtable` = `[A::f, A::g]`，`B_vtable` = `[B::f, A::g]`（`h` 非虚，不进表）；
  - `p->f()`：由 `p` 找到 vptr → 取 vtable 第 0 项 → 以 `p` 为 this 调用（`B::f`）。
- 课件的手工模拟：`(**((char *)p - 4))(p)`（取出 vptr、解引用取表项、以 p 为 this 调用）；第 14 周另有 `char *q = *((char *)p_a1 - 4); (*q)(p_a1, *q + 4);`
- 要点：**vtable 只存函数入口地址，不存缺省参数值**（所以缺省参数只能静态绑定，见 9.11）。

### 9.6 构造 / 析构期间调用虚函数（第 14 周）

- 在基类构造函数里调用虚函数，调用的是**基类版本**（派生类尚未构造，vptr 还指向基类 vtable）——"直到构造函数返回之后，对象方可正常使用"。
- 经典题：

```cpp
class A {
public:
    A() { f(); }
    virtual void f();
    void g();
    void h() { f(); g(); }
};
class B : public A { public: void f(); void g(); };
B b;
A *p = &b;
p->f();  p->g();  p->h();
```

输出：`A::f`（`A::A()` 内，构造期虚调用只到 A）→ `B::f`（`p->f()` 虚绑定）→ `A::g`（`p->g()` 非虚，静态绑定）→ `A::h`（非虚）体内 `f()` 是虚调用 → `B::f`、`g()` 非虚 → `A::g`。
- 第二个例子：`class B : public A { public: void f() { g(); } void g(); };` `A* p = &b; p->f();` → `B::f` → `g()` 在 B 作用域找到 `B::g`（隐藏 A::g、非虚）→ `B::g`。
- 同理：析构期间虚调用也解析为"当前正在析构的类"的版本（标准行为）。

### 9.7 override 与 final（C++11，第 14 周）

```cpp
struct B {
    virtual void f1(int) const;
    virtual void f2();
    void f3();
    virtual void f5(int) final;
};
struct D : B {
    void f1(int) const override;  // ✅ 与 B::f1(int) const 匹配
    void f2(int) override;        // ❌ B 没有 f2(int)
    void f3() override;           // ❌ f3 不是虚函数
    void f4() override;           // ❌ B 没有 f4
    void f5(int);                 // ❌ B 已把 f5 声明为 final
};
```

- `override`：让编译器检查确实覆盖了基类虚函数；`final`：禁止后续派生类再覆盖。

### 9.8 访问控制细节（第 14 周）

- 虚函数调用的访问权限**编译期按静态类型检查**：

```cpp
struct B { protected: virtual void f() {} };
struct D : B { public: void f() override {} };  // 放宽为 public
D d; d.f();          // ✅ 检查 D::f，是 public
B* pb = &d; pb->f(); // ❌ 编译期按 B::f 检查，B::f 是 protected，类外不可访问
```

### 9.9 纯虚函数与抽象类（第 14 周）

- 纯虚函数：`virtual int f() = 0;`，只给声明不给实现（"not there"）。
- 抽象类：至少包含一个纯虚函数 → **不能用于创建对象**；为派生类提供框架，派生类必须提供所有纯虚函数的实现。
- 课件提到编译器可能用 `_pure_virtual_called` 作为纯虚函数被误调用时的兜底。
- 多态示例：

```cpp
class Figure { public: virtual void display() = 0; };
Figure *a[100];
a[0] = new Rectangle();  a[1] = new Ellipse();  a[2] = new Line();
for (int i = 0; i < num_of_figures; i++) a[i]->display();
```

- **抽象工厂模式**（第 14 周）：
  - `Button`、`Label` 为抽象类；`MacButton/WinButton`、`MacLabel/WinLabel` 为具体类；
  - `class AbstractFactory { public: virtual Button* CreateButton() = 0; virtual Label* CreateLabel() = 0; };`
  - `MacFactory : AbstractFactory`、`WinFactory : AbstractFactory` 各自 `return new MacButton;` 等（派生类返回类型可以是基类返回类型的派生指针）；
  - 客户端：`AbstractFactory* fac = (style == MAC) ? new MacFactory : new WinFactory; Button* button = fac->CreateButton(); Label* label = fac->CreateLabel();`
  - 一套接口、多个平台产品族，切平台只换工厂。

### 9.10 虚析构函数（第 14 周）

- `B* p = new D; delete p;`：
  - 若 `~B()` 非虚 → 只调用 `B::~B()`，`D` 的成员（如 `mystring name` 或 `mystring*`）不会被析构 → 资源泄漏 / UB；
  - 令基类析构为虚：`virtual ~B() = default;` → `delete p` 先调 `D::~D()`，再自动调 `B::~B()`。
- 规律：将作为多态基类使用的类，析构函数应为虚函数。

### 9.11 继承设计原则与缺省参数（第 14 周）

- public 继承必须是真正的 **is-a** 关系。
- **不要定义与继承而来的非虚成员函数同名的成员函数**：

```cpp
class B { public: void mf(); };
class D : public B { public: void mf(); };
D x;
B* pB = &x; pB->mf();   // B::mf
D* pD = &x; pD->mf();   // D::mf —— 同一个对象，经不同指针调用结果不同
```

- Rectangle / Square 反例：`class Square : public Rectangle`，`Widen(Rectangle& r, int w)` 中 `assert(r.height() == oldHeight)` 对 Square 被破坏（改宽会改高）→ 不该 public 继承；`setHeight/setWidth` 可设为 private 或在 Square 中私有化。
- Penguin / FlyingBird：不是所有鸟都会飞 → 拆出 `FlyingBird`，或在 `NonFlyingBird::fly()` 里报错/抛异常。
- **private 继承**（implemented-in-terms-of）：
  - 使用场景：需要复用基类的 protected 成员或重载 virtual 函数；不希望基类被 client 使用；
  - 设计层面无意义，只用于实现层面；
  - `class CStudent : private CHumanBeing { ... }; void eat(const CHumanBeing&); CStudent b; eat(b); // Error`（私有继承不构成 is-a，外部不能把 CStudent 当 CHumanBeing 用）。
- **三种成员函数的继承语义**（第 14 周）：

| 函数类型 | 继承什么 | 派生类必须做什么 |
|---|---|---|
| 纯虚函数 | 只有函数接口 | 必须提供实现 |
| 一般虚函数 | 接口 + 缺省实现 | 必须继承接口；可继承缺省实现或重写 |
| 非虚函数 | 接口 + 实现 | 必须同时继承接口和实现（不要重定义） |

- **绝对不要重新定义继承而来的缺省参数值**（缺省参数静态绑定）：

```cpp
class A { public: virtual void f(int x = 0) = 0; };
class B : public A { public: void f(int x = 1) { cout << x; } };
class C : public A { public: void f(int x) { cout << x; } };
A *p_a = &b;  p_a->f();    // 输出 0（缺省实参取自静态类型 A::f）
A *p_a1 = &c; p_a1->f();   // 也输出 0（C::f 没给缺省值，仍用 A 的 0）
```

  - 原因：vtable 只记录函数入口地址，缺省实参在编译期按指针静态类型确定，函数体却动态绑定到 `B::f`；
  - 规则：缺省参数不要在派生类中重定义（要么不用，要么两边保持一致）。

### 9.12 多继承与虚基类（第 14 周）

- 定义：`class 派生类 : [继承方式] 基类1, [继承方式] 基类2, ... { ... };`
  - 继承方式及访问控制规定同单继承；派生类拥有所有基类的所有成员。
- 基类**声明次序**决定：
  - 基类构造函数 / 析构函数的调用次序；
  - 基类数据成员的存储安排。
- 名冲突：用 `<基类名>::<基类成员名>` 消除。
- 菱形继承（无虚继承）：`Bed : Furniture`、`Sofa : Furniture`、`SleepSofa : Bed, Sofa` → `SleepSofa` 内有两份 `Furniture`（两个 `weight`、两个 `SetWeight()` 二义）。
  - 方案一：基类分解（Base-Class Decomposition）；
  - 方案二：**虚继承**：

```cpp
class B : virtual public A { ... };
class C : public virtual A { ... };
class D : B, C { ... };   // A 只保留一份
```

- 虚基类构造规则：
  - 虚基类的构造函数由**最新派生出的类**（most-derived，如 D）的构造函数调用；
  - 虚基类构造函数**优先于**非虚基类构造函数执行；
  - 直接基类构造函数里对虚基类的初始化调用会被忽略。

### 9.13 多态数组陷阱：Never treat arrays polymorphically（第 17 周）

```cpp
class BST { ... };
class BalancedBST : public BST { ... };
void printBSTArray(ostream& s, const BST array[], int numElements) {
    for (int i = 0; i < numElements; i++) s << array[i];
}
BalancedBST bBSTArray[10];
printBSTArray(cout, bBSTArray, 10);   // ❌ 错误
```

- 形参 `const BST array[]` 退化为 `const BST*`，`array[i]` 按 `sizeof(BST)` 步进；实际数组元素是 `BalancedBST`（更大）→ 从第 2 个元素起访问错位内存 → UB。
- 结论：不要用基类指针/引用去遍历派生类对象数组。

---

## 10. 模板与泛型编程

### 10.1 为什么需要模板（第 4–5 周、第 17 周）

- 宏 `#define max(a,b) ((a)>(b)?(a):(b))`：只能简单功能、没有类型检查；
- 函数重载：每个类型都要写一遍，函数太多、维护困难；
- 函数指针（`void sort(void*, unsigned, unsigned, int (*cmp)(void*, void*))`）：需定义额外参数、大量指针运算、实现复杂、可读性差；
- 模板 = 参数化模块 + **源代码复用机制**：对类/函数加类型参数，对不同类型实施相同操作；多态的一种形式（类属函数 + 类属类），目标：完全、清晰。

### 10.2 函数模板（第 4–5 周、第 17 周）

```cpp
template <typename T>
void sort(T A[], unsigned int num) { /* 冒泡排序，比较 A[j] > A[j+1] */ }
```

- 编译系统根据调用**自动实例化**（隐式实例化）：`sort(a, 100);` `sort(b, 200);` `sort(a, 300);`
  - 类类型 `T` 必须支持所用操作（如 `operator>`、拷贝构造）。
- 显式指定模板实参：`max<int>(10, 20);`
- 多个类型参数：`template <class T1, class T2> void f(T1 a, T2 b);`
- 普通（非类型）参数：`template <class T, int size> void f(T a) { T temp[size]; ... }`，调用 `f<int, 10>(1);`；`printArray<int, 5>(a);`
  - 尖括号里是编译期常量（`std::bitset<8>` 同理）。
- 与重载配合：`template <class T> T max(T a, T b)` 遇到 `max(x, m)`（int/double）无法推导 → 另写普通重载 `double max(int a, double b)`。
- **显式具体化（全特化）**：

```cpp
template <typename T>
bool isEqual(T a, T b) { return a == b; }

template <>
bool isEqual<const char*>(const char* a, const char* b) { return std::strcmp(a, b) == 0; }
```

  - C 字符串用 `==` 比的是指针地址 → 需要特化；
  - **必须先有通用模板**；特化签名必须与主模板匹配；
  - 用途：性能/空间优化，如 `std::vector<bool>` 的位压缩特化。
  - 函数特化 vs 函数重载：特化依附于主模板；重载是独立的函数。

### 10.3 类模板（第 17 周）

```cpp
template <class T>
class Stack {
    T buffer[100];
public:
    void push(T x);
    T pop();
};
template <class T>
void Stack<T>::push(T x) { ... }
template <class T>
T Stack<T>::pop() { ... }
Stack<int> st1;  Stack<double> st2;
```

- 可带多个参数、可带普通参数（逗号分隔，普通参数放在类型参数之后）：
  `template <class T, int size> class Stack { T buffer[size]; ... };` → `Stack<int, 100> st1; Stack<double, 200> st2;`
- 类模板中的静态成员**属于实例化后的类**（每个实例各一份）。
- C++17 引入类模板参数推导（CTAD）：`std::vector v = {1, 2, 3};`
- 实例化：函数模板隐式（按调用），类模板创建对象时显式指定模板实参；**没有被使用到的实例，编译器不会生成代码**。
- 跨文件使用的坑：模板定义通常写在头文件中（`file1.h`），否则别的编译单元看不到模板体无法实例化；`extern double max(double, double);` 之类声明解决不了 `S<float>` 的实例化问题。

### 10.4 万能引用与完美转发（第 17 周）

```cpp
void process(const std::string& s) {}
void process(std::string&& s) {}

template <typename T>
void transfer(T&& arg) { process(arg); }                    // ❌ arg 是具名变量 → 左值

template <typename T>
void perfectTransfer(T&& arg) { process(std::forward<T>(arg)); }  // ✅
```

- 模板里的 `T&&` 是**万能引用**（转发引用），不是右值引用：
  - 传左值 `std::string s` → `T` 推导为 `string&`，`T&&` 经**引用折叠**成为 `string&`；
  - 传右值 `std::string("world")` → `T` 为 `string`，`T&&` 为 `string&&`。
- `std::forward<T>(arg)`：`T` 推导为左值引用时转发成左值，否则转发成右值，保持实参原来的值类别 → **完美转发**。
- `transfer` 内直接 `process(arg)`：`arg` 有名有地址是左值 → 永远匹配 `const string&`（左值重载）。
- `std::move` vs `std::forward`：`move` 无条件转右值；`forward` 按模板实参还原原始值类别。

### 10.5 if constexpr（第 2 周、第 4–5 周、第 17 周）

```cpp
template <typename T>
std::string autoToString(T val) {
    if constexpr (std::is_same_v<T, std::string>) {
        return val;
    } else {
        return std::to_string(val);
    }
}
```

- 普通 `if` 的问题：**两个分支都必须能编译**；`T = string` 时 `std::to_string(string)` 不存在 → 编译错误。
- `if constexpr`：条件为 false 的分支被编译器**直接丢弃**，不参与实例化：
  - `T = string`：等价于 `return val;`
  - `T = int`：等价于 `return std::to_string(val);`
- 头文件：`<type_traits>`（`std::is_same_v`）。

### 10.6 模板元编程（TMP，第 17 周）

```cpp
template <int N>
class Fib {
public:
    enum { value = Fib<N - 1>::value + Fib<N - 2>::value };
};
template <> class Fib<0> { public: enum { value = 1 }; };
template <> class Fib<1> { public: enum { value = 1 }; };
std::cout << Fib<8>::value << std::endl;   // 编译期算出

template <int N>
constexpr int Fib() {
    if constexpr (N <= 1) return N;
    else return Fib<N - 1>() + Fib<N - 2>();
}
std::cout << Fib<8>() << std::endl;
```

- 模板在编译期递归展开，`enum { value = ... }` 充当编译期常量；特化充当递归终止条件。
- 注意两个版本**基线不同**：类模板版 `Fib<0> = Fib<1> = 1`，函数版 `N <= 1` 时返回 `N`（`Fib<0>() = 0`），算出来的数值不一样，别算混。
- 与 `constexpr` 函数、`if constexpr` 并列为 C++ 编译期计算手段。

---

## 11. 异常处理

### 11.1 错误与异常（第 17 周）

- 错误分类：语法错误（编译系统发现）；逻辑错误（测试发现）；**异常（Exception）**：运行环境造成（内存不足、文件操作失败等）。
- 异常特征：可以预见、无法避免；作用是提高程序**鲁棒性（Robustness）**。
- 传统错误处理方法（函数参数、返回值、引用参数、逐层返回）的缺陷：
  - 发现异常之处与处理异常之处不一致；
  - 程序结构不清楚；
  - 构造函数执行出现异常时无法用返回值通知。

### 11.2 机制（第 17 周）

```cpp
try { <语句序列> }
throw <表达式>;
catch (<类型> [<变量>]) { <语句序列> }
```

- `try` 监控；`throw` 抛掷异常对象；`catch` 捕获并处理。
- catch 的类型匹配规则同函数重载；一个 try 后可跟多个 catch，分别处理不同类型；变量可省（只写类型）。
- 嵌套传播（f → g → h 调用链）：
  - `h()` 中 `throw 1;` 由 `g()` 的 `catch(int)` 捕获；
  - `h()` 中 `throw "abcd";` 越过 `g()`，由 `f()` 的 `catch(char*)` 捕获；
  - 若沿调用链都未被捕获 → 由系统 abort（`std::terminate`）处理。

### 11.3 异常类、捕获顺序与重抛（第 17 周）

- 用类继承定义异常类体系：

```cpp
class FileErrors {};
class NonExist : public FileErrors {};
class WrongFormat : public FileErrors {};
class DiskSeekError : public FileErrors {};
```

- **catch 块排列顺序**：派生类在前，基类在后（`catch (FileErrors&)` 必须放最后），否则派生类异常会被基类 catch 截获。
- **按引用捕获**（`catch (WrongFormat&)`）：避免对象切片与多余拷贝。
- 特例：
  - 无参数 `throw;`：把当前捕获到的异常对象**重新抛掷**出去（`catch (int) { throw; }`）；
  - `catch (...)`：默认异常处理，捕获所有类型。
- `Assert` 模板（对程序验证特征的支持）：

```cpp
template <class T, class E>
inline void Assert(T exp, E e) {
    if (DEBUG) if (!exp) throw e;
}
```

- 实现定位：不影响对象布局；正常路径几乎无开销，异常路径靠栈展开调用析构函数清理资源 → 所以必须配合 RAII。

### 11.4 异常与资源泄漏（与 RAII 的联系，第 17 周）

- 反例：

```cpp
ALA *pa = readALA(dataSource);
try { pa->processAdoption(); }
catch (...) { delete pa; throw; }
delete pa;
```

  - 清理代码被迫重复、结构破碎（每处可能退出的地方都要写清理）；
  - 更好方案：`auto_ptr<ALA> pa(readALA(dataSource)); pa->processAdoption();` —— 正常或异常离开作用域都自动 delete（见 4.9）。

---

## 12. 运算符重载、函数对象与 Lambda

### 12.1 多态总览：一名多用（第 15 周）

- 多态：同一论域中一个元素可有多种解释，提高语言的灵活性。
- C++ 中「一名多用」的三条路线：
  - **函数重载**：名同、参数不同 → 编译期**静态绑定**（见 3.4）；
  - **template**：类属（类型参数化）→ 编译期实例化（见第 10 章）；
  - **虚函数**：同一函数接口、运行期按对象实际类型分派 → **动态绑定**（见第 9 章）。
- 运算符重载是函数重载的直接延伸：为自定义类型定义 `operator#`，让 `a + b` 这类中缀写法对对象同样可用，本质仍是「名同参数不同」的静态绑定。

### 12.2 运算符重载的规则与形式（第 15 周）

- 动机：内建（built-in）类型的运算符语义由**编译器**决定；自定义数据类型的运算语义要由**程序员**给出。作用：提高可读性、可扩充性。
- 实质：`a # b` 经编译器/链接器解析为 `operator#` 函数调用（需要做歧义控制、顺序与最佳匹配选择）。
- 两种定义方式：
  - **类成员函数**：隐含的 `this` 作为左操作数；
  - **带类参数的全局函数**（常声明为 `friend`）：形参显式写出全部操作数。
- 基本原则：
  - **不能重载的运算符**：`.`、`.*`、`::`、`?:`（课件列出；补充：`sizeof`、`typeid` 等也不能）；
  - 遵循原有语法：操作数个数（单目/双目）、优先级、结合性均不改变；
  - 至少有一个操作数是用户自定义类型（`new`、`delete` 除外）——不能给两个内建类型再造新运算符。
- `.*` 的用法（说明它为何不能重载）：`void (A::*p_f)(); p_f = &A::f; (a.*p_f)();` —— 类成员指针调用。
- **双目运算符**：
  - 成员形式：`<ret> operator#(<arg>)`，则 `a # b` ≡ `a.operator#(b)`；
  - 全局（友元）形式：`<ret> operator#(<arg1>, <arg2>)`，则 `a # b` ≡ `operator#(a, b)`；
  - 限制：`=`、`()`、`[]`（以及 `->`）**不能作为全局函数重载**，必须是成员函数。
- 例：复数 `+` 的两种写法：

```cpp
class Complex {
    double real, imag;
public:
    Complex() { real = 0; imag = 0; }
    Complex(double r, double i) { real = r; imag = i; }
    Complex operator+(Complex& x) {          // 成员形式：c = a.operator+(b);
        Complex temp;
        temp.real = real + x.real;
        temp.imag = imag + x.imag;
        return temp;
    }
};
// 友元/全局形式：c = operator+(a, b);
friend Complex operator+(Complex& c1, Complex& c2);
Complex operator+(Complex& c1, Complex& c2) {
    Complex temp;
    temp.real = c1.real + c2.real;
    temp.imag = c1.imag + c2.imag;
    return temp;
}
Complex a(1, 2), b(3, 4), c;
c = a + b;
```

- 例：枚举的自增与输出（`enum Day { SUN, MON, TUE, WED, THU, FRI, SAT };`）：

```cpp
Day& operator++(Day& d) { return d = (d == SAT) ? SUN : Day(d + 1); }
ostream& operator<<(ostream& o, Day& d) {
    switch (d) {
    case SUN: o << "SUN" << endl; break;
    case MON: o << "MON" << endl; break;
    // ... 其余分支
    }
    return o;
}
```

- 全局函数作补充：成员形式的左操作数必须是本类对象，想写 `10 + obj` 就要补全局版本：

```cpp
class CL {
    int count;
public:
    friend CL operator+(int i, CL& a);
    friend CL operator+(CL& a, int i);
};
obj + 10;   10 + obj;
```

- **永远不要重载 `&&` 和 `||`**：内建 `&&` 有短路求值（`if ((p != 0) && (strlen(p) > 10))` 左假则不求右）；重载后变成普通函数调用 `operator&&(expression1, expression2)`，两个实参都会求值，短路求值与求值顺序都丢了。
- 返回对象的效率：以 `Rational operator*(const Rational& r) const` 为例：
  - `return Rational(n * r.n, d * r.d);` —— 按值返回临时对象，正确简洁；
  - `Rational *result = new Rational(...); return *result;` —— 内存泄漏（对象已构造但没人能 delete）；
  - `static Rational result; result.n = n * r.n; result.d = d * r.d; return result;` —— 所有调用共用一个对象，`w = x*y*z` 连续运算相互覆盖；
  - 课件原则：**「尽可能让事情有效率，但不是过度有效率」**。

### 12.3 单目运算符重载与 `++a` / `a++`（第 15 周）

- 成员形式 `<ret> operator#()`（`this` 隐含）；全局形式 `<ret> operator#(<arg>)`。
- 前置与后置同名，靠一个 `int` **哑元参数（dummy argument）**区分；前置返回引用（左值），后置返回值（旧值临时对象）：

```cpp
class Counter {
    int value;
public:
    Counter() { value = 0; }
    Counter& operator++() {          // ++a：prefix，返回左值
        value++;
        return *this;
    }
    Counter operator++(int) {        // a++：postfix，哑元 int 区分
        Counter temp = *this;
        value++;
        return temp;
    }
};
```

### 12.4 赋值运算符 `=` 与自我赋值（第 15 周；拷贝构造见 8.1）

- 编译器自动生成的默认 `operator=`：**逐成员赋值**（member-wise assignment）；成员是对象时递归调用该成员类的 `operator=`。
- **赋值运算符重载不能继承**：派生类的 `operator=` 隐藏基类版本（需要时用 `using Base::operator=` 引出，并显式调用 `Base::operator=(...)`）。
- 约定：
  - 形参 `const A&`；返回 `A&` 并 `return *this;`（支持 `a = b = c` 链式赋值，与内建语义一致）；
  - 有指针成员时必须**深拷贝**，并做**证同测试**防自我赋值。
- 深拷贝版本：

```cpp
class A {
    int x, y;
    char *p;
public:
    A(int i, int j, char *s) : x(i), y(j) {
        p = new char[strlen(s) + 1];
        strcpy(p, s);
    }
    virtual ~A() { delete[] p; }
    A& operator=(A& a) {
        if (this == &a) return *this;      // 证同测试：自己给自己赋值
        x = a.x; y = a.y;
        delete[] p;
        p = new char[strlen(a.p) + 1];
        strcpy(p, a.p);
        return *this;
    }
};
```

- 变体（先分配、后释放）：`char *pOrig = p; p = new char[strlen(a.p)+1]; strcpy(p, a.p); delete[] pOrig; return *this;` —— 即使 `new` 失败，原对象仍完整。
- 自我赋值 `s = s` 的陷阱：先 `delete[] p` 再读 `a.p` 就是野指针（idle pointer）/ 数据已被毁；必须先判断 `this == &rhs`。
- Widget / Bitmap 写法：

```cpp
Widget& Widget::operator=(const Widget& rhs) {
    if (this == &rhs) return *this;     // 证同测试 identity test
    delete pb;
    pb = new Bitmap(*rhs.pb);
    return *this;
}
Widget& Widget::operator=(const Widget& rhs) {
    Bitmap* pOrig = pb;
    pb = new Bitmap(*rhs.pb);
    delete pOrig;
    return *this;
}
```

- 对象身份（object identity）vs 内容（content）：`void f(A& a1, A& a2)`、`f2(Derived&, Base&)` 传进来的两个引用可能指向同一对象，所以不能假设两个形参一定是不同对象；可用 `identity()` / ObjectID 比较（`p1->identity() == p2->identity()`）。

### 12.5 下标运算符 `[]` 与代理类（第 15 周）

- `[]` 返回引用才能作为左值；const 对象要调 const 版本（只读）：

```cpp
class string {
    char *p;
public:
    string(char *p1) { p = new char[strlen(p1) + 1]; strcpy(p, p1); }
    char& operator[](int i) { return p[i]; }               // 非 const：可读可写
    const char operator[](int i) const { return p[i]; }    // const：只读
    virtual ~string() { delete[] p; }
};
string s("aacd");   s[2] = 'b';              // ✅
const string cs("const");   cout << cs[0];   // ✅
cs[0] = 'D';                                 // ❌ const 版本返回 const char，是右值
```

- 二维数组目标：`data[1][2]` ≡ `data.operator[](1).operator[](2)`。难点在于 `operator[]` 只接受一个参数，无法一步定位二维下标。
- 方案：**代理类（proxy / surrogate）** `Array1D`：外层 `operator[]` 返回「第 i 行」的代理对象（保存行首指针 `p + i * num2`），代理自己的 `operator[]` 再取列：

```cpp
class Array2D {
public:
    class Array1D {                       // 代理类
        int *p;
    public:
        Array1D(int *p) { this->p = p; }
        int& operator[](int index) { return p[index]; }
        const int operator[](int index) const { return p[index]; }
    };
    Array2D(int n1, int n2) : num1(n1), num2(n2) { p = new int[n1 * n2]; }
    virtual ~Array2D() { delete[] p; }
    Array1D operator[](int index) { return p + index * num2; }
    const Array1D operator[](int index) const { return p + index * num2; }
private:
    int *p;
    int num1, num2;
};
Array2D data(2, 3);
data[1][2] = 0;      // data.operator[](1).operator[](2) = 0
```

### 12.6 函数调用运算符 `()` 与函数对象（第 15 周）

- 重载 `()` 使对象能像函数一样调用，称为**函数对象**（functor）：

```cpp
class Func {
    double para;
    int lowerBound, upperBound;
public:
    double operator()(double, int, int);
};
Func f;            // 函数对象
f(2.4, 0, 8);      // f.operator()(2.4, 0, 8)
```

- 用 `operator()` 做二维下标可省去代理类（一次传两个下标）：

```cpp
class Array2D {
    int n1, n2;
    int *p;
public:
    Array2D(int l, int c) : n1(l), n2(c) { p = new int[n1 * n2]; }
    virtual ~Array2D() { delete[] p; }
    int& operator()(int i, int j) { return (p + i * n2)[j]; }
};
```

- 标准库 `sort` 的第三个参数就是可调用对象，内部以 `comp(*it1, *it2)` 调用：

```cpp
template <class RandomAccessIterator, class Compare>
void sort(RandomAccessIterator first, RandomAccessIterator last, Compare comp);
```

- 同一个比较逻辑的四种写法：

```cpp
bool cmpInt(int a, int b) { return a < b; }                 // 普通函数
class CmpInt {
public:
    bool operator()(int a, int b) const { return a < b; }    // 函数对象
};
std::vector<int> items { 4, 3, 1, 2 };
std::sort(items.begin(), items.end(), cmpInt);               // 函数指针
std::sort(items.begin(), items.end(), CmpInt());             // 函数对象
std::sort(items.begin(), items.end(), [](int a, int b) { return a < b; });  // Lambda

std::function<bool(int, int)> f1(cmpInt);                    // 函数指针
std::function<bool(int, int)> f2(CmpInt());                  // 函数对象
std::function<bool(int, int)> f3([](int a, int b) { return a < b; });
```

### 12.7 函数指针 vs 函数对象（第 15 周）

| 方式 | 能否保存状态 | 编译器优化 | 效率 |
|---|---|---|---|
| 函数指针 | 不能（仅代码地址） | 无法内联（间接调用） | 较低 |
| 函数对象 | 能（成员变量） | 可内联 `operator()` | 高 |

- 带状态的函数对象：

```cpp
class Multiply {
    int factor;
public:
    Multiply(int f) : factor(f) {}
    int operator()(int x) const { return x * factor; }
};
Multiply times2(2), times5(5);
cout << times2(10);   // 20
cout << times5(10);   // 50
```

- 函数对象是「类」，每个对象携带自己的状态（`factor`），且 `operator()` 可直接内联；函数指针既存不下状态，也只能间接调用。

### 12.8 Lambda 表达式（第 15 周）

- Lambda 表达式 = **创建匿名函数对象的语法糖**。编译器生成一个匿名类，捕获的变量变成成员，函数体变成 `operator()`：

```cpp
auto add5 = [base = 5](int x) { return x + base; };
cout << add5(10);   // 15

// 编译器自动生成的匿名类（示意）
class __lambda_add5 {
    int base;
public:
    __lambda_add5(int _base) : base(_base) {}
    int operator()(int x) const { return x + base; }
};
```

- 起源：λ 演算（lambda calculus，Alonzo Church，1930 年代）：

| λ 演算表达式 | 含义（数学） | C++ 对应写法 |
|---|---|---|
| λx. x + 1 | 定义函数 f(x) = x + 1 | `[](int x) { return x + 1; }` |
| (λx. x + 1)(3) | 调用函数，结果是 4 | `[](int x) { return x + 1; }(3)` |

- 捕获列表：

| 写法 | 含义 |
|---|---|
| `[]` | 不捕获任何变量 |
| `[&]` | 以引用方式捕获所有在作用域内被用到的变量 |
| `[=]` | 以值拷贝方式捕获所有在作用域内被用到的变量 |
| `[=, &foo]` | 默认按值捕获，但 `foo` 按引用捕获 |
| `[bar]` | 仅按值捕获 `bar`，不捕获其他变量 |

- 典型用法——把 Lambda 传给 `std::function` 形参（回调 / 过滤）：

```cpp
vector<string> str_filter(vector<string> &vec, function<bool(string &)> matched) {
    vector<string> result;
    for (string tmp : vec)
        if (matched(tmp)) result.push_back(tmp);
    return result;
}
string pattern = ".com";
vector<string> filtered = str_filter(vec, [&](string &str) {
    if (str.find(pattern) != string::npos) return true;
    return false;
});
```

### 12.9 `std::function`（第 15 周）

- 通用函数封装器：能存储并调用**任意可调用对象**——普通函数、函数指针、成员函数、函数对象、Lambda。
- 用途：回调注册、事件处理、接口设计。
- 基本用法：

```cpp
void hello() { cout << "Hello!\n"; }
function<void()> f1 = hello;
function<void()> f2 = []() { cout << "Hi!\n"; };
f1();   f2();
```

- 原理（类型擦除 + 多态，课件示意）：

```cpp
struct _Base {
    virtual void call() = 0;
    virtual ~_Base() {}
};
template <class F>
struct _Model : _Base {
    F f;                              // 保存可调用对象
    _Model(F func) : f(func) {}
    void call() override { f(); }     // 多态调用点
};
_Base* _ptr;
// f1._ptr->call();   f2._ptr->call();
```

  内部用「基类指针 + 模板派生类」把各种可调用对象统一到 `call()` 接口下（虚函数动态绑定，见 9.5）。

### 12.10 类型转换运算符与 `explicit`（第 15 周）

- 形式：`operator 类型()`（不写返回类型）——让类对象能转换成其他类型：

```cpp
class Rational {
public:
    Rational(int n1, int n2) { n = n1; d = n2; }
    operator double() { return (double)n / d; }
private:
    int n, d;
};
Rational r(1, 2);
double x = r;     // 隐式转换
x = x + r;        // r 转成 double 后相加
```

- 作用：减少混合计算中需要定义的操作符重载函数数量（有了 `operator double`，不必再写 `operator+(double, Rational)` 一类）。
- 常见用例：流对象转 bool——`ostream f("abc.txt"); if (f) ...`。
- 多个转换目标会二义：

```cpp
class A {
public:
    operator int() { return 1; }
    operator double() { return 2.0; }
};
A a;
cout << a + 0;                        // 二义：转 int 还是 double？
cout << static_cast<double>(a) + 0;   // 显式指定后 OK
```

- `explicit operator double()`：禁止隐式转换，只允许 `static_cast<double>(a)` 等显式用法。

### 12.11 `<<` / `>>` 重载与继承下的输出（第 17 周；基础见 2.8）

- 用全局（常为友元）函数重载，返回 `ostream&` 以支持链式输出：

```cpp
class CPoint2D {
    double x, y;
public:
    friend ostream& operator<<(ostream&, CPoint2D&);
};
ostream& operator<<(ostream& out, CPoint2D& a) {
    out << a.x << "," << a.y << endl;
    return out;
}
CPoint2D a;  cout << a;
```

- `>>` 输入同理（见 2.8）。
- 继承下的问题：`CPoint3D : public CPoint2D` 的 `b`，`cout << b;` 调用的是基类 `operator<<`，只打印 x、y，**z 丢失**（`operator<<` 既非成员也非虚函数）。
- 方案 A：给 CPoint3D 再写一个 `operator<<` 重载（派生类多了会重复）。
- 方案 B（推荐）：把"打印"做成虚函数，`operator<<` 只负责转发（virtualizing non-member functions）：

```cpp
class CPoint2D {
    double x, y;
public:
    virtual void display(ostream& out) { out << x << ',' << y << endl; }
};
ostream& operator<<(ostream& out, CPoint2D& a) { a.display(out); return out; }

class CPoint3D : public CPoint2D {
    double z;
public:
    void display(ostream& out) override { CPoint2D::display(out); out << ',' << z << endl; }
};
```

- 非成员函数不能是虚函数 → 用虚成员函数做转发；与 9.11 缺省参数问题同源。

### 12.12 `operator->` / `operator*` 重载（第 17 周）

- 见 4.9：`operator->` 按一元运算符重载；`a->f()` ≡ `a.operator->()->f()`；返回指针或另一个重载了 `operator->` 的对象；常与 `operator*` 一起重载。
- 是 `auto_ptr`、`unique_ptr`、`shared_ptr` 等智能指针的语法基础；`AWrapper::operator->` 把成员访问转发到内部裸指针。

### 12.13 重载 `new` / `delete`（第 17 周）

- 见 4.8：`operator new(size_t [, ...])` 返回 `void*`、静态成员、可多个重载；`operator delete(void* [, size_t])` 只能一个；placement new / nothrow new 见 4.8。

### 12.14 其他散落提及（第 2、4–5、7、13 周）

- 第 7 周（指针部分）提到可重载：`>>`、`<<`、`++`、`=`、`[]` 等；
- `ostream` 的 `<<` / `istream` 的 `>>` 本身就是重载（见 2.8）；
- 第 13 周：枚举位或 `constexpr operator|`（见 1.9）。

---

## 附：高频易错速查

| 主题 | 易错点 |
|---|---|
| sizeof | 类型要括号；`sizeof x + y` 只作用于 x；`sizeof(A+1)` 是指针大小 |
| 整数 | 有符号溢出 UB；无符号回绕；`-1 > 1u` 为 true；固定宽度 `uint8_t` 当字符输出 |
| 浮点 | `0.3 == 0.2 + 0.1` 为 false；`9.8f != 9.8`；`setprecision` 只改显示；`0.1` 不精确 |
| 窄化 | `{}` 禁止窄化，`int c{d};` 编译错；`()` 和 `=` 允许静默截断 |
| auto | 丢顶层 const/引用、保留底层 const；`auto x{1}` C++17 起是 int；range-for 改元素要 `auto&` |
| 求值顺序 | 结合性 ≠ 求值顺序；`a + ++a` UB；`&&`/`||`/`?:`/`,` 及 C++17 的 `=`/`[]`/移位有序 |
| 逻辑 | `5 < x < 10` 恒真；`!x > y` 即 `(!x) > y`；`&&` 高于 `||` |
| 取模 | `(x % 2) == 1` 负数时错，用 `(x % 2) != 0` |
| 三目 | 只求值一个分支；两分支同为左值才是左值；右结合 |
| switch | 忘记 break 会 fall-through；case 必须是整型常量表达式；enum+switch 可编译期查漏 |
| `A a2();` | 是函数声明，不是对象 |
| 初始化表 | 按声明次序初始化不按书写顺序；const / 引用 / 对象成员必须用初始化表 |
| 默认构造 | 定义了任何构造函数，编译器不再提供默认构造 |
| 拷贝构造 | 默认逐成员（对象成员递归）；浅拷贝指针 → 双 delete；自定义拷贝要记得 `: a(b.a)` |
| 深浅拷贝 | 有裸指针/动态资源必须自定义深拷贝；`=delete` 禁拷贝、`=default` 要默认 |
| 右值引用 | `T&&` 只绑右值；具名右值引用是左值 → 要 `std::move`；`std::move` 只是类型转换 |
| 移动构造 | 窃取指针并把源置空；右值实参优先移动，左值用拷贝 |
| 空类 | 编译器默默生成 8 个函数（含两个 `operator&`）；`sizeof(Empty) >= 1` |
| 虚函数 | 构造/析构期只调到当前类版本；缺省参数静态绑定；非虚函数静态绑定 |
| 虚析构 | 多态基类析构必须 virtual，否则 `delete p` 只析构基类部分 |
| 访问控制 | 虚调用的访问权限按静态类型检查（`B* pb = &d; pb->f()`） |
| override/final | override 检查签名；final 禁止再覆盖；`f5(int) final` 后派生类不能再覆盖 |
| private 继承 | 不是 is-a；`eat(b)` 错；只用于实现复用 |
| 多继承 | 基类声明顺序决定构造/析构顺序与存储；菱形继承两份成员；虚继承共享一份，虚基类由最新派生类构造且先于非虚基类 |
| 多态数组 | 不要用基类指针遍历派生类数组（步长 `sizeof(基类)` 错位） |
| 友元 | 无传递性；友元不能借 Base& 访问 Base 的 protected；友元类成员需类完整定义 |
| 模板 | 定义放头文件；未用到的实例不生成代码；全特化前必须有主模板；`isEqual<const char*>` |
| 转发 | 模板中 `T&&` 是万能引用；引用折叠；`std::forward<T>` 保持值类别 |
| if constexpr | 丢弃的分支不实例化；普通 if 两边都要能编译 |
| 异常 | catch 派生类在前；按引用捕获；`throw;` 重抛；`catch(...)`；未捕获 → terminate |
| 智能指针/RAII | 析构自动释放；`operator->` 可重载；`c->f()` ≡ `c.operator->()->f()`；auto_ptr 已弃用 |
| 运算符重载 | `operator<<` 返回 `ostream&` 支持链式；派生类输出要用虚函数转发；`new` 可多版本、`delete` 只能一个 |
| 运算符重载规则 | 不可重载 `.` `.*` `::` `?:`；`=`、`()`、`[]`（及 `->`）必须是成员函数；至少一个操作数为自定义类型；不要重载 `&&` 和逻辑或（丢短路） |
| `++` 重载 | 前置 `operator++()` 返回引用（左值）；后置 `operator++(int)` 带哑元参数、返回旧值 |
| `operator=` | 默认逐成员（浅拷贝）；有指针须深拷贝 + 证同测试 `if (this == &rhs) return *this;`；赋值运算符不能继承 |
| `operator[]` | 返回引用才能当左值；const 重载返回 `const` 值；二维数组用代理类 `Array1D` 或改用 `operator()` |
| 函数对象 / Lambda | 函数指针不能存状态、难内联；函数对象可带成员状态、可内联；Lambda 是匿名函数对象语法糖；`[&]` 引用捕获、`[=]` 值捕获 |
| std::function | 通用可调用对象封装（函数 / 函数对象 / Lambda 等）；内部靠 `_Base`/`_Model` 虚调用实现类型擦除 |
| 类型转换运算符 | `operator double()` 隐式转换、减少混合运算重载；多个转换目标会二义（`a + 0`）；`explicit` 禁止隐式 |
