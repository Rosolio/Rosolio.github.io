---
title: cpp-review
date: 2026-12-18 14:17:10 +0800
categories: []
tags: []
private: false
---

# 面向对象部分考点详解（原 PPT：5-OO / 第11周 / 第13周 / 第14周）

> 依据课件 4 份 OO 文件展开：`5-OO`（类与对象基础，17 页）、`C__第11周`（拷贝/移动/右值引用/动态对象/const 成员，17 页）、`C__第13周`（常量表达式/静态成员/单件/友元/继承/虚函数，28 页）、`第14周课件_(1)`（虚函数进阶/抽象类/多继承，22 页）。
> 代码为课件示例的规整版（补全了省略号并修正了个别笔误）。**★ = 高频考点**（易出输出题、找错题、手写代码题）。

**目录**

1. [类与对象基础（5-OO）](#1-类与对象基础5-oo)
2. [拷贝构造、移动构造、右值引用、动态对象、const 成员（第11周）](#2-拷贝构造移动构造右值引用动态对象const-成员第11周)
3. [常量表达式、静态成员、单件、友元、继承、虚函数（第13周）](#3-常量表达式静态成员单件友元继承虚函数第13周)
4. [虚函数进阶、抽象类、多继承（第14周）](#4-虚函数进阶抽象类多继承第14周)
5. [易混点速查与自测题](#5-易混点速查与自测题)

---

## 1. 类与对象基础（5-OO）

### 1.1 为什么要 OOP：从 Stack 说起

非 OO 写法：数据与操作分离。

```cpp
#define STACK_SIZE 100
struct Stack { int top; int buffer[STACK_SIZE]; };

bool push(Stack &s, int i) {
    if (s.top == STACK_SIZE - 1) { printf("Stack is overflow.\n"); return false; }
    s.top++; s.buffer[s.top] = i; return true;
}
bool pop(Stack &s, int &i) { /* ... */ }

int main() {
    Stack st1, st2;
    st1.top = -1; st2.top = -1;      // 每个调用都必须记住初始化
    push(st1, 12); pop(st1, x);
    st1.buffer[2] = -1;              // 类外代码可以随意破坏内部数据
}
```

OO 写法：数据与操作封装进类。

```cpp
class Stack {
private:
    int top;
    int buffer[STACK_SIZE];
public:
    Stack() { top = -1; }
    bool push(int i);
    bool pop(int &i);
};

int main() {
    Stack st1, st2;
    st1.push(12); st1.pop(x);     // 初始化自动完成，内部数据无法从类外破坏
}
```

- 成员函数里写的 `top` 其实是 `this->top`：课件把它写成
  `bool push(Stack *const this, int i)` —— **this 指针是隐式形参**，这是理解成员函数、const 成员函数（2.7）、静态成员函数（3.2）的基础。
- 两个术语：**Encapsulation（封装）**、**Information Hiding（信息隐藏）**。

### 1.2 基本概念

- 程序 = Object1 + Object2 + … + Objectn；**Object = Data + Operation**；**Message = function call**；Class 是分类。
- **Object-Oriented**（有继承）vs **Object-Based without inheritance**（如 Ada）。
- 考点：术语对应关系（消息 = 成员函数调用；对象 = 数据 + 操作）。

### 1.3 软件评价标准

- Efficiency of Development（开发效率）
- **Quality**：
  - 外部：Correctness、Efficiency、Robustness、Reliability、Usability、Reusability
  - 内部：Readability、Maintainability、Portability
- 覆盖需求、架构、构建模式、代码、测试用例、项目组织各环节。
- 考点：给属性名判断属于内部还是外部质量属性（选择题）。

### 1.4 类与 ADT：头文件 / 源文件分离

```cpp
// date.h —— 只放声明（ADT 的接口）
class TDate {
public:
    void SetDate(int y, int m, int d);
    bool IsLeapYear();
private:
    int year, month, day;
};

// date.cpp —— 放实现
void TDate::SetDate(int y, int m, int d) { year = y; month = m; day = d; }
bool TDate::IsLeapYear() { return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0); }
```

- 类内直接写函数体 → 隐式 **inline**；类外定义要写 `类名::成员`。
- 对象的三种创建：`TDate t;`（栈）、`new TDate`（堆）、`p->SetDate(...)`。
- 考点：`::` 作用域解析；头文件只放声明、源文件放实现的理由（分离编译）。

### 1.5 C++20 模块（modules）

- 头文件文本包含的缺点：**重复解析**、易受**宏**和**包含顺序**影响（本质是文本替换，没有封装边界）。
- 命名模块：显式导出接口，使用者导入已编译的接口信息。

```cpp
// K.cppm —— 模块接口单元
export module K;
export int square(int x) { return x * x; }

// main.cpp —— 模块使用者
import K;
int main() { return square(3) == 9 ? 0 : 1; }
```

- **只导出 `export` 的实体**：`import M;` 后能调用 `func`，**不能**直接调用 `square`；要用 `square` 需自己 `import K;`，或在 M 里写 `export import K;`。
- 模块名 ≠ 源文件名；构建顺序由 import 依赖决定：先 K 的 **BMI**（Built Module Interface，Clang 常用 `.pcm`）→ 再 M 的 BMI → 再编译使用者 → 目标文件交给链接器。
- 考点：模块 vs 头文件对比；`export` / `import` / `export import` 的可见性；BMI 概念。

### 1.6 构造函数 ★

基本规则：

- 与类同名、无返回类型、**自动调用**、不可直接调用、可重载。
- **默认构造函数** = 无参（或全缺省）构造；未提供任何构造函数时编译器提供；**一旦自定义了构造函数，就不再提供默认构造函数**。
- 访问控制：可 `public` / `protected` / `private`（private 用于"接管对象创建"，见单件模式）。
- 现代写法：`=default`、`=delete`、委托构造、`explicit`。

```cpp
class A {
public:
    A();                                    // 默认构造
    A(int i);
    A(const char *p);
    A(int i, int j) : A(i) { /* ... */ }    // 委托构造：先调用 A(int)
    A(const A&) = default;                  // 显式要求编译器生成
    A(double) = delete;                     // 禁用该重载
};
```

调用形式与隐式转换：

```cpp
A a1 = A(1);    A a1(1);    A a1 = 1;        // 都调 A(int)
A a2 = A();     A a2;                        // 都调 A()；不能写成 A a2(); —— 那是函数声明！
A a3 = A("abcd");  A a3("abcd");  A a3 = "abcd";   // 都调 A(const char*)
A a[4];                                      // 调 a[0]~a[3] 各一次 A()
A b[5] = { A(), A(1), A("abcd"), 2, "xyz" }; // 2 和 "xyz" 走隐式转换
```

`explicit` 的目的——禁止隐式转换：

```cpp
class A { public: explicit A(int i); };
void process(A value);
process(1);      // ❌ 错误：explicit 构造不能隐式转换
process(A(1));   // ✅ 正确：明确表达转换意图
```

易错点：

- `A a();` 是**函数声明**（最令人烦恼的解析），不是对象定义。要定义对象写 `A a;` 或 `A a{};`。
- 自定义了 `A(int)` 之后，`A a;` 会报错（默认构造不再提供），要么写 `= default`，要么给所有参数缺省值。

### 1.7 成员初始化表 ★

```cpp
class A {
    int x;          // 声明次序：x → y → z
    const int y;
    int& z;
public:
    A() : y(1), z(x), x(0) { x = 100; }   // 书写顺序 y,z,x；实际按声明顺序初始化！
};
```

- **初始化表先于构造函数体执行**；按成员在类中的**声明次序**初始化，**与列表中书写顺序无关**（上例实际顺序：x(0) → y(1) → z(x)，此时 z 绑定的是 x=0）。
- 必须用初始化表的成员：**const 成员、引用成员、没有默认构造的对象成员**。
- 好处：直接初始化，省掉"先默认构造再赋值"（效率高，"减轻编译器负担"）；成员太多时可不用（降低可维护性）。
- **就地成员初值（C++11）**：`int x{0};` 在类内直接给默认值。
- 考点（输出题）：初始化表顺序与声明顺序不一致时的结果（见 5.2 自测题）。

### 1.8 统一初始化（Uniform Initialization）与窄化检查

```cpp
int x{0};                   // 标量
std::vector<int> v{1, 2};   // 容器
S s{1, "abc"};              // 聚合或匹配构造

double d = 3.14;
int a(d);     // 允许（可能静默截断）
int b = d;    // 允许（可能静默截断）
int c{d};     // ❌ 编译错误：窄化（narrowing）
```

- 花括号 vs `()` / `=` 的关键差别：**`{}` 禁止窄化**（编译期报错而不是悄悄截断）；还能规避 `A a();` 的函数声明歧义（写 `A a{};`）。
- 考点：给出三行初始化，判断哪行编译报错。

### 1.9 析构函数、RAII、private 析构 ★

- `~类名()`，无参数无返回，**对象消亡时自动调用**；可 public / private。
- **RAII**（Resource Acquisition Is Initialization）：资源在构造时获取、析构时释放；对比 GC：效率障碍、存在不能用 GC 的场合；析构负责释放非内存资源。
- **private 析构的套路**（强制在堆上创建 / 自主控制存储分配）：

```cpp
class A {
public:
    A() {}
    void destroy() { delete this; }
    static void free(A *p) { delete p; }   // 课件的 "Better Solution"
private:
    ~A();
};

// A a;                 // ❌ 析构私有：栈对象无法声明（离开作用域要自动调析构）
// A *p = new A; delete p;  // ❌ delete 需要访问析构函数
A *p = new A;
p->destroy();           // 可以自毁，但 delete this 之后 p 悬空
A::free(p);             // ✅ 推荐：静态成员函数在类内，可访问私有析构
```

- String 类完整例子（构造 / 析构配对）：

```cpp
class String {
    char *str;
public:
    String() { str = NULL; }
    String(const char *p) { str = new char[strlen(p) + 1]; strcpy(str, p); }
    ~String() { delete[] str; }
    int length() { return strlen(str); }
    char get_char(int i) { return str[i]; }
    void set_char(int i, char value) { str[i] = value; }
    char &char_at(int i) { return str[i]; }
    char *get_str() { return str; }
};
```

- 考点：构造函数里 `new`、析构函数里 `delete[]` 的配对；为什么 private 析构迫使对象只能 `new` 出来。

---

## 2. 拷贝构造、移动构造、右值引用、动态对象、const 成员（第11周）

### 2.1 拷贝构造函数与调用时机 ★

```cpp
class A {
public:
    A(const A& a);   // 参数必须是引用；写 A(A a) 会无限递归 / 编译错误
};
```

课件列出的三个调用场景（**必背**）：

```cpp
// 1) 创建对象时用同类对象初始化
A a;
A b = a;            // 也可以写 A b(a)

// 2) 按值传参
void f(A a) { ... }
A b2;  f(b2);       // 实参拷贝一份进形参

// 3) 按值返回
A f() { A a; ...; return a; }
f();                // 返回时拷贝
```

- 考点：数一段程序里拷贝构造被调了几次（按上表逐个场景数）。
- 补充：C++17 起返回纯右值（如 `return A();`）一定拷贝消除，不调拷贝构造；但按值传参、用已有对象初始化仍会调。

### 2.2 默认拷贝构造与深拷贝 ★

- 编译器生成的默认拷贝构造：**逐个成员直接复制**（member-wise initialization）；对**对象成员递归**调用其拷贝构造。
- **什么时候必须自己写**：成员里有指针/动态资源。默认拷贝后 `s1.p` 与 `s2.p` 指向同一块内存 → 两个对象析构时 **delete 两次**（重复释放）；一个先析构后另一个的指针变成**悬挂指针**。

```cpp
class string {
    char *p;
public:
    string(const char *str) { p = new char[strlen(str) + 1]; strcpy(p, str); }
    ~string() { delete[] p; }

    // 深拷贝：自己开一块内存
    string(const string &s) { p = new char[strlen(s.p) + 1]; strcpy(p, s.p); }
};

string s1("abcd");
string s2 = s1;   // 深拷贝：两对象各自一块内存，互不影响
```

- `=delete` 禁用拷贝：`A(const A&) = delete;`；`=default` 显式要求默认生成：`B(const B&) = default;`。

### 2.3 含成员对象的类 ★（找错题常客）

```cpp
class A {
    int x, y;
public:
    A() { x = y = 0; }
    void inc() { x++; y++; }
};

class B {
    int z;
    A a;
public:
    B() { z = 0; }
    B(const B& b) { z = b.z; }              // ❌ 没写初始化表：a 走的是 A::A() 默认构造！
    // 正解： B(const B& b) : a(b.a) { z = b.z; }
    void inc() { z++; a.inc(); }
};

B b1;  b1.inc();   // b1.z=1, b1.a.x=b1.a.y=1
B b2(b1);          // 取决于用哪个拷贝构造 ↓
```

| 用的拷贝构造 | b2.z | b2.a.x / b2.a.y |
|---|---|---|
| 默认拷贝构造（`=default`） | 1 | 1 / 1（递归调 A 的拷贝构造） |
| 自定义 `B(const B& b)` 但初始化表里没写 `: a(b.a)` | 1 | **0 / 0**（a 走了 A 的默认构造） |

- 规则：**自定义拷贝构造时，初始化表里没写的成员对象和基类一律走默认构造**。成员对象写 `a(b.a)`，基类写 `A(b)`（见 3.7）。
- 考点：写出 b2 各成员的值 / 指出自定义拷贝构造漏了什么。

### 2.4 左值、右值与右值引用 ★

概念：

- **左值 lvalue**：有身份、可继续使用的对象（有名字的变量、`*p`、`a = 1 + 2` 的 `a`）。
- **右值 rvalue**：临时值（`1 + 2`、`A()`、`getA()` 的返回值）。
- 课件出现的三类：lvalue / **prvalue**（`A()`、`string("test")`）/ **xvalue**（`std::move(x)` 的结果）。

绑定规则（考点：判断哪行报错）：

```cpp
int a = 1;
int &ra = a;             // ✅ 非常量左值引用 → 只能绑左值
const A &ca = getA();    // ✅ const 引用 → 左值或右值都可以（并延长临时对象生命周期）
A &aa = getA();          // ❌ 非常量左值引用不能绑右值
A &&aa2 = getA();        // ✅ 右值引用 → 只能绑右值
aa2.setVal(2);           // ✅ 右值引用本身是可修改的（它有名字，是左值表达式）
```

`std::move` 不移动任何东西，只是把左值转成 xvalue，好匹配右值引用参数：

```cpp
void process(int &&r) {}
void handle(int &&rvalue) {
    process(rvalue);              // ❌ rvalue 是命名变量 → 它是左值
    process(std::move(rvalue));   // ✅
}
```

另外两个合法绑定（课件）：`const string &name = generate();` 与 `string &&name = generate();` 都可以。

### 2.5 移动构造函数 ★

```cpp
class MyArray {
    int size;
    int *arr;
public:
    MyArray() : size(0), arr(NULL) {}
    MyArray(int sz) : size(sz), arr(new int[sz]) {}

    // 拷贝构造：重新开内存、逐元素复制
    MyArray(const MyArray &other) : size(other.size), arr(new int[other.size]) {
        for (int i = 0; i < size; i++) arr[i] = other.arr[i];
    }

    // 移动构造：接管指针，原对象置空
    MyArray(MyArray &&other) : size(other.size), arr(other.arr) { other.arr = nullptr; }

    ~MyArray() { delete[] arr; }
};

MyArray change_aw(const MyArray &other) { MyArray aw(other.get_size()); /* ... */ return aw; }

MyArray myArr(5);
MyArray myArr2 = change_aw(myArr);   // 返回临时对象 → 自动匹配移动构造（不再深拷贝）
```

- 要点：移动构造**窃取**资源（`arr(other.arr)`），并把原对象指针 `nullptr`（防止析构重复释放）。
- 什么时候调移动：实参/返回值是右值/临时对象、显式 `std::move`。实参是 `const MyArray&` 时仍走拷贝构造。
- 考点：在拷贝/移动构造里加输出，写出某行调的是哪个（如 `change_aw` 返回临时 → 移动构造）。

### 2.6 动态对象：new / delete ★

```cpp
A *p = new A;      // 三步：堆上申请 sizeof(A) → 调用 A::A()（默认构造）→ 返回地址
A *q = new A(1);   // 调 A::A(int)
delete p;          // 两步：调用析构函数 → 释放空间
p = NULL;          // 删除后置空，防止误用野指针
```

| 对比 | `new` / `delete` | `malloc` / `free` |
|---|---|---|
| 调用构造/析构 | ✅ | ❌（只分配/释放内存） |
| 返回类型 | 带类型的 `A*` | `void*`，必须强转：`(A*)malloc(sizeof(A))` |
| 是否可重载 | 可重载（见提纲——课件范围之外） | 不可 |

- 为什么引入 new/delete：让**构造函数和析构函数自动调用**，解决初始化与清理问题。

**动态对象数组**：

```cpp
A *p = new A[100];   // 调 100 次默认构造（类必须有默认构造）
delete[] p;          // [] 不能省：对每个元素调析构
A *q = new A[5]{ A(1), A(2) };   // C++11：前 2 个调 A(int)，其余按空初始化列表构造
```

- C++98/03 不能显式初始化数组元素；C++11 起可以用花括号初始化列表。
- 考点：`delete` 与 `delete[]` 混用（`delete p` 只析构第一个元素，未定义行为）；忘记 delete → 内存泄漏。

### 2.7 const 成员与 mutable ★

**const 成员变量**——必须在成员初始化表里初始化：

```cpp
class A {
    const int x;
public:
    A(int c) : x(c) {}
};
```

**const 成员函数**：

```cpp
class A {
    int x, y;
public:
    A(int x1, int y1) : x(x1), y(y1) {}
    void f() { x = 1; y = 1; }             // 非 const 成员函数
    void show() const { cout << x << y; }  // const 成员函数
};

const A a(0, 0);
a.f();      // ❌ 常对象不能调用非 const 成员函数
a.show();   // ✅ 常对象只能调用 const 成员函数
```

- 本质（课件）：编译器把 `this` 变成"指向常量的常量指针"：
  - `void A::f()` ≈ `void f(A *const this);`
  - `void A::show() const` ≈ `void show(const A *const this);`
- 普通（非 const）对象可以调 const 成员函数；如果同时有 const/非 const 重载，普通对象优先调非 const 版本。
- **const 成员函数承诺不改变对象的可观察状态**（接口设计目标）。

**mutable**——允许在 const 成员函数里修改的成员（课件 Fib 缓存例）：

```cpp
struct Fib {
    int n_;
    mutable bool cached = false;
    mutable int cache = 0;
    Fib(int n) : n_(n) {}
    int value() const {
        if (!cached) { cache = fib(n_); cached = true; }   // 查询里做缓存：对外仍是"不改变状态"
        return cache;
    }
};
```

课件的另一个"绕过 const"的间接方式（了解）：引用成员指向外部内存，const 函数能改所指数据：

```cpp
class A {
    int a;
    int &indirect_int;
public:
    A() : indirect_int(*new int) {}
    ~A() { delete &indirect_int; }
    void f() const { indirect_int++; }   // 合法：改的不是对象本身
};
```

- 考点：const 对象能调哪些函数；const 成员函数内哪些修改是合法的（mutable 成员、通过指针/引用间接访问的数据）。

---

## 3. 常量表达式、静态成员、单件、友元、继承、虚函数（第13周）

### 3.1 constexpr / consteval ★

- **常量表达式**：编译期即可算出结果的表达式；好处：把计算前移到编译期 → 更快、错误更早暴露。
- **constexpr**：可在编译期求值（**也允许运行期**求值）。
- **consteval（C++20）**：只能修饰函数，**必须**在编译期求值，调用点不是常量表达式就报错。
- 适用场合：数组大小、非类型模板实参、switch 的 case 标签、查表/位运算等。

```cpp
constexpr int sqr(int x) { return x * x; }
constexpr int A = sqr(10);     // 编译期求值

int y = 3;
int B = sqr(y);                // ✅ constexpr 函数允许运行期求值

consteval int pow2(int n) { return 1 << n; }
constexpr int M = pow2(8);     // ✅
// int r = pow2(y);            // ❌ y 不是常量表达式
```

**constexpr 让"按位或"进 case 标签**：

```cpp
enum Flags { GOOD = 0, FAIL = 1, BAD = 2, EOF = 3 };
constexpr int operator|(Flags f1, Flags f2) { return int(f1) | int(f2); }

switch (x) {
    case BAD: break;
    case EOF: break;
    case BAD | EOF: break;   // 加了 constexpr 才是常量表达式，才合法
    default: break;
}
```

> 不加 `constexpr` 时 `BAD | EOF` 的返回值不是常量表达式 → `case` 报错（课件原话 "error. return value is not const"）。

**constexpr 构造 + constexpr 对象 / 数组**：

```cpp
struct Point {
    int x, y;
    constexpr Point(int xx, int yy) : x(xx), y(yy) {}
};
constexpr Point origo(0, 0);                       // 完全常量，编译期对象
static_assert(origo.x == 0);
constexpr int z = origo.x;
constexpr Point a[] = { Point(0,0), Point(1,1), Point(2,2) };
constexpr int x = a[1].x;                          // x = 1
```

- 考点：`const` / `constexpr` / `consteval` 三者区别；给几行代码判断哪行编译错（consteval 收到非常量实参）。

### 3.2 静态成员 ★

动机：同类的不同对象如何共享变量？全局变量缺乏数据保护、且名污染。

**静态成员变量**：

```cpp
class A {
    int x, y;
    static int shared;      // 声明
public:
    static int get() { return shared; }
};

int A::shared = 0;          // 定义在类外：不写 static，全程序只此一份
// C++17 起可以类内写： inline static int shared = 0;
```

- 特性：**类对象共享（唯一拷贝）**；遵循类的访问控制；类外定义一次（放 .cpp，不接头文件）。
- 写法：`int A::shared = 0;`（定义时不要再写 `static`）。

**静态成员函数**：

```cpp
class A {
    static int shared;
    int x;
public:
    static void f() { /* 只能用 shared，不能碰 x */ }
    void q() { /* 既能用 x 也能用 shared */ }
};
```

- **静态成员函数只能访问静态成员变量、调用静态成员函数**（没有 this，不能访问非静态成员）；遵循访问控制。
- 两种访问方式：`A a; a.f();` 或 `A::f();`（"类也是对象"）。

**计数例**：

```cpp
class A {
    static int obj_count;
public:
    A()  { obj_count++; }
    ~A() { obj_count--; }
    static int get_num_of_obj() { return obj_count; }
};
int A::obj_count = 0;
```

- 考点：静态成员类外定义要写 `类名::`；静态成员函数不能访问非静态成员；`sizeof(对象)` 不含静态成员。

### 3.3 单件模式（Singleton）

```cpp
class singleton {
protected:                              // 类外不能直接造对象
    singleton() {}
    singleton(const singleton&);        // 禁止拷贝（声明为 private 且不实现）
public:
    static singleton* instance() {
        return m_instance == NULL ? m_instance = new singleton : m_instance;
    }
    static void destroy() { delete m_instance; m_instance = NULL; }
private:
    static singleton* m_instance;
};

singleton* singleton::m_instance = NULL;   // 静态成员类外初始化
```

- 每一处为什么：`protected` 构造 → 外部不能 `new singleton`；禁止拷贝；`instance()` 懒加载（首次创建，以后返回同一对象）；`destroy()` 回收；Resource Control 原则 "谁创建，谁归还"。
- 考点：第一次 / 第二次调用 `instance()` 返回什么；为什么拷贝构造要声明为私有；静态成员类外初始化。

### 3.4 友元 ★

动机：类外函数要访问 private 成员只能走 public 接口 → 降低访问效率、缺乏灵活性（课件 Matrix × Vector 的 `multiply` 例子）。

定位：**友元是"数据保护"与"存取效率"之间的折中方案**；友元可以访问当前类所有 private / protected 成员。

三种声明（必背）：

```cpp
void func();                       // 全局函数
class B;                           // 前向声明
class C { /* ... */ void f(); };   // 需要 C 的完整定义

class A {
    friend void func();            // 1) 友元函数（全局函数）
    friend class B;                // 2) 友元类：B 的所有成员函数都是 A 的友元
    friend void C::f();            // 3) 友元类成员函数
};
```

规则与考点：

- **友元不具有传递性**（B 是 A 的友元，不等于 B 的友元也是 A 的友元）；友元关系是单向的。
- 声明友元类/友元成员函数时，对方要先有声明/完整定义（`class B;` 前置声明；`C::f` 需要 C 已定义）。
- 友元函数如果之前没声明过，`friend` 声明会把它当成已声明（置于类所在作用域）。
- 考点：Matrix/Vector 互友时"能编译吗？"——需要前置声明（`class Vector;` 先于 Matrix 定义）。

### 3.5 接口设计原则 / Law of Demeter

- **避免把 data member 放在公开接口中**；努力让接口**完满（complete）且最小化**。
- 课件 AccessLevels 例：`getReadOnly()`（只读）、`setReadWrite()/getReadWrite()`（读写）、`setWriteOnly()`（只写）、`noAccess`（不暴露）；每个成员按需要只开 get / set / 两开 / 不开。
- 课件在此页点出 **Law of Demeter（迪米特法则 / 最少知识原则）**：对象只与自己的"直接朋友"通信，不要通过 getter 链去操纵别人内部的对象。
- 考点：给成员设置 get/set 的判断；"为什么要避免公开 data member"。

### 3.6 继承基础与访问控制 ★

继承的作用：目标代码复用、对事物分类、派生类是基类的具体化、层次化描述、增量开发。

```cpp
class Student {
    int id;
public:
    char nickname[16];
    void set_ID(int x) { id = x; }
    void SetNickName(char *s) { strcpy(nickname, s); }
    void showInfo() { cout << nickname << " : " << id << endl; }
};

class Undergraduate_Student : public Student {
    int dept_no;
public:
    void setDeptNo(int x) { dept_no = x; }
    void SetNickName();      // 同名重定义：隐藏基类版本
    void showInfo() { cout << dept_no << ": " << nickname << endl; }
};
```

- 三种继承方式：
  - `public`：基类 public→public、protected→protected（is-a 关系）；
  - `protected`：基类 public/protected→protected；
  - `private`：基类全部→private（implemented-in-terms-of）。
  - ⚠ `class` 默认 **private** 继承、`struct` 默认 public 继承（写 `class D : B, C { };` 时注意）。
- 修改个别成员可见性：派生类里写 `using Student::nickname;`，放在不同访问区即可（如放 `private:` 区把基类 public 成员收窄为 private）。
- 保护成员 protected：派生类内可访问基类 protected 成员，但**不能通过基类对象访问**（只能经由派生类对象 / this，详见 4.4）。
- 声明时不能带继承说明：`class U : public Student;` ❌；`class U;` ✅。

### 3.7 构造/析构顺序、基类构造调用、using A::A ★

```cpp
class A {
    int x;
public:
    A() { x = 0; }
    A(int i) { x = i; }
};

class B : public A {
    int y;
public:
    B() { y = 0; }
    B(int i) { y = i; }
    B(int i, int j) : A(i) { y = j; }   // 显式调用基类非默认构造
    B(const B& b) : A(b) { /* ... */ }  // 自定义派生类拷贝构造必须显式拷贝基类
};

B b1;        // 执行 A::A() 和 B::B()
B b2(1);     // 执行 A::A() 和 B::B(int)
B b3(0, 1);  // 执行 A::A(int) 和 B::B(int, int)
```

- **构造次序：基类构造函数 → 派生类成员类的构造函数 → 派生类构造函数**；**析构次序与构造相反**。
- 缺省调用基类的默认构造函数；要调基类非默认构造必须在派生类构造函数的**成员初始化表**里写 `: A(i)`。
- 如果基类没有默认构造，而派生类所有构造都没写 `: A(...)` → 编译错误。
- **继承构造函数**：`class B : public A { public: using A::A; };`
- 考点（输出题）：给基类 + 成员类 + 派生类都加输出，求构造/析构调用顺序。

### 3.8 类型相容 / 赋值相容 / 对象切片 ★

设 `class B : public A`：

```cpp
A a;  B b;
a = b;            // ✅ 派生类对象赋给基类对象 → 对象切片（派生类属性已不存在，对象身份改变）
b = a;            // ❌ Error

A &r_a = b;       // ✅ 基类引用绑定派生类对象（对象身份不变，还是 B）
A *p_a = &b;      // ✅
B &r_b = a;       // ❌ Error
B *p_b = &a;      // ❌ Error

void func1(A &a) { a.f(); }
func1(b);         // 调 A::f（f 非虚 → 静态绑定）
```

- **对象切片**：`A a = b;` / `a = b;` 只复制 A 那部分，属于派生类的成员被丢掉。
- 指针/引用赋值相容：**基类指针/引用可以指向派生类对象**，反过来不行。
- 课件提问：`func1(b)` 里 `a.f()` 调 A::f 还是 B::f？→ **A::f**（见 3.9：非虚函数静态绑定）。
- 考点：哪些语句合法（`a=b` OK、`b=a` Error、`A& = b` OK、`B& = a` Error）；"传参尽量用引用，避免拷贝传参造成切片"。

### 3.9 静态绑定与动态绑定、虚函数 ★

| | 前期绑定（静态绑定） | 动态绑定（后期绑定） |
|---|---|---|
| 何时决定 | 编译时刻 | 运行时刻 |
| 依据 | 对象的**静态类型** | 对象的**实际类型** |
| 优缺点 | 效率高、灵活性差 | 灵活性高、效率低 |
| 何时发生 | 默认 | 需显式 `virtual` |

```cpp
class A { public: virtual void f(); };
class B : public A { public: void f(); };   // 基类中是虚函数 → 派生类重定义自动为虚

A a; B b;
A *p = &a;  p->f();   // 调 A::f
p = &b;     p->f();   // 调 B::f（动态绑定，查 vtable）
```

- 规则：**基类中定义为 virtual 的成员函数，派生类中对其重定义（同名同签名）的函数自动是虚函数**（派生类写不写 `virtual` 都行，建议写 `override`）。
- 考点：判断 `p->f()` 调哪个版本；静态类型 vs 动态类型的区分。

### 3.10 虚函数的限制（5 条，必背）★

1. 只有**类的成员函数**才可以是虚函数（全局函数不行）；
2. **静态成员函数**不能是虚函数（属于类，没有 this）；
3. **内联成员函数**不能是虚函数（编译时就已展开）；
4. **构造函数**不能是虚函数（对象还没建好、虚表尚未建立）；
5. **析构函数**可以（且基类往往应该）是虚函数。

- 考点：逐条判断对错；"为什么构造函数不能是虚函数 / 析构函数为什么应该是虚函数"。

### 3.11 虚函数表 vtable ★

```cpp
class A {
    int x, y;
public:
    virtual void f();
    virtual void g();
    void h();            // 非虚，不进表
};

class B : public A {
    int z;
public:
    void f();            // 重写 → 覆盖 B_vtable 中 f 的槽位
    void h();            // 非虚，只是隐藏
};

// A_vtable = [ A::f , A::g ]
// B_vtable = [ B::f , A::g ]   ← f 被替换，g 沿用

A a;  B b;  A *p;
p = &a;  p->f();   // 取 A_vtable[0] → A::f
p = &b;  p->f();   // 取 B_vtable[0] → B::f
p->h();            // 非虚：编译期直接绑定 A::h
```

- 实现：对象内存里多一个指针（vptr）指向本类的虚函数表；表里只放**虚函数**的入口地址；派生类虚表 = 覆盖重写项 + 沿用基类项。
- 课件演示（理解思想即可）：`(**((char *)p - 4))(p)` —— 从对象头取出 vptr，再取表中函数指针，把 `p` 当 this 传进去。
- 代价：**空间**（每个对象一个 vptr + 每个类一张 vtable）、**时间**（间接查表调用）。
- 考点：给定类层次填出 A_vtable / B_vtable；说明 `p->h()` 不走表。

---

## 4. 虚函数进阶、抽象类、多继承（第14周）

### 4.1 构造 / 析构期间调用虚函数 ★（经典必考输出题）

```cpp
class A {
public:
    A() { f(); }               // 构造 A 期间调用 f()
    virtual void f();
    void g();
    void h() { f(); g(); }     // 非虚接口
};

class B : public A {
public:
    void f();                  // 重写
    void g();                  // 隐藏（非虚）
};

B b;  A *p = &b;
```

| 语句 | 实际调用 | 理由 |
|---|---|---|
| `B b;` | `A::A()` 内调 **A::f**；然后 `B::B()` | 构造基类时对象还是"A"（vptr 还指向 A_vtable，B 部分尚未构造） |
| `p->f()` | **B::f** | 虚函数动态绑定 |
| `p->g()` | **A::g** | g 非虚 → 静态绑定 |
| `p->h()` | **A::h** → 内调 **B::f**、**A::g** | h 非虚（静态绑定）；h 里 `f()` 是虚调用（对象已完整构造）；`g()` 非虚 |

- 总调用序列（课件标注）：`A::A()`、`A::f`、`B::B()`、`B::f`、`A::g`、`A::h`、`B::f`、`A::g`。
- 结论：**直到构造函数返回之后，对象方可正常使用**——不要在构造/析构函数里调虚函数并指望多态生效。

第二个例子（成员函数体内的名字查找）：

```cpp
class A { public: virtual void f(); void g(); };
class B : public A {
public:
    void f() { g(); }   // 在 B 的作用域里找 g → 先找到 B::g
    void g();
};
B b;  A *p = &b;
p->f();   // 调 B::f，其内部 g() → B::g（this 是 B* const）
```

- 考点：输出顺序题必考；"为什么构造期调的是 A::f"——上层是 vtable 指针此时还指向 A 的表，B 部分尚未构造。

### 4.2 override 与 final ★

```cpp
struct B {
    virtual void f1(int) const;
    virtual void f2();
    void f3();
    virtual void f5(int) final;
};

struct D : B {
    void f1(int) const override;   // ✅ 与 B::f1 签名匹配
    void f2(int) override;         // ❌ B 没有 f2(int) 这种签名
    void f3() override;            // ❌ f3 不是虚函数
    void f4() override;            // ❌ B 根本没有 f4
    void f5(int);                  // ❌ B 的 f5 已声明为 final
};
```

- `override`：显式声明"我在重写基类虚函数"——签名不符/基类非虚/基类没这个函数都会**编译报错**（防止漏写 virtual 或参数写错）。
- `final`：禁止派生类继续重写该虚函数。
- 考点：5 行里只有第一行对；说出其余 4 行各错在哪。

### 4.3 访问控制细节：派生类放宽可见性 ★

```cpp
struct B { protected: virtual void f() {} };
struct D : B { public: void f() override {} };   // 把 f 从 protected 放宽为 public

D d;  d.f();        // ✅ 直接调用：编译期检查 D::f，是 public
B *pb = &d;
pb->f();            // ❌ 编译错误：通过基类指针调用，编译期按 B::f（protected）检查，类外不可访问
```

- 规则：虚函数调用是否合法在**编译期**按指针/引用的**静态类型**检查；动态绑定只决定运行期调哪个函数体。

### 4.4 友元与 protected ★

```cpp
class Base {
protected:
    int prot_mem;
};

class Sneaky : public Base {
    friend void clobber(Sneaky&);   // 友元
    friend void clobber(Base&);
    int j;                          // class 默认 private
    void clobber(Sneaky &s) { s.j = s.prot_mem = 0; }  // ✅ 能访问 Sneaky 对象的 private/protected
    void clobber(Base &b)  { b.prot_mem = 0; }         // ❌ 不能访问 Base 对象的 protected 成员
};
```

- 规则：protected 成员只对"经由**派生类对象**（或派生类内的 this）"的访问开放；对**基类对象本身**的访问不开放——即便声明成友元也不行（友元只授予它被声明所在作用域里能用的权限）。
- 考点：判断两个 `clobber` 哪个错（第二个错）。

### 4.5 纯虚函数与抽象类 ★

```cpp
class AbstractClass {
public:
    virtual int f() = 0;   // 纯虚函数：原型后加 = 0
};
```

- 纯虚函数：声明时在函数原型后加 `= 0`；往往只给声明、不给实现（也可以在外面给定义，但派生类必须重写）。
- **抽象类**：至少包含一个纯虚函数；**不能用于创建对象**；为派生类提供框架；派生类必须实现全部纯虚函数才能实例化。
- 多态调用例子：

```cpp
class Figure { public: virtual void display() = 0; };
class Rectangle : public Figure { public: void display() { /*...*/ } };
class Ellipse  : public Figure { public: void display() { /*...*/ } };

Figure *a[100];
a[0] = new Rectangle();
a[1] = new Ellipse();
for (int i = 0; i < num_of_figures; i++) a[i]->display();   // 多态
```

- 考点：抽象类不能 `new`/不能定义对象；派生类没实现完纯虚函数仍是抽象类；`= 0` 的函数也可以有定义（通过 `Base::f()` 显式调）。

### 4.6 抽象工厂模式（Abstract Factory）

```cpp
class Button;  class Label;                    // 抽象产品
class MacButton : public Button {};   class WinButton : public Button {};
class MacLabel  : public Label  {};   class WinLabel  : public Label  {};

class AbstractFactory {                        // 抽象工厂
public:
    virtual Button* CreateButton() = 0;
    virtual Label*  CreateLabel()  = 0;
};

class MacFactory : public AbstractFactory {    // 具体工厂
public:
    MacButton* CreateButton() { return new MacButton; }   // 课件原样：返回具体类型也合法（协变返回）
    MacLabel*  CreateLabel()  { return new MacLabel; }
};
class WinFactory : public AbstractFactory {
public:
    WinButton* CreateButton() { return new WinButton; }
    WinLabel*  CreateLabel()  { return new WinLabel; }
};

AbstractFactory *fac;
switch (style) {
    case MAC: fac = new MacFactory; break;
    case WIN: fac = new WinFactory; break;
}
Button *button = fac->CreateButton();
Label  *label  = fac->CreateLabel();
```

- 要点：把"创建哪一族对象"集中到工厂；产品（Button/Label）和工厂（AbstractFactory）都是抽象基类；客户端只依赖抽象接口；新增一个平台 = 新增一套具体产品 + 新增一个具体工厂。
- 考点：识别角色（抽象产品 / 具体产品 / 抽象工厂 / 具体工厂）；为什么用抽象工厂而不是到处 `new`；由谁负责 delete（课件未展开）。

### 4.7 虚析构函数 ★

```cpp
class B { public: virtual ~B() = default; };      // 多态基类必须有虚析构
class D : public B { mystring name; /* ... */ };

B *p = new D;
delete p;   // 若 ~B 非虚：只调 ~B（静态绑定），D 的 mystring 不析构 → 资源泄漏
```

- 规则：多态基类的析构函数应为虚（`virtual ~B()` 或 `virtual ~B() = default;`）；派生类析构自动是虚。调用顺序：先 D 的析构清理自己资源，再自动调基类析构。
- 考点：`B* p = new D; delete p;` 的非虚析构泄漏场景；什么时候不必虚析构（不作为多态基类、不经基类指针 delete）。

### 4.8 LSP 与继承设计 ★

**public 继承 = is-a**（"确定 public inheritance 是真正意义的 is_a 关系"）：派生类对象必须能替代基类对象（里氏替换原则 LSP）。

**(1) 不要定义与继承而来的非虚成员函数同名的成员函数**

```cpp
class B { public: void mf(); };
class D : public B { public: void mf(); };

D x;
B *pB = &x;  pB->mf();   // B::mf
D *pD = &x;  pD->mf();   // D::mf
```

同一个对象用不同指针调用行为不同 → 语义割裂。要么做成 `virtual`，要么不要同名。

**(2) Square : Rectangle（违反 LSP 的经典反例）**

```cpp
class Rectangle {
public:
    void setHeight(int);  void setWidth(int);
    int height() const;   int width() const;
};
class Square : public Rectangle { public: void setLength(int); /* ... */ };

void Widen(Rectangle &r, int w) {
    int oldHeight = r.height();
    r.setWidth(r.width() + w);
    assert(r.height() == oldHeight);   // 传入 Square：改宽同时改高 → 断言失败！
}
```

修法：不让 Square 继承 Rectangle（重新设计公共接口），或不把 Square 当作 Rectangle 用。

**(3) Penguin / FlyingBird（违反 LSP 的反例）**

```cpp
class FlyingBird    { virtual void fly() { /* ... */ } };
class NonFlyingBird { /* ... */ };
// 若硬把 fly() 放进公共基类，Penguin 里只能写：
// virtual void fly() { error("Penguins can't fly!"); }
```

修法：把 `fly()` 只放在会飞的类里（拆 FlyingBird / NonFlyingBird）。

### 4.9 private 继承

```cpp
class CHumanBeing { /* ... */ };
class CStudent : private CHumanBeing { /* ... */ };

void eat(const CHumanBeing &h) { /* ... */ }
CHumanBeing a;  CStudent b;
eat(a);   // ✅
eat(b);   // ❌ Error：private 继承不能隐式转换成基类引用
```

- 语义：**implemented-in-terms-of**（用基类来实现自己），不是 is-a。
- 何时用（课件三条）：需要使用基类的 **protected 成员**；需要**重载 virtual 函数**改变实现；**不希望基类被 client 使用**（接口不外露）。
- "在设计层面无意义，只用于实现层面"。
- 对比 public 继承：public 下 `CStudent` 可隐式转 `CHumanBeing&`（is-a）；private 继承只把基类 public/protected 成员变成派生类内部可用。

### 4.10 三种函数的继承性对比

| 函数种类 | 继承什么 | 子类义务 |
|---|---|---|
| **纯虚函数** | 只继承接口 | 必须继承接口 + **必须提供实现** |
| **普通虚函数** | 接口 + 缺省实现 | 必须继承接口；**可以**继承缺省实现（也可重写） |
| **非虚函数** | 接口 + 实现 | **必须同时继承接口和实现** |

课件 Shape 例：`virtual void draw() const = 0;`（纯虚）、`virtual void error(const string& msg);`（普通虚）、`int objectID() const;`（非虚）。

### 4.11 绝对不要重新定义继承来的缺省参数值 ★

```cpp
class A { public: virtual void f(int x = 0) = 0; };
class B : public A { public: void f(int x = 1) { cout << x; } };
class C : public A { public: void f(int x)      { cout << x; } };

A *p_a = &b;   p_a->f();    // 输出 0  ← 调的是 B::f，但缺省参数取的是 A 的 0！
A *p_a1 = &c;  p_a1->f();   // 输出 0  ← 调 C::f，C 没重写缺省值，仍取 A 的 0
```

- 原理：**虚函数动态绑定，缺省参数静态绑定**——缺省实参在编译期按指针/引用的**静态类型**（A::f 的 `x=0`）填入调用点；对象里只记录虚函数的入口地址，vtable 不保存缺省值。
- 结果 = "调用派生类的函数，却用基类的缺省参数"；所以：基类虚函数给了缺省值，派生类不要改。
- 课件还标注：缺省参数静态绑定也是出于效率考虑。
- 考点：给一段带缺省参数的虚函数层次，写输出（恒为基类的缺省值）；解释为什么。

### 4.12 多继承与虚基类 ★

```cpp
class <派生类名> : [继承方式] <基类名1>, [继承方式] <基类名2>, ... { 成员表 };
class D : public B, public C { ... };
```

- 继承方式 public/private/protected，规则同单继承；派生类拥有所有基类的所有成员。

**钻石问题**：`Bed` 和 `Sofa` 都继承 `Furniture`（含 `weight`、`SetWeight()`），`SleepSofa : Bed, Sofa`：

- → `SleepSofa` 里有**两份** `Furniture::weight` 副本，`weight` 访问产生歧义。
- 解决：**虚继承**

```cpp
class B : virtual public A;     // virtual public 与 public virtual 等价
class C : public virtual A;
class D : B, C;                 // 虚继承后 A 的成员在 D 中只保留一份
```

**基类声明次序决定两件事**：

1. 对基类构造函数/析构函数的**调用次序**（先上层基类，同层按声明顺序；析构相反）；
2. 对基类数据成员的**存储安排**。

**名冲突**：`<基类名>::<基类成员名>` 限定（如 `B::element`）。

**虚基类构造两条（必考）**：

1. 虚基类的构造函数**由最新派生出的类（most derived class）的构造函数调用**；
2. 虚基类的构造函数**优先于非虚基类**的构造函数执行。

- 考点：给出多继承类图——哪些成员访问歧义；虚继承后 A 的构造由谁调用、调几次；构造/析构输出顺序。

---

## 5. 易混点速查与自测题

### 5.1 一句话易混点

- **引用绑定**：`T&`→只左值；`const T&`→左值/右值都行；`T&&`→只右值。
- **拷贝 vs 移动**：源是左值/`const&` → 拷贝；源是右值/临时/`std::move(x)` → 移动。
- **默认构造被抑制**：一旦自定义任何构造函数，默认构造不再隐式提供。
- **`A a();`** 是函数声明；`A a;` / `A a{};` 才是对象。
- **初始化表**：按成员**声明顺序**执行，不是书写顺序。
- **`p->f()` 调谁**：f 是虚 → 看实际对象；f 非虚 → 看指针静态类型；缺省参数永远看静态类型。
- **虚函数 5 条限制**：成员函数才可虚 / static 不行 / inline 不行 / 构造不行 / 析构可以（且应）虚。
- **构造顺序**：基类 → 成员对象 → 派生类构造体；析构相反。
- **构造期虚调用**：调到当前构造层（基类）的版本。
- **多继承**：虚基类构造由最派生类调、先于非虚基类。
- **`delete` vs `delete[]`**：数组必须 `delete[]`（[] 不能省）。
- **const 成员函数**：能改 mutable 成员 / 通过指针、引用间接访问的数据；`this` 类型是 `const A* const`。
- **静态成员函数**：没有 this，只能访问静态成员。

### 5.2 自测题（答案在后）

**Q1.** 写出输出：

```cpp
class A {
public:
    A() { cout << "A()"; }
    A(int) { cout << "A(int)"; }
};
class B : public A {
    A m;
public:
    B() { cout << "B()"; }
    B(int i) : m(i) { cout << "B(int)"; }
};
B b(1);
```

**Q2.** 写出调用序列：

```cpp
class A {
public:
    A() { f(); }
    virtual void f() { cout << "A::f "; }
    void g() { cout << "A::g "; }
    void h() { f(); g(); }
};
class B : public A {
public:
    void f() { cout << "B::f "; }
    void g() { cout << "B::g "; }
};
B b;  A *p = &b;
p->f();
p->g();
p->h();
```

**Q3.** 写出输出：

```cpp
struct A { virtual void f(int x = 0) { cout << x; } };
struct B : A { void f(int x = 1) override { cout << x; } };
A *p = new B;
p->f();
```

**Q4.** 找出下列每行是否编译通过（`struct B` 中 `virtual void f1(int) const; virtual void f2(); void f3(); virtual void f5(int) final;`）：

```cpp
struct D : B {
    void f1(int) const override;   // ?
    void f2(int) override;         // ?
    void f3() override;            // ?
    void f4() override;            // ?
    void f5(int);                  // ?
};
```

**Q5.** 下面的类初始化顺序是什么？`z` 绑定到 `x` 时 `x` 的值是多少？`x` 最终是多少？

```cpp
class A {
    int x;
    const int y;
    int& z;
public:
    A() : y(1), z(x), x(0) { x = 100; }
};
```

**Q6.** 这段代码输出什么？为什么？

```cpp
struct B { ~B() { cout << "~B"; } };
struct D : B { ~D() { cout << "~D"; } };
B *p = new D;
delete p;
```

**Q7.** `class Base { protected: int v; }; class Derived : public Base { ... };` 在 `Derived` 的成员函数里 `v = 1;`（访问 this 的 v）可以吗？在全局函数 `void f(Base& b) { b.v = 1; }` 可以吗？如果该函数在 Base 里被声明为 `friend` 呢？

**Q8.** 多继承 `class A {}; class B : virtual public A {}; class C : public virtual A {}; class D : public B, public C {};` 构造 `D d;` 时，A 的构造函数被调用几次？由哪个类的构造函数调用？A 的构造相对于 B、C 的构造先还是后？

---

**答案**

- **A1**：`A()A(int)B(int)` —— 顺序：基类 `A()` → 成员 `m(i)` 调 `A(int)` → 派生类构造体 `B(int)`。
- **A2**：程序总输出 `A::f B::f A::g B::f A::g ` —— `B b;` 构造期 `A::A()` 里先调了一次 **A::f**（构造期虚调用调基类版本）；`p->f()` → B::f（虚绑定）；`p->g()` → A::g（非虚静态绑定）；`p->h()` → A::h，`h` 内 `f()` 是虚调用 → B::f、`g()` 非虚 → A::g。
- **A3**：输出 `0` —— 调 B::f，但缺省参数按静态类型 A::f 静态绑定为 0。
- **A4**：`f1` ✅；`f2(int)` ❌ B 没有该签名；`f3` ❌ 不是虚函数；`f4` ❌ B 没有 f4；`f5` ❌ B 已 final。
- **A5**：按声明顺序 x → y → z：`x(0)`、`y(1)`、`z(x)`（此时 `x` 已初始化为 **0**，z 绑定到 x）；构造体再令 `x = 100`，最终 **x=100**（z 是 x 的引用，随之看到 100）。
- **A6**：输出 `~B` 且仅此 —— `~B` 非虚，`delete p` 静态绑定只调 `~B`；`D` 的析构不执行（若 D 持有资源则泄漏；标准上属未定义行为）。若 `virtual ~B()` 则应输出 `~D~B`。
- **A7**：成员函数内 `v = 1;` ✅（通过派生类 this 访问其基类子对象）；全局 `f(Base& b)` 中 ❌；即使把 `f` 声明为 Base 的 friend 仍 ❌（友元不能绕过"只能通过派生类对象访问 protected 成员"的规则，课件 Sneaky/clobber 例）。
- **A8**：A 被调用 **1 次**；由**最派生类 D** 的构造函数调用；A 的构造**先于**非虚基类 B、C 的构造执行。

---

*整理自：`5-OO.txt`（17 页）、`C__第11周.txt`（17 页）、`C__第13周.txt`（28 页）、`第14周课件_(1).txt`（22 页）。*
