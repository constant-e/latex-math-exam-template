# latex-math-exam-template
[自用] LaTeX中文数学试卷模板，格式参考北京市（海淀区）高中数学试卷

## Introduction
试卷版式逆向自2026年海淀一模数学PDF：
- 页面 185mm × 260mm；正文区 150mm 宽（左右各 17.5mm）；首行基线 57.1bp
- 正文 10bp 书宋 / 行距 25.5bp；说明段 10/20；部分标题 12bp（首段加 0.5em 字距）
- 主标题 14bp 小标宋、科目 18bp 粗宋、日期 10bp
- 题目编号悬挂于左边界外 5bp，续行缩进 20bp；小问（Ⅰ）25.6bp、（ⅰ）47.7bp
- 选项两栏：首栏距正文左边界 16.4bp，栏距 209.33bp；填空线 40bp
- 题干带右侧插图时，该题选项两栏按剩余宽度等比收窄，图宽不跨题传递
- 表格行高 20.4bp；页脚 10bp 楷体「高三年级（数学） 第 X 页（共 Y 页）」

字体：原卷为方正书宋/黑体/楷体/小标宋/粗宋/细黑一 + Times New Roman。类选项`fontset=fz|win|fandol|custom`选择字体（fz/win找不到字体时自动回退）。

## Usage
编译：xelatex两遍

常用接口：
- `\examsetup{region=,years=,term=,subject=,date=,notice=,footer=,seal=}`
- `\makeexamheader`
- `\exampart{第一部分}{（选择题　共40分）}`（页中使用`\examparttop`保留段前距）
- `\examheading{一、选择题共 10 小题，……}`
- `\question{题干} + \begin{options} \option{A}{…} … \end{options}`
- `\bigquestion{13}{题干} + \subquestion[续绕行数]{…} + \subsubquestion{…}`
- `\examindent{左缩进}{续行附加缩进}{内容}  \blank[宽度]`
- `\examtable[左缩进]{<tabular>}`（表前距由`\examtababove`控制，默认`-19bp`）
- `\examfigright[绕排行数]{宽}{<tikz>}   \examfinalnote{…}`
- 插图续绕：图在题干用`\bigquestion/\question`（自动绕首段），后续段落用`\subquestion[<剩余行数>]{…}`继续让开右侧。

可调版式参数（导言区直接`\setlength`，单位建议`bp`；均不含`@`，可直接使用）：
- `\examfiggap`      题干与右侧插图的留白（默认`9bp`，只扣文字侧）
- `\examtababove`    表格前间距（默认`-19bp`）
- `\examhang`        题号外挂量（默认`5bp`）
- `\examqindent`     题干续行缩进（默认`20bp`）
- `\examoptindent`   选项首栏缩进（默认`16.4bp`）
- `\examoptcol`      选项栏距（默认`209.33bp`）
- `\examtracklen`    「第一部分」等部分标题的字距（默认`0bp`，字间已有CJK间距）
