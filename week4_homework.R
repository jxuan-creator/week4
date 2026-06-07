############################################################
# 《R语言实战》第3版 第四章：图形初阶（ggplot2）代码练习题

# ==========================================================
# 准备代码：安装并加载需要的包
# ==========================================================

pkgs <- c("ggplot2", "scales", "carData", "mosaicData")
for (pkg in pkgs) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
}

library(ggplot2)
library(scales)

# 载入 CPS85 数据集：优先尝试 carData，若失败则使用 mosaicData
load_CPS85 <- function() {
  if (requireNamespace("carData", quietly = TRUE)) {
    suppressWarnings(data("CPS85", package = "carData", envir = environment()))
    if (exists("CPS85", inherits = FALSE)) {
      message("已从 carData 包载入 CPS85 数据集。")
      return(get("CPS85", inherits = FALSE))
    }
  }
  if (requireNamespace("mosaicData", quietly = TRUE)) {
    suppressWarnings(data("CPS85", package = "mosaicData", envir = environment()))
    if (exists("CPS85", inherits = FALSE)) {
      message("carData 包中未找到 CPS85，已改用 mosaicData 包中的 CPS85 数据集。")
      return(get("CPS85", inherits = FALSE))
    }
  }
  stop("未能载入 CPS85 数据集。请先运行：install.packages('mosaicData')")
}

CPS85 <- load_CPS85()

# 确保分组变量为因子，便于绘图和图例显示
CPS85$sex <- as.factor(CPS85$sex)
CPS85$sector <- as.factor(CPS85$sector)

# ==========================================================
# 一、基础散点图与 ggplot() / aes()
# ==========================================================

# 第 1 题：查看 CPS85 数据集的结构、前 6 行和变量摘要
str(CPS85)
head(CPS85, 6)
summary(CPS85[, c("wage", "exper", "sex", "sector")])

# 第 2 题：创建基础图形对象 p，只设置数据和映射，不添加图层
p <- ggplot(CPS85, aes(x = exper, y = wage))
print(p)  # 只创建坐标系统，没有 geom_point()，因此不会直接显示散点

# 第 3 题：添加 geom_point()，绘制 exper 与 wage 的散点图
p_point <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point()
print(p_point)

# 第 4 题：所有点固定设置为蓝色，颜色写在 aes() 外部
p4 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(color = "blue")
print(p4)

# 第 5 题：点的颜色根据 sex 分组，颜色映射写在 aes() 内部
p5 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point()
print(p5)

# 第 6 题：比较固定颜色和变量映射颜色的差异
# 代码 A：color = "blue" 写在 aes() 外部，表示所有点都固定为蓝色，不生成分组图例。
p6_A <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(color = "blue")
print(p6_A)

# 代码 B：color = sex 写在 aes() 内部，表示按照 sex 变量分组着色，并自动生成图例。
p6_B <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point()
print(p6_B)

# ==========================================================
# 二、geom_point() 参数练习
# ==========================================================

# 第 7 题：设置点透明度、大小和形状
p7 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(alpha = 0.5, size = 2, shape = 16)
print(p7)

# 第 8 题：颜色和形状都映射到 sex，透明度为 0.7
p8 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex, shape = sex)) +
  geom_point(alpha = 0.7)
print(p8)

# 第 9 题：颜色映射到 sector，并输出每个行业类别人数
p9 <- ggplot(CPS85, aes(x = exper, y = wage, color = sector)) +
  geom_point()
print(p9)
table(CPS85$sector)

# 第 10 题：颜色映射到 sex，大小映射到 age，透明度为 0.5
p10 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex, size = age)) +
  geom_point(alpha = 0.5)
print(p10)

# ==========================================================
# 三、添加拟合线 geom_smooth()
# ==========================================================

# 第 11 题：添加默认平滑曲线，保留默认置信区间
p11 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(alpha = 0.5) +
  geom_smooth()
print(p11)

# 第 12 题：添加线性回归拟合线，并保留置信区间
p12 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm")
print(p12)

# 第 13 题：去掉线性回归拟合线的置信区间
p13 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE)
print(p13)

# 第 14 题：按 sex 分组的散点图和线性拟合线
p14 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE)
print(p14)

# 第 15 题：color、shape、linetype 都映射到 sex
p15 <- ggplot(CPS85, aes(x = exper, y = wage,
                         color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE)
print(p15)

# ==========================================================
# 四、分组、颜色、形状和线型
# ==========================================================

# 第 16 题：在 ggplot() 的 aes() 中一次性设置多个映射
p16 <- ggplot(CPS85, aes(x = exper, y = wage,
                         color = sex, shape = sex, linetype = sex)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE)
print(p16)

# 第 17 题：使用 scale_color_manual() 自定义颜色
p17 <- p16 +
  scale_color_manual(values = c("indianred3", "cornflowerblue"))
print(p17)

# 第 18 题：使用 scale_shape_manual() 自定义形状
p18 <- p16 +
  scale_shape_manual(values = c(16, 17))
print(p18)

# 第 19 题：使用 scale_linetype_manual() 自定义线型
p19 <- p16 +
  scale_linetype_manual(values = c("solid", "dashed"))
print(p19)

# 第 20 题：合并颜色、形状和线型的自定义设置
p20 <- ggplot(CPS85, aes(x = exper, y = wage,
                         color = sex, shape = sex, linetype = sex)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  scale_shape_manual(values = c(16, 17)) +
  scale_linetype_manual(values = c("solid", "dashed"))
print(p20)

# ==========================================================
# 五、坐标轴、刻度和标签
# ==========================================================

# 第 21 题：设置 x 轴刻度
p21 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  scale_x_continuous(breaks = seq(0, 60, 10))
print(p21)

# 第 22 题：设置 y 轴刻度
p22 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  scale_y_continuous(breaks = seq(0, 30, 5))
print(p22)

# 第 23 题：同时设置 x 轴和 y 轴刻度
p23 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5))
print(p23)

# 第 24 题：将 y 轴标签格式设置为美元格式
p24 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  scale_y_continuous(breaks = seq(0, 30, 5), labels = scales::dollar)
print(p24)

# 第 25 题：添加英文标题和坐标轴标题
p25 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point() +
  labs(title = "Relationship between wage and experience",
       subtitle = "Current Population Survey",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender")
print(p25)

# 第 26 题：将标题、坐标轴和图例标题改为中文
p26 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point() +
  labs(title = "工作年限与工资的关系",
       x = "工作年限",
       y = "时薪",
       color = "性别")
print(p26)

# ==========================================================
# 六、分面 facet_wrap()
# ==========================================================

# 第 27 题：按照 sector 进行分面
p27 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  facet_wrap(~ sector)
print(p27)

# 第 28 题：在每个 sector 子图内添加线性拟合线
p28 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ sector)
print(p28)

# 第 29 题：按 sector 分面，颜色和形状映射到 sex，并添加线性拟合线
p29 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex, shape = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ sector)
print(p29)

# 第 30 题：分面排列为每行 2 个子图
p30 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex, shape = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ sector, ncol = 2)
print(p30)

# 第 31 题：每个分面的 y 轴可以自由缩放
p31 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex, shape = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ sector, scales = "free_y")
print(p31)

# 第 32 题：对比固定 y 轴和自由 y 轴的差异
# 代码 A：facet_wrap(~ sector)
# 说明：所有分面共用相同的 y 轴范围，便于不同 sector 之间直接比较工资水平。
p32_A <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  facet_wrap(~ sector)
print(p32_A)

# 代码 B：facet_wrap(~ sector, scales = "free_y")
# 说明：每个分面的 y 轴范围可以不同，能更清楚显示各 sector 内部的变化，但不利于跨分面直接比较。
p32_B <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  facet_wrap(~ sector, scales = "free_y")
print(p32_B)

# ==========================================================
# 七、主题 theme 与图形外观
# ==========================================================

# 第 33 题：使用 theme_bw() 修改图形主题
p33 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  theme_bw()
print(p33)

# 第 34 题：使用 theme_minimal() 修改图形主题
# 与 theme_bw() 相比，theme_minimal() 背景更加简洁，网格线更轻。
p34 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  theme_minimal()
print(p34)

# 第 35 题：使用 theme_classic() 修改图形主题，生成 p_classic
p_classic <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  theme_classic()
print(p_classic)

# 第 36 题：修改图形标题位置，使标题居中
p36 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  labs(title = "Wage and Experience") +
  theme(plot.title = element_text(hjust = 0.5))
print(p36)

# 第 37 题：将图例放在底部
p37 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point() +
  theme(legend.position = "bottom")
print(p37)

# 第 38 题：去掉图例
p38 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point() +
  theme(legend.position = "none")
print(p38)

# 第 39 题：生成完整图形
p39 <- ggplot(CPS85, aes(x = exper, y = wage,
                         color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5), labels = scales::dollar) +
  labs(title = "Relationship between wage and experience",
       subtitle = "Current Population Survey",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender",
       shape = "Gender",
       linetype = "Gender") +
  theme_bw() +
  theme(legend.position = "bottom")
print(p39)

# ==========================================================
# 八、保存图形 ggsave()
# ==========================================================

# 第 40 题：将第 39 题图形保存为 PNG 文件
ggsave(filename = "wage_experience.png", plot = p39,
       width = 8, height = 5, dpi = 300)

# 第 41 题：将第 39 题图形保存为 PDF 文件
ggsave(filename = "wage_experience.pdf", plot = p39,
       width = 8, height = 5)

# 第 42 题：查看当前工作目录，确认文件保存位置
getwd()

# 第 43 题：查看当前目录下是否存在指定文件
list.files(pattern = "wage_experience\\.(png|pdf)$")

# ==========================================================
# 九、常见错误修改题
# ==========================================================

# 第 44 题：修改逗号位置错误，labels 写在 scale_y_continuous() 内部
p44 <- ggplot(data = CPS85,
              mapping = aes(x = exper, y = wage)) +
  geom_point(alpha = 0.7) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     labels = scales::dollar)
print(p44)

# 第 45 题：将 labels = scales::dollar 放入 scale_y_continuous() 内部
p45 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     labels = scales::dollar)
print(p45)

# 第 46 题：颜色固定为红色，color 写在 aes() 外部
p46 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(color = "red")
print(p46)

# 第 47 题：颜色根据 sex 分组，color = sex 写在 aes() 内部
p47 <- ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point()
print(p47)

# 第 48 题：facet_wrap() 中分面变量需要使用公式形式 ~ sector
p48 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  facet_wrap(~ sector)
print(p48)

# 第 49 题：拟合线使用线性回归并去掉置信区间
p49 <- ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE)
print(p49)

# 第 50 题：修改为一张规范图形
p50 <- ggplot(data = CPS85,
              mapping = aes(x = exper, y = wage,
                            color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     labels = scales::dollar) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  facet_wrap(~ sector) +
  theme_bw()
print(p50)

# ==========================================================
# 十、综合代码练习
# ==========================================================

# 第 51 题：使用 CPS85 数据集绘制综合图，并保存为 final_plot.png
p51 <- ggplot(CPS85, aes(x = exper, y = wage,
                         color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = 0.7, size = 1.5) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5), labels = scales::dollar) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  facet_wrap(~ sector) +
  theme_bw() +
  labs(title = "Wage and Experience by Gender and Sector",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender",
       shape = "Gender",
       linetype = "Gender")
print(p51)

ggsave(filename = "final_plot.png", plot = p51,
       width = 8, height = 5, dpi = 300)

# 第 52 题：筛选 wage <= 30 的样本，查看筛选前后样本数，并重新绘制散点图
CPS85_sub <- subset(CPS85, wage <= 30)
nrow(CPS85)
nrow(CPS85_sub)

p52 <- ggplot(CPS85_sub, aes(x = exper, y = wage)) +
  geom_point(alpha = 0.7) +
  labs(title = "Scatterplot of Wage and Experience after Filtering",
       x = "Years of Experience",
       y = "Hourly Wage") +
  theme_bw()
print(p52)

# 第 53 题：使用 CPS85_sub 绘制按 sex 分组的线性拟合图
p53 <- ggplot(CPS85_sub, aes(x = exper, y = wage,
                             color = sex, shape = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  theme_minimal() +
  labs(title = "Wage and Experience by Gender after Filtering",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender",
       shape = "Gender")
print(p53)

# 第 54 题：使用 CPS85_sub 绘制按 sector 分面的图，并保存为 facet_wage_sector.png
p54 <- ggplot(CPS85_sub, aes(x = exper, y = wage, color = sex)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ sector, ncol = 2) +
  theme_bw() +
  labs(title = "Wage and Experience by Sector after Filtering",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender")
print(p54)

ggsave(filename = "facet_wage_sector.png", plot = p54,
       width = 8, height = 6, dpi = 300)

# 第 55 题：自行选择 age 作为 x 轴，wage 作为 y 轴，绘制散点图并添加线性拟合线
p55 <- ggplot(CPS85, aes(x = age, y = wage)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm") +
  labs(title = "Relationship between Wage and Age",
       x = "Age",
       y = "Hourly Wage") +
  theme_bw()
print(p55)


