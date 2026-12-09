# latex-math-exam-template

[自用] LaTeX 中文数学试卷模板，版式参考北京市（海淀区）高中数学试卷。

- 页面 185mm × 260mm，正文区 150mm；正文 10bp 书宋 / 行距 25.5bp
- 题号严格悬挂缩进：编号放在固定宽度盒中，续行与正文起点对齐
- 三套内置题号格式，可完全自定义；四个编号层级
- 题干 + 选项、填空/大题题干、小问自动同页；标题与下段同页
- 按题目分值自动累计大题总分与全卷总分
- 字体从仓库根目录 `fonts/` 读取（字体文件不入库，见下文）

编译：

```bash
xelatex main.tex
xelatex main.tex   # 第二遍读取分值、页码
```

未放置字体也能编译：`fz` 会依次回退到系统宋体、Fandol；只是字形与原卷不同。

## 1. 字体：放在 fonts/

字体文件受版权保护，**不提交到仓库**（`.gitignore` 已排除 `fonts/`、`*.ttf`、`*.otf`、`*.ttc`）。请自备授权字体，按下面的文件名放到仓库根目录 `fonts/`：

| 文件名 | 角色 | 缺失时 |
| --- | --- | --- |
| `FZShuSong-Z01.ttf` | 书宋（正文/题号） | 回退宋体，再回退 Fandol |
| `FZHei-B01.ttf` | 黑体（标题/强调） | 回退 SimHei / FandolHei |
| `FZKai-Z03.ttf` | 楷体（页脚） | 回退 KaiTi / FandolKai |
| `FZXiaoBiaoSong-B05.ttf` | 小标宋（第二行标题默认） | 书宋加粗 |
| `FZXiHeiI-Z08.ttf` | 细黑一（卷首印章字） | 黑体 |
| `FZCuSong-B09.ttf` | 粗宋（`title-font=song` 时使用） | 书宋 `AutoFakeBold` |

获取方式（任选其一）：

- Arch Linux 的 `wps-office-fonts` 包，字体位于
  `/usr/share/fonts/wps-office` 或 paru 缓存
  `~/.cache/paru/clone/wps-office-fonts/src/wps-office-fonts-1.0/`；
  其中 `FZSSK.TTF`、`FZHTK.TTF`、`FZKTK.TTF`、`FZXBSK.TTF`、`FZXH1K.TTF`
  分别对应书宋、黑体、楷体、小标宋、细黑一，复制到 `fonts/` 后改成上表文件名即可。
- 从方正字库官网或已授权的 WPS/Office 安装目录复制。

类会在当前目录的 `fonts/`、`../fonts/`、`../../fonts/`、`../../../fonts/` 中自动探测；也可以在导言区显式指定：

```latex
\examsetup{fontdir=../../fonts/}
```

字体系统选项：

```latex
\documentclass[fz]{../../math-exam}      % 方正（默认优先本地 fonts/）
% fontset=win       宋体/黑体/楷体/华文中宋
% fontset=fandol    TeX Live 自带，任何环境可编译
% fontset=custom    不设置字体，全部由 \examsetcjk 自行指定
% 默认 auto：本地方正 → 系统方正 → 宋体 → Fandol
```

### 字体角色（可换字形）

每类文字都绑定到角色，可在导言区改：

```latex
\examsetup{
  body-font    = song,     % 正文
  header-font  = song,     % 卷头第一行（区+学期+名称），宋体不加粗
  title-font   = xbs,      % 卷头第二行（科目/试卷标题）：宋体→加粗，黑体→常规
  subject-font = xbs,      % title-font 的别名
  part-font    = hei,      % “第一部分”
  heading-font = hei,      % “一、选择题…”/小问标题
  footer-font  = kai,      % 页脚
  label-font   = song,     % 题号数字
  bold-font    = cusong,
}
```

第二行标题的字体规则：

- `title-font=song`（或 `subject-font=song`）：自动用宋体加粗（字体集中的 `cusong`，缺失时 `AutoFakeBold`）；
- `title-font=xbs`：方正小标宋（其他字体系统为宋体粗体近似）；
- `title-font=hei`：黑体常规，不加粗。

例如把第二行标题改成黑体：

```latex
\examsetup{title-font=hei}
```

角色值取 `song/hei/kai/xbs/cusong/xihei`。`fontset=custom` 时需先用
`\examsetcjk` 定义这六个字体族。

## 2. 题号格式

四个层级：`part`（一、二、三）、`question`（小题）、`sub`（小问）、`subsub`（小问的小问）。

内置三套：

```latex
\examsetup{numbering=classic}  % 一、 / (1) / (Ⅰ) / (ⅰ)   默认
\examsetup{numbering=dot}      % 一、 / 1.  / (Ⅰ) / (ⅰ)
\examsetup{numbering=mixed}    % 一、 / 1.  / (1) / (ⅰ)
```

完全自定义：

```latex
\examsetup{numbering=custom}
\examnumberformat{part}{}{chinese}{、}     % 一、
\examnumberformat{question}{（}{arabic}{）} % （1）
\examnumberformat{sub}{（}{Roman}{）}       % （Ⅰ）
\examnumberformat{subsub}{（}{roman}{）}    % （ⅰ）
```

支持的编号样式：`arabic`、`chinese`（1–99）、`Roman`（Ⅰ…Ⅻ）、`roman`（ⅰ…ⅻ，
字体缺字形时自动退化为 i/ii/iii）、`circled`（①…⑳）、`alph`（a…）、`Alph`（A…）。
前后缀可写任意字面量，例如 `\examnumberformat{question}{第}{chinese}{题}`。

严格悬挂缩进：每层在 `\AtBeginDocument` 用当前字体实测“最宽编号”，编号放在固定宽度盒里，
正文起点 = `left + 盒宽 + sep`，续行也从此处开始。可逐层调整：

```latex
\examlevelsetup{question}{left=-5bp, sep=0bp, max=10, width=auto, align=l}
\examlevelsetup{subsub}{left=20bp, sep=0bp, max=8, width=auto, align=l}
```

- `left`：编号左端相对正文左边界的偏移（负值为外挂）
- `width=auto`：按 `max` 所指数值测宽（question 默认 10，即两位数）；实际编号更宽时该题临时扩盒，仍保持首行/续行对齐
- `width=natural`：每题按自身编号实测宽度（不追求跨题列对齐）
- `max`：测宽用的最大编号（题数更多时把它调大，如 99）
- `align=l|r|c`：编号在盒内对齐

`\examsection{选择题}{共 10 小题，每小题 4 分，共 \examscore{section} 分。……}`
会自动生成“一、选择题……”，并开始新的大题计分。`\examheading{...}` 保留为手写编号的兼容接口。

## 3. 自动排版 / 分页

默认 `samepage=true`：

- 选择题题干与选项作为整块，不跨页
- 填空题题干、大题题干、每个小问整段不跨页
- 大题题干与第一个小问同页
- `\exampart`、`\examsection`、`\examheading` 与下段同页

分页控制可分开设置：

```latex
\examsetup{keep-blocks=false}    % 题干/选项/小问允许跨页
\examsetup{keep-headings=false}  % 标题不再强制与下段同页
\examsetup{samepage=false}       % 等价于同时关闭以上两项
```

注意：若单块高度超过一页，TeX 无法在块内断页，会溢出；此时请关闭 `samepage`
或手动拆分。右侧插图绕排、表格、`\examindent` 行为保持不变。

## 4. 题间空白

可在指定大题开启题目之间的弹性空白：

```latex
\examsection[gap=24bp]{解答题}{共6小题，……}
```

- `gap` 是最大空白；页面空间不足时自动压缩，最小为 0。
- 空白绘制在上一题之后、下一题之前；页首会被丢弃，页尾空间不足时只保留能容纳的部分。
- 只作用于 `\question` 与 `\bigquestion`，不影响小问。
- 也可全局设置默认值（所有大题）：

```latex
\examsetup{question-gap=18bp}
```

示例中“三、解答题”设为 `gap=24bp`，因此 (18)/(19)、(20)/(21) 之间留白，而 (16) 位于页底时几乎不留白。

## 4. 自动计分

```latex
\examsetup{points=4}          % 之后 \question 的默认分值
\question{...}                % 计 4 分
\question[5]{...}             % 单题覆盖为 5 分
\bigquestion{13}{...}         % 计 13 分（“（本小题13分）”自动生成）
\subquestion{...}             % 小问不再单独计分
```

`\examsection`、`\exampart`、`\examheading` 都会开始一个大题计分段；紧接其后的同类标题不会重复开段，
出现第一道题后再遇到标题才结算上一段。也就是说只用 `\exampart`/`\examheading` 的旧稿也能得到 `section` 分值。

```latex
\examsection{选择题}{共10小题，每小题4分，共\examscore{section}分。}
...
\examsection{填空题}{共5小题，每小题5分，共\examscore{section}分。}
...
\examsection{解答题}{共6小题，共\examscore{section}分。}
```

读取接口：

| 命令 | 含义 |
| --- | --- |
| `\examscore{section}` | 当前大题总分（上一遍写入） |
| `\examscore{total}` | 全卷总分（上一遍写入） |
| `\examscore{nowsection}` | 本遍当前大题已累计 |
| `\examscore{now}` | 本遍全卷已累计 |
| `\examscore{count}` | 已出现的小题数 |

分值通过 `.aux` 传递，未完成两遍编译时显示 `??`。卷首说明里可直接写
`本试卷共 \pageref{LastPage} 页，\examscore{total} 分`。

## 5. 常用接口

```latex
\examsetup{region=,term=,name=,subject=,date=,notice=,footer=,seal=}
\makeexamheader
\exampart{第一部分}{（选择题　共40分）}   % 页中使用 \examparttop
\examsection{选择题}{共 10 小题，……}      % 自动“一、”并开始计分
\examheading{一、选择题……}                % 手写编号，兼容旧稿
\question[分值]{题干}
\begin{options}[行间距][首栏缩进][栏距]
  \option{A}{…}\option{B}{…}\option{C}{…}\option{D}{…}
\end{options}
\bigquestion{13}{题干}
\subquestion[续绕行数]{…}
\subsubquestion{…}
\examindent{左缩进}{续行附加缩进}{内容}
\examtable[左缩进]{<tabular>}
\blank[宽度]
\examfigright[绕排行数]{图宽}{<tikz>}
\examfinalnote{…}
```

可调版式长度（导言区 `\setlength`，单位建议 bp）：

- `\examhang`：题号外挂量（现由 `\examlevelsetup` 的 `left` 控制，保留兼容）
- `\examqindent`：大题题干首行缩进（默认 20bp）
- `\examoptindent`、`\examoptcol`：选项首栏缩进、栏距
- `\examfiggap`：题干与右侧插图留白
- `\examtababove`：表格前间距
- `\examtracklen`：部分标题字距

## 示例

`examples/2026HD1/main.tex`：完整 2026 海淀一模示例，使用 `fz` 字体、`classic` 编号、
自动计分（40/25/85，总分 150）。
