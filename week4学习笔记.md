# 《R语言实战》第5章：高级数据管理学习笔记



## 0. 本章学习目标

学完本章后，应该能做到：

1. 用数学、统计、概率函数完成基本数值处理。
2. 用字符处理函数拆分、替换、匹配和拼接字符串。
3. 用 `apply()`、`sapply()` 等函数把同一个函数批量应用到行、列或列表元素上。
4. 用 `if`、`ifelse()`、`switch()`、`for`、`while` 控制程序执行逻辑。
5. 编写简单的用户自定义函数，并能理解函数参数、返回值和默认值。
6. 使用 `t()`、`gather()`、`spread()`、`aggregate()`、`dplyr` 完成数据转置、长宽转换和分组汇总。

我的理解：第5章是从“会写单行R命令”过渡到“能写一段完整数据处理流程”的关键章节。它不只是列函数，而是在训练一种数据清洗思维：**先统一尺度，再派生变量，再分类，再拆分字段，最后排序或汇总**。

---

## 1. 5.1 一个数据处理难题

书中给出学生成绩数据，任务是：

- 三科成绩量纲不同，不能直接相加；
- 需要把三科成绩合成为综合成绩；
- 需要根据综合成绩分配等级；
- 学生姓名在一个字段里，需要拆成名和姓；
- 最后按姓和名排序。

后面第5.2节会逐步给出解决这个问题所需的函数工具。

---

## 2. 5.2 数值处理函数和字符处理函数

### 2.1 5.2.1 数学函数

常用数学函数可以直接作用于标量，也可以作用于向量、矩阵或数据框中的数值列。

#### 书中出现的数学函数与示例代码

```r
abs(-4)

sqrt(25)
25^(0.5)

ceiling(3.475)
floor(3.475)

trunc(5.99)

round(3.475, digits = 2)

signif(3.475, digits = 2)

cos(2)
acos(-0.416)

sinh(2)
asinh(3.627)

log(10)
log10(10)
exp(2.3026)

sqrt(c(4, 16, 25))
```

#### 我的理解

- `sqrt(x)` 是平方根，`x^(0.5)` 也可以表示平方根。
- `ceiling()` 是向上取整，`floor()` 是向下取整，`trunc()` 是向0方向截断。
- `round()` 是按小数位数四舍五入，`signif()` 是保留有效数字。
- `log()` 默认是自然对数，`log10()` 是常用对数。
- R函数通常是向量化的，比如 `sqrt(c(4,16,25))` 会对向量的每个元素分别开方。

#### 易犯错误

1. **混淆 `round()` 和 `signif()`**  
   `round(3.475, 2)` 是保留2位小数；`signif(3.475, 2)` 是保留2位有效数字。

2. **误以为 `trunc()` 等于 `floor()`**  
   对正数二者常常结果相同，但对负数不同。例如 `trunc(-3.8)` 得到 `-3`，而 `floor(-3.8)` 得到 `-4`。

3. **忽略浮点数误差**  
   某些小数在计算机中不能精确表示，因此极个别 `round()` 结果可能与手算直觉不同。

---

### 2.2 5.2.2 统计函数

统计函数用于计算均值、中位数、标准差、方差、分位数、极差等。

#### 书中出现的统计函数与示例代码

```r
y <- mean(x)

z <- mean(x, trim = 0.05, na.rm = TRUE)

mean(c(1, 2, 3, 4))

median(c(1, 2, 3, 4))

sd(c(1, 2, 3, 4))

var(c(1, 2, 3, 4))

mad(c(1, 2, 3, 4))

# 求x的30%和84%分位点
y <- quantile(x, c(.3, .84))

x <- c(1, 2, 3, 4)
range(x)
diff(range(x))

sum(c(1, 2, 3, 4))

x <- c(1, 5, 23, 29)
diff(x)

min(c(1, 2, 3, 4))
max(c(1, 2, 3, 4))

scale(x, center = TRUE, scale = TRUE)
```

#### 代码清单5-1：均值和标准差的计算

```r
x <- c(1, 2, 3, 4, 5, 6, 7, 8)

mean(x)
# [1] 4.5

sd(x)
# [1] 2.449490

n <- length(x)
meanx <- sum(x) / n
css <- sum((x - meanx)^2)
sdx <- sqrt(css / (n - 1))

meanx
# [1] 4.5

sdx
# [1] 2.449490
```

#### 数据标准化相关代码

```r
newdata <- scale(mydata)

newdata <- scale(mydata) * SD + M

newdata <- transform(mydata, myvar = scale(myvar) * 10 + 50)
```

#### 我的理解

均值和标准差的“快捷方式”是 `mean()` 与 `sd()`；手动计算的意义在于理解标准差的公式：先算每个值与均值的差，再平方，再求和，最后除以 `n - 1` 并开方。

`scale()` 是本章非常重要的函数。它默认会把每列转化为均值为0、标准差为1的标准分数。对于不同量纲的数据，比如数学、科学和英语成绩，先标准化再求平均，才有可比性。

#### 易犯错误

1. **忘记缺失值参数 `na.rm = TRUE`**  
   只要向量中有 `NA`，很多统计函数默认会返回 `NA`。

2. **把总体标准差和样本标准差混淆**  
   R中的 `sd()` 使用的是样本标准差，分母是 `n - 1`。

3. **对非数值列使用 `scale()`**  
   `scale()` 只能处理数值型变量。如果数据框里有字符列，需要先选择数值列，例如 `roster[, 2:4]`。

4. **忘记 `scale()` 的返回结果是矩阵**  
   `scale()` 返回对象通常是矩阵，并带有 `scaled:center` 和 `scaled:scale` 属性。必要时可用 `as.data.frame()` 转回数据框。

---

### 2.3 5.2.3 概率函数

R中的概率函数通常有四种前缀：

| 前缀 | 含义 | 示例 |
|---|---|---|
| `d` | density，密度函数 | `dnorm()` |
| `p` | distribution function，分布函数 | `pnorm()` |
| `q` | quantile function，分位数函数 | `qnorm()` |
| `r` | random generation，随机数生成 | `rnorm()` |

#### 正态分布相关代码

```r
library(ggplot2)

x <- seq(from = -3, to = 3, by = 0.1)
y <- dnorm(x)
data <- data.frame(x = x, y = y)


ggplot(data, aes(x, y)) +
  geom_line() +
  labs(x = "Normal Deviate",
       y = "Density") +
  scale_x_continuous(
    breaks = seq(-3, 3, 1)
  )
```

```r
pnorm(1.96)
# 等于 0.975

qnorm(.9, mean = 500, sd = 100)
# 等于 628.16

rnorm(50, mean = 50, sd = 10)
```

#### 代码清单5-2：生成服从正态分布的伪随机数

```r
runif(5)
# [1] 0.8725344 0.3962501 0.6826534 0.3667821 0.9255909

runif(5)
# [1] 0.4273903 0.2641101 0.3550058 0.3233044 0.6584988

set.seed(1234)
runif(5)
# [1] 0.1137034 0.6222994 0.6092747 0.6233794 0.8609154

set.seed(1234)
runif(5)
# [1] 0.1137034 0.6222994 0.6092747 0.6233794 0.8609154
```

#### 生成多元正态数据的函数格式

```r
draw.d.variate.normal(n, nvar, mean, sigma)
```

#### 代码清单5-3：生成服从多元正态分布的数据

```r
install.packages("MultiRNG")
library(MultiRNG)
options(digits = 3)
set.seed(1234)

mean <- c(230.7, 146.7, 3.6)
sigma <- matrix(c(15360.8, 6721.2, -47.1,
                  6721.2, 4700.9, -16.5,
                  -47.1, -16.5, 0.3),
                nrow = 3, ncol = 3)

mydata <- draw.d.variate.normal(500, 3, mean, sigma)
mydata <- as.data.frame(mydata)
names(mydata) <- c("y", "x1", "x2")

dim(mydata)
# [1] 500 3

head(mydata, n = 10)
```

#### 我的理解

概率函数最重要的是前缀逻辑：

- `dxxx()`：给一个点，返回该点的密度；
- `pxxx()`：给一个值，返回小于等于该值的累计概率；
- `qxxx()`：给一个概率，返回对应的分位点；
- `rxxx()`：生成随机数。

掌握这个规律后，遇到其他分布也能举一反三，例如 `dbinom()`、`pbinom()`、`qbinom()`、`rbinom()`。

#### 易犯错误

1. **忘记设置随机数种子**  
   若不使用 `set.seed()`，每次生成的随机数不同，结果难以复现。

2. **把 `pnorm()` 和 `qnorm()` 用反**  
   `pnorm(1.96)` 问的是“1.96左侧概率是多少”；`qnorm(.975)` 问的是“左侧概率为0.975时的分位点是多少”。

3. **协方差矩阵不合法**  
   生成多元正态数据时，`sigma` 必须是合法的方差-协方差矩阵，通常需要对称且正定。

4. **包兼容性问题**  
   `MultiRNG` 在新版本R环境中可能不容易安装。实际项目中也常用 `MASS::mvrnorm()` 生成多元正态数据，但书中代码应按原样理解。

---

### 2.4 5.2.4 字符处理函数

字符处理函数用于计算字符长度、截取字符串、查找匹配、替换、分割、拼接和大小写转换。

#### 书中出现的字符处理函数与示例代码

```r
x <- c("ab", "cde", "fghij")
length(x)
# 返回值为 3

nchar(x[3])
# 返回值为 5
```

```r
x <- "abcdef"
substr(x, 2, 4)
# 返回值为 "bcd"

substr(x, 2, 4) <- "22222"
x
# 返回值为 "a222ef"
```

```r
grep("A", c("b", "A", "ac", "Aw"), fixed = TRUE)
# 返回值为 c(2, 4)
```

```r
sub("\\s", ".", "Hello There")
# 返回值为 "Hello.There"
```

```r
y <- strsplit("abc", "")
# 返回一个含有1个成分、3个元素的列表，内容为 "a" "b" "c"

unlist(y)[2]
# 返回 "b"

sapply(y, "[", 2)
# 返回 "b"
```

```r
paste("x", 1:3, sep = "")
# 返回值为 c("x1", "x2", "x3")

paste("x", 1:3, sep = "M")
# 返回值为 c("xM1", "xM2", "xM3")

paste("Today is", date())
```

```r
toupper("abc")
# 返回值为 "ABC"

tolower("ABC")
# 返回值为 "abc"
```

#### 正则表达式示例

```r
^[hc]?at
```

这个模式可以匹配 `hat`、`cat` 和 `at`，但不会匹配 `bat`。

#### 我的理解

字符处理是数据清洗中非常常见的一步。现实数据经常会把多个信息塞在一个字段里，例如“John Davis”同时包含名和姓。这时要用 `strsplit()` 拆开，再用 `sapply()` 提取列表中的元素。

#### 易犯错误

1. **混淆 `length()` 和 `nchar()`**  
   `length(x)` 返回向量元素个数；`nchar()` 返回字符串里字符的数量。

2. **忘记正则表达式需要转义**  
   在R字符串中写反斜杠要写成 `\\`，例如空白字符正则写作 `"\\s"`。

3. **误用 `fixed`**  
   `fixed = TRUE` 表示按普通文本匹配；`fixed = FALSE` 表示把模式当正则表达式。

4. **`strsplit()` 返回的是列表**  
   不能直接当普通向量使用，通常要配合 `unlist()` 或 `sapply()`。

---

### 2.5 5.2.5 其他实用函数

#### 书中出现的其他函数与示例代码

```r
x <- c(2, 5, 6, 9)
length(x)
# 返回值为 4
```

```r
indices <- seq(1, 10, 2)
indices
# 值为 c(1, 3, 5, 7, 9)
```

```r
y <- rep(1:3, 2)
y
# 值为 c(1, 2, 3, 1, 2, 3)
```

```r
cut(x, n)
```

```r
name <- c("Jane")
cat("Hello", name, "\n")
```

#### `cat()` 转义字符示例

```r
name <- "Bob"
cat("Hello", name, "\b.\n", "Isn't R", "\t", "GREAT?\n")
```

可能输出：

```text
Hello Bob.
 Isn't R       GREAT?
```

#### 我的理解

- `seq()` 用来生成规则序列。
- `rep()` 用来重复元素。
- `cut()` 常用于把连续变量离散化为分类变量。
- `cat()` 常用于控制台输出，尤其适合拼接文字和变量。

#### 易犯错误

1. **`cat()` 不会自动换行**  
   如果需要换行，必须显式写 `"\n"`。

2. **`cat()` 和 `print()` 用途不同**  
   `print()` 更适合打印对象结构；`cat()` 更适合生成可读文本。

3. **`cut()` 的区间边界需要确认**  
   使用 `cut()` 后要检查区间是否符合研究设定，尤其要注意是否包含最小值、最大值以及左右开闭区间。

---

### 2.6 5.2.6 将函数应用于矩阵和数据框

#### 代码清单5-4：将函数应用于数据对象

```r
a <- 5
sqrt(a)
# [1] 2.236068

b <- c(1.243, 5.654, 2.99)
round(b)
# [1] 1 6 3

c <- matrix(runif(12), nrow = 3)
c

log(c)

mean(c)
```

#### `apply()` 的基本格式

```r
apply(x, MARGIN, FUN, ...)
```

含义：

- `x`：数据对象，通常是矩阵、数组或数据框的数值部分；
- `MARGIN = 1`：按行计算；
- `MARGIN = 2`：按列计算；
- `FUN`：要应用的函数；
- `...`：传给函数的其他参数。

#### 代码清单5-5：将一个函数应用到矩阵的所有行或列

```r
mydata <- matrix(rnorm(30), nrow = 6)
mydata

apply(mydata, 1, mean)

apply(mydata, 2, mean)

apply(mydata, 2, mean, trim = 0.2)
```

#### 我的理解

`apply()` 可以避免手写循环。对于矩阵或数值型数据框，`apply(mydata, 1, mean)` 是“对每一行求均值”，`apply(mydata, 2, mean)` 是“对每一列求均值”。

#### 易犯错误

1. **弄反 `MARGIN`**  
   `1` 表示行，`2` 表示列。

2. **对混合型数据框直接 `apply()`**  
   如果数据框同时有字符列和数值列，`apply()` 会先把数据框转换成矩阵，可能把数值列也转成字符。

3. **把 `c` 当变量名**  
   书中用了 `c <- matrix(...)`。这虽然能运行，但会遮蔽R中常用的 `c()` 函数名。实际写代码时不建议用 `c`、`data`、`mean` 这类常用函数名当变量名。

---

### 2.7 5.2.7 数据处理难题的一套解决方案

#### 代码清单5-6：示例的一种解决方案

```r
options(digits = 2)

Student <- c("John Davis", "Angela Williams", "Bullwinkle Moose",
             "David Jones", "Janice Markhammer", "Cheryl Cushing",
             "Reuven Ytzrhak", "Greg Knox", "Joel England",
             "Mary Rayburn")

Math <- c(502, 600, 412, 358, 495, 512, 410, 625, 573, 522)
Science <- c(95, 99, 80, 82, 75, 85, 80, 95, 89, 86)
English <- c(25, 22, 18, 15, 20, 28, 15, 30, 27, 18)

roster <- data.frame(Student, Math, Science, English,
                     stringsAsFactors = FALSE)

z <- scale(roster[, 2:4])
score <- apply(z, 1, mean)
roster <- cbind(roster, score)

y <- quantile(score, c(.8, .6, .4, .2))
roster$grade <- NA
roster$grade[score >= y[1]] <- "A"
roster$grade[score < y[1] & score >= y[2]] <- "B"
roster$grade[score < y[2] & score >= y[3]] <- "C"
roster$grade[score < y[3] & score >= y[4]] <- "D"
roster$grade[score < y[4]] <- "F"

name <- strsplit((roster$Student), " ")
Lastname <- sapply(name, "[", 2)
Firstname <- sapply(name, "[", 1)
roster <- cbind(Firstname, Lastname, roster[, -1])

roster <- roster[order(Lastname, Firstname), ]

roster
```

#### 拆解理解

这段代码完成了一个完整的数据处理流程：

1. `options(digits = 2)`：控制输出数字位数。
2. 构造学生姓名和三科成绩向量。
3. 用 `data.frame()` 合成数据框。
4. 用 `scale()` 对三科成绩标准化。
5. 用 `apply(z, 1, mean)` 对每个学生求综合标准分。
6. 用 `quantile()` 得到分级阈值。
7. 用逻辑索引生成等级变量。
8. 用 `strsplit()` 按空格拆分姓名。
9. 用 `sapply()` 提取名和姓。
10. 用 `order()` 按姓和名排序。

#### 书中分步展示的相关代码

```r
options(digits = 2)
roster
```

```r
z <- scale(roster[, 2:4])
z
```

```r
score <- apply(z, 1, mean)
roster <- cbind(roster, score)
roster
```

```r
y <- quantile(roster$score, c(.8, .6, .4, .2))
y
```

```r
roster$grade <- NA
roster$grade[score >= y[1]] <- "A"
roster$grade[score < y[1] & score >= y[2]] <- "B"
roster$grade[score < y[2] & score >= y[3]] <- "C"
roster$grade[score < y[3] & score >= y[4]] <- "D"
roster$grade[score < y[4]] <- "F"
roster
```

```r
name <- strsplit((roster$Student), " ")
name
```

```r
Firstname <- sapply(name, "[", 1)
Lastname <- sapply(name, "[", 2)
roster <- cbind(Firstname, Lastname, roster[, -1])
roster
```

```r
roster[order(Lastname, Firstname), ]
```

#### 我的思考

这个例子很典型：很多数据分析任务不是“直接跑模型”，而是先把数据清理成能分析的样子。这个流程中最值得学习的是：

- **标准化**：解决不同量纲不可直接比较的问题；
- **分位数分级**：把连续综合得分转成等级；
- **字符串拆分**：把一个字段中的复合信息拆成多个字段；
- **排序**：让结果更容易阅读。

#### 易犯错误

1. **忘记指定 `stringsAsFactors = FALSE`**  
   在较早版本R中，字符列可能会自动转成因子。新版R默认行为已有变化，但为了兼容书中环境，写出来更稳妥。

2. **标准化前选错列**  
   `roster[, 2:4]` 是三科成绩。如果把姓名列也选进去，`scale()` 会报错。

3. **逻辑条件边界写错**  
   分级时要保证每个区间互斥且覆盖所有学生，否则可能出现 `NA` 等级或重复覆盖。

4. **姓名中不止一个空格或存在中间名**  
   `strsplit(Student, " ")` 假设姓名恰好由两个部分组成。真实数据里可能有中间名、多个空格、复姓或缺失。

---

## 3. 5.3 控制流

控制流用于决定代码是否重复执行、是否按条件执行。

### 3.1 5.3.1 重复和循环

#### `for` 结构

```r
for (var in seq) statement
```

书中示例：

```r
for (i in 1:10) print("Hello")
```

#### `while` 结构

```r
while (cond) statement
```

书中示例：

```r
i <- 10
while (i > 0) {print("Hello"); i <- i - 1}
```

循环条件更新语句：

```r
i <- i - 1
```

#### 我的理解

循环结构适合执行重复任务，但R中很多运算已经向量化，或者可以用 `apply()` 家族函数完成，因此不一定每次都要写循环。

#### 易犯错误

1. **`while` 循环忘记更新条件变量**  
   如果没有 `i <- i - 1`，循环可能永远不会停止。

2. **在大数据上滥用循环**  
   R中的循环可读性强，但在大量数据处理中可能不如向量化函数或 `apply()` 高效。

3. **循环体多行时忘记花括号**  
   多条语句要写在 `{}` 中，否则可能只有第一条语句属于循环体。

---

### 3.2 5.3.2 条件执行

#### `if-else` 结构

```r
if (cond) statement
if (cond) statement1 else statement2
```

书中示例：

```r
if (is.character(grade)) grade <- as.factor(grade)

if (!is.factor(grade)) grade <- as.factor(grade) else print("Grade already is a factor")
```

#### `ifelse()` 结构

```r
ifelse(cond, statement1, statement2)
```

书中示例：

```r
ifelse(score > 0.5, print("Passed"), print("Failed"))

outcome <- ifelse(score > 0.5, "Passed", "Failed")
```

#### `switch()` 结构

```r
switch(expr, ...)
```

#### 代码清单5-7：一个 `switch` 示例

```r
feelings <- c("sad", "afraid")

for (i in feelings)
  print(
    switch(i,
           happy  = "I am glad you are happy",
           afraid = "There is nothing to fear",
           sad    = "Cheer up",
           angry  = "Calm down now"
    )
  )
```

输出为：

```text
[1] "Cheer up"
[1] "There is nothing to fear"
```

#### 我的理解

- `if` 适合单个条件判断。
- `ifelse()` 适合向量化条件判断，例如给每个学生都生成通过/不通过标签。
- `switch()` 适合多个候选值的分支选择，比如根据用户输入选择不同输出格式。

#### 易犯错误

1. **`if` 的条件长度必须为1**  
   如果 `cond` 是一个向量，应该用 `ifelse()`。

2. **`ifelse()` 会返回向量，不适合复杂代码块**  
   如果每个分支都要执行多行代码，用 `if` / `else` 更清晰。

3. **`switch()` 没有匹配项时可能返回 `NULL`**  
   最好设置默认分支。

---

## 4. 5.4 用户自定义函数

### 4.1 函数基本结构

```r
myfunction <- function(arg1, arg2, ... ) {
  statements
  return(object)
}
```

### 4.2 代码清单5-8：`mystats()` 描述性统计函数

```r
mystats <- function(x, parametric = TRUE, print = FALSE) {
  if (parametric) {
    center <- mean(x); spread <- sd(x)
  } else {
    center <- median(x); spread <- mad(x)
  }

  if (print & parametric) {
    cat("Mean=", center, "\n", "SD=", spread, "\n")
  } else if (print & !parametric) {
    cat("Median=", center, "\n", "MAD=", spread, "\n")
  }

  result <- list(center = center, spread = spread)
  return(result)
}
```

书中用于测试函数的数据：

```r
set.seed(1234)
x <- rnorm(500)
```

调用函数：

```r
y <- mystats(x)
```

```r
y <- mystats(x, parametric = FALSE, print = TRUE)
```

可能输出：

```text
Median= -0.0207
MAD= 1
```

### 4.3 使用 `switch()` 的日期格式函数

```r
mydate <- function(type = "long") {
  switch(type,
         long  = format(Sys.time(), "%A %B %d %Y"),
         short = format(Sys.time(), "%m-%d-%y"),
         cat(type, "is not a recognized type\n")
  )
}
```

实际使用：

```r
mydate("long")
# [1] "Saturday July 24 2021"

mydate("short")
# [1] "07-24-21"

mydate()
# [1] "Saturday July 24 2021"

mydate("medium")
# medium is not a recognized type
```

#### 我的理解

自定义函数的价值是把重复代码封装起来。比如 `mystats()` 同时支持参数统计和非参数统计，还可以选择是否打印结果。这比每次手写 `mean()`、`sd()`、`median()`、`mad()` 更可维护。

#### 易犯错误

1. **忘记 `return()` 或返回对象不清楚**  
   R函数会默认返回最后一个表达式，但初学时建议显式写 `return()`。

2. **参数名与函数名冲突**  
   书中参数名 `print` 会遮蔽基础函数 `print()`，虽然这里可以运行，但实际编程中可改成 `show = FALSE`。

3. **`&` 和 `&&` 的区别**  
   `&` 是向量化逻辑与，`&&` 只判断第一个元素。用于 `if` 的单个逻辑条件时，`&&` 通常更安全。

4. **时间输出会随系统日期变化**  
   `Sys.time()` 输出与运行时的系统时间有关，所以不会永远等于书中的日期。

---

## 5. 5.5 数据重塑

数据重塑是改变数据的组织结构，包括转置、宽表转长表、长表转宽表。

### 5.1 5.5.1 转置

#### 代码清单5-9：数据集的转置

```r
cars <- mtcars[1:5, 1:4]
cars

t(cars)
```

#### 我的理解

`t()` 会交换行和列。对矩阵来说很自然；对数据框来说，R会先把数据框转为矩阵。如果数据框里含有字符列，整个结果可能被转成字符矩阵。

#### 易犯错误

1. **转置后类型变化**  
   数据框中如果混有数值和字符，转置后可能全部变成字符。

2. **把转置当作长宽转换**  
   `t()` 是简单行列互换，不等于 tidy data 意义上的宽表/长表转换。

---

### 5.2 5.5.2 宽表转长表、长表转宽表

#### 代码清单5-10：将宽表格式的数据框转换为长表格式

```r
library(tidyr)

data_wide <- data.frame(ID = c("FR", "BE", "GER"),
                        Country = c("France", "Belgium", "Germany"),
                        LExp1990 = c(77.0, 76.1, 75.3),
                        LExp2000 = c(79.2, 77.8, 78.2),
                        LExp2010 = c(81.8, 80.3, 80.5))

data_wide


data_long <- gather(data_wide, key = "Variable", value = "Life_Exp",
                    c(LExp1990, LExp2000, LExp2010))

data_long
```

一般形式：

```r
longdata <- gather(widedata, key, value, variableslist)
```

其中：

- `widedata`：要转换的宽表；
- `key`：新生成的键变量名；
- `value`：新生成的值变量名；
- `variableslist`：需要堆叠为长表的变量列表。

#### 代码清单5-11：将长表格式的数据框转换为宽表格式

```r
widedata <- spread(longdata, key, value)
```

```r
data_wide <- spread(data_long, key = Variable, value = Life_Exp)

data_wide
```

#### 我的理解

- 宽表：每个时间点或指标是一列，适合人工阅读。
- 长表：一行代表一个观测单位在一个变量/时间点上的值，适合 `ggplot2`、分组汇总和建模。

本章使用的是 `gather()` 和 `spread()`。它们是较早版本 `tidyr` 中的函数。新版 `tidyr` 更推荐：

```r
library(tidyr)

# 现代写法：宽表转长表
data_long_new <- pivot_longer(data_wide,
                              cols = c(LExp1990, LExp2000, LExp2010),
                              names_to = "Variable",
                              values_to = "Life_Exp")

# 现代写法：长表转宽表
data_wide_new <- pivot_wider(data_long_new,
                             names_from = Variable,
                             values_from = Life_Exp)
```

#### 易犯错误

1. **`key` 和 `value` 理解反了**  
   `key` 存放原来的列名，`value` 存放原来单元格里的数值。

2. **新版tidyr中 `gather()` / `spread()` 被新函数替代**  
   如果运行时看到生命周期提示，不一定是代码错了，而是推荐改用 `pivot_longer()` / `pivot_wider()`。

3. **长表转宽表时键不唯一**  
   如果同一ID和同一变量有多条记录，`spread()` / `pivot_wider()` 可能报错或产生列表列，需要先汇总或去重。

---

## 6. 5.6 数据汇总

数据汇总是把数据按组折叠为统计量，例如按气缸数和挡位数分组，计算均值。

### 6.1 代码清单5-12：使用函数 `aggregate()` 汇总数据

```r
options(digits = 3)

aggdata <- aggregate(mtcars,
                     by = list(mtcars$cyl, mtcars$gear),
                     FUN = mean,
                     na.rm = TRUE)

aggdata
```

### 6.2 代码清单5-13：改进后的使用 `aggregate()` 汇总数据的代码

```r
aggdata <- aggregate(mtcars[-c(2, 10)],
                     by = list(Cylinders = mtcars$cyl,
                               Gears = mtcars$gear),
                     FUN = mean,
                     na.rm = TRUE)

aggdata
```

### 6.3 代码清单5-14：使用 `dplyr` 包汇总数据

```r
mtcars %>%
  group_by(cyl, gear) %>%
  summarise_all(list(mean), na.rm = TRUE)
```

新版 `dplyr` 更推荐写作：

```r
library(dplyr)

mtcars %>%
  group_by(cyl, gear) %>%
  summarise(across(everything(), mean, na.rm = TRUE), .groups = "drop")
```

#### 我的理解

`aggregate()` 是基础R的分组汇总工具；`dplyr` 的 `group_by()` + `summarise()` 更符合“管道式”数据处理习惯，代码更接近自然语言：先分组，再汇总。

#### 易犯错误

1. **分组变量也被参与求均值**  
   原始 `aggregate(mtcars, by = list(mtcars$cyl, mtcars$gear), ...)` 会让结果里出现 `Group.1`、`Group.2`，而且原数据中的 `cyl`、`gear` 也还在。改进代码用 `mtcars[-c(2, 10)]` 删除原来的分组列。

2. **`summarise_all()` 在新版dplyr中不再推荐**  
   现在更推荐 `summarise(across(...))`。

3. **忘记加载包**  
   `%>%`、`group_by()`、`summarise_all()` 来自 `dplyr`，需要先运行 `library(dplyr)`。

---

## 7. 本章重点总结

1. **函数是R数据处理的基础单位**：数学、统计、概率、字符函数都可以作用于向量。
2. **标准化是解决量纲不可比的重要方法**：尤其适用于多指标综合评分。
3. **字符串处理在真实数据中非常重要**：拆分姓名、提取编码、替换符号都离不开字符函数。
4. **`apply()` 家族函数能减少显式循环**：按行、按列、按列表元素批量处理数据。
5. **控制流让代码具备逻辑判断能力**：但在R中应优先考虑向量化函数。
6. **自定义函数提高复用性**：把重复操作封装成函数，代码更清晰。
7. **数据重塑和汇总是建模前常见步骤**：宽表、长表、分组统计是数据分析的基本功。

---

## 8. 练习题

### 练习1：数学函数

创建向量：

```r
x <- c(-3.8, -2.1, 0, 2.1, 3.8)
```

请分别计算：

1. 绝对值；
2. 向上取整；
3. 向下取整；
4. 向0截断；
5. 每个元素的平方。

参考代码：

```r
abs(x)
ceiling(x)
floor(x)
trunc(x)
x^2
```

---

### 练习2：统计函数与缺失值

创建向量：

```r
score <- c(78, 85, 92, NA, 66, 73, 88)
```

请计算均值、中位数、标准差、最大值和最小值，并正确处理缺失值。

参考代码：

```r
mean(score, na.rm = TRUE)
median(score, na.rm = TRUE)
sd(score, na.rm = TRUE)
max(score, na.rm = TRUE)
min(score, na.rm = TRUE)
```

---

### 练习3：标准化

有三个学生的数学、英语、科学成绩：

```r
score_df <- data.frame(
  math = c(90, 70, 80),
  english = c(60, 95, 75),
  science = c(88, 76, 91)
)
```

请对三科成绩进行标准化，并计算每个学生的综合标准分。

参考代码：

```r
z <- scale(score_df)
final_score <- apply(z, 1, mean)
final_score
```

---

### 练习4：概率函数

已知某考试成绩服从均值为500、标准差为100的正态分布，请计算：

1. 成绩低于650的概率；
2. 前10%对应的分数线；
3. 随机生成20个成绩。

参考代码：

```r
pnorm(650, mean = 500, sd = 100)
qnorm(.9, mean = 500, sd = 100)
rnorm(20, mean = 500, sd = 100)
```

---

### 练习5：随机数复现

请用 `set.seed(2024)` 生成5个0到1之间的均匀随机数。再次设置同一个种子并生成5个随机数，观察两次结果是否相同。

参考代码：

```r
set.seed(2024)
runif(5)

set.seed(2024)
runif(5)
```

---

### 练习6：字符拆分

创建姓名向量：

```r
names <- c("Li Ming", "Wang Fang", "Zhang Wei")
```

请拆分出姓和名。

参考代码：

```r
parts <- strsplit(names, " ")
lastname <- sapply(parts, "[", 1)
firstname <- sapply(parts, "[", 2)

data.frame(lastname, firstname)
```

---

### 练习7：字符替换和匹配

创建向量：

```r
text <- c("A001", "B002", "A003", "C004")
```

请找出以 `A` 开头的元素位置，并把所有 `A` 替换为 `GroupA-`。

参考代码：

```r
grep("^A", text)
sub("^A", "GroupA-", text)
```

---

### 练习8：`apply()`

创建矩阵：

```r
m <- matrix(1:12, nrow = 3)
```

请分别计算每一行的均值和每一列的总和。

参考代码：

```r
apply(m, 1, mean)
apply(m, 2, sum)
```

---

### 练习9：条件判断

创建成绩向量：

```r
score <- c(0.8, 0.4, 0.6, 0.3)
```

请用 `ifelse()` 判断是否通过，得分大于0.5为 `Passed`，否则为 `Failed`。

参考代码：

```r
ifelse(score > 0.5, "Passed", "Failed")
```

---

### 练习10：自定义函数

请编写函数 `range_stat()`，输入一个数值向量，返回最小值、最大值和极差。

参考代码：

```r
range_stat <- function(x, na.rm = TRUE) {
  min_value <- min(x, na.rm = na.rm)
  max_value <- max(x, na.rm = na.rm)
  range_value <- max_value - min_value
  result <- list(min = min_value,
                 max = max_value,
                 range = range_value)
  return(result)
}

range_stat(c(1, 5, 8, NA, 3))
```

---

### 练习11：宽表转长表

创建数据：

```r
wide <- data.frame(
  id = c(1, 2),
  score_2020 = c(80, 75),
  score_2021 = c(85, 78)
)
```

请将其转换为长表。

参考代码，旧版tidyr写法：

```r
library(tidyr)

gather(wide, key = "year", value = "score", c(score_2020, score_2021))
```

新版tidyr写法：

```r
library(tidyr)

pivot_longer(wide,
             cols = c(score_2020, score_2021),
             names_to = "year",
             values_to = "score")
```

---

### 练习12：分组汇总

使用 `mtcars` 数据集，按 `cyl` 分组，计算 `mpg` 的均值。

基础R写法：

```r
aggregate(mpg ~ cyl, data = mtcars, FUN = mean)
```

`dplyr` 写法：

```r
library(dplyr)

mtcars %>%
  group_by(cyl) %>%
  summarise(mean_mpg = mean(mpg), .groups = "drop")
```

---

## 9. 自测清单

学习完本章后，可以用下面的问题检查自己：

- 我能解释 `mean(x, trim = 0.05, na.rm = TRUE)` 的含义吗？
- 我能说清楚 `pnorm()` 和 `qnorm()` 的区别吗？
- 我能解释 `scale()` 为什么适合处理不同量纲的成绩吗？
- 我知道 `length()` 和 `nchar()` 的区别吗？
- 我知道 `apply(x, 1, FUN)` 和 `apply(x, 2, FUN)` 分别代表什么吗？
- 我能独立写出一个带默认参数的自定义函数吗？
- 我能判断什么时候用宽表，什么时候用长表吗？
- 我能用 `aggregate()` 或 `dplyr` 完成分组汇总吗？

---

