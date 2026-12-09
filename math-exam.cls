%% math-exam.cls —— 中学数学试卷版式类（v2）
%% 版式逆向自 2026 年海淀一模数学 PDF：
%%   页面 185mm × 260mm；正文区 150mm 宽；首行基线 57.1bp；
%%   正文 10bp 书宋 / 行距 25.5bp；说明段 10/20；
%%   第一行 14bp 宋体（不加粗）、第二行标题 18bp 小标宋/宋体加粗、日期 10bp；
%%   题号悬挂于左边界外 5bp，续行与编号右端对齐；
%%   选项两栏；填空线 40bp；页脚 10bp 楷体。
%%
%% 字体：默认读取仓库根目录 fonts/ 下的方正字体（不入库，见 README）。
%%   fonts/FZShuSong-Z01.ttf       书宋
%%   fonts/FZHei-B01.ttf           黑体
%%   fonts/FZKai-Z03.ttf           楷体
%%   fonts/FZXiaoBiaoSong-B05.ttf  小标宋
%%   fonts/FZXiHeiI-Z08.ttf        细黑一（可选，缺省用黑体）
%%   fonts/FZCuSong-B09.ttf        粗宋（可选，缺省用书宋加粗）
%% 类选项 fontset=fz|win|fandol|custom|auto 选择字体系统。
%%
%% 编号：\examsetup{numbering=classic|dot|mixed|custom}
%%   classic  一、 / (1) / (Ⅰ) / (ⅰ)   （默认）
%%   dot      一、 / 1.  / (Ⅰ) / (ⅰ)
%%   mixed    一、 / 1.  / (1) / (ⅰ)
%% 自定义：\examnumberformat{question}{(}{arabic}{)}
%%   \examnumberformat{subsub}{（}{roman}{）}
%%   \examlevelsetup{question}{left=-5bp,sep=0bp,max=10,width=auto,align=left}
%%   字体角色：\examsetup{title-font=hei,subject-font=cusong,...}
%%
%% 计分：\examsetup{points=4} 设置 \question 默认分值；
%%   \question[5]{...} 单题覆盖；\bigquestion{13}{...} 自带分值。
%%   \examsection{选择题}{共10小题，每小题4分，共 \examscore{section} 分。}
%%   \examscore{section|total|nowsection|now|count}（两遍编译）。
%%
%% 题间空白：\examsection[gap=24bp]{...}{...}，或 \examsetup{question-gap=24bp}；
%%   空白可伸缩，页面不足时压缩到 0。
%% 分页：\examsetup{keep-blocks=true|false, keep-headings=true|false}；
%%   samepage=false 同时关闭两者。题干+选项、小问整块不跨页，标题与下段同页。
%%
%% 编译：xelatex 两遍。
%% ------------------------------------------------------------------
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{math-exam}[2026/12/09 v2.0 数学试卷版式]

\LoadClass[10pt]{article}

\newif\ifexam@samepage
\exam@samepagetrue
\newif\ifexam@keepblocks
\exam@keepblockstrue
\newif\ifexam@keepheadings
\exam@keepheadingstrue
\newif\ifexam@inblock
\exam@inblockfalse
\newif\ifexam@keepnext
\exam@keepnextfalse
\newif\ifexam@secstarted
\exam@secstartedfalse
\newlength\exam@secqgap    \setlength\exam@secqgap{0bp}
\newlength\exam@defaultqgap \setlength\exam@defaultqgap{0bp}
\newif\ifexam@insecq       \exam@insecqfalse
\newif\ifexam@secactive    \exam@secactivefalse

\def\exam@fs@fz{fz}
\def\exam@fs@win{win}
\def\exam@fs@fandol{fandol}
\def\exam@fs@custom{custom}
\def\exam@fs@auto{auto}
\DeclareOption{fz}{\let\exam@fontset\exam@fs@fz}
\DeclareOption{win}{\let\exam@fontset\exam@fs@win}
\DeclareOption{fandol}{\let\exam@fontset\exam@fs@fandol}
\DeclareOption{custom}{\let\exam@fontset\exam@fs@custom}
\DeclareOption{samepage}{\exam@samepagetrue\exam@keepblockstrue\exam@keepheadingstrue}
\DeclareOption{nosamepage}{\exam@samepagefalse\exam@keepblocksfalse\exam@keepheadingsfalse}
\ExecuteOptions{auto}
\ProcessOptions\relax

\RequirePackage{geometry}
\RequirePackage{fontspec}
\RequirePackage{unicode-math}
\RequirePackage{xeCJK}
\RequirePackage{array}
\RequirePackage{fancyhdr}
\RequirePackage{lastpage}
\RequirePackage{graphicx}
\RequirePackage{tikz}
\usetikzlibrary{arrows.meta}
\RequirePackage{xparse}
\RequirePackage{expl3}

\xeCJKsetup{PunctStyle=plain}
\xeCJKDeclareCharClass{Default}{"2014}
\xeCJKDeclareCharClass{CJK}{"2160 -> "217F, "2460 -> "24FF}

%% ==================================================================
%% 1. 版式参数
%% ==================================================================
\geometry{
  paperwidth  = 185mm, paperheight = 260mm,
  left        = 17.5mm, right = 17.5mm,
  top         = 57.1bp, bottom = 71bp,
  headheight  = 0bp, headsep = 0bp, footskip = 29.5bp
}

\setlength{\topskip}{0bp}
\setlength{\parindent}{0bp}
\setlength{\parskip}{0bp}
\setlength{\emergencystretch}{1em}
\lineskip=0bp

\newlength\exam@headtop       \setlength\exam@headtop{10.7bp}
\newlength\exam@titlesep      \setlength\exam@titlesep{35.1bp}
\newlength\exam@aftertitle    \setlength\exam@aftertitle{38.8bp}
\newlength\exam@beforepart    \setlength\exam@beforepart{11.4bp}
\newlength\exam@parttosection \setlength\exam@parttosection{6.5bp}
\newlength\exam@afterheading  \setlength\exam@afterheading{1.3bp}
\newlength\exam@qsep          \setlength\exam@qsep{6bp}
\newlength\exam@qtop          \setlength\exam@qtop{0bp}

\newlength\examhang           \setlength\examhang{5bp}
\newlength\examqindent        \setlength\examqindent{20bp}
\newlength\examoptindent      \setlength\examoptindent{16.4bp}
\newlength\examoptcol         \setlength\examoptcol{209.33bp}
\newlength\examfiggap         \setlength\examfiggap{9bp}
\newlength\examtababove       \setlength\examtababove{-19bp}
\newlength\examtracklen       \setlength\examtracklen{0bp}

\newlength\exam@optavail     \setlength\exam@optavail{\hsize}
\newlength\exam@curfigw      \setlength\exam@curfigw{0bp}
\newlength\exam@pendfigw     \setlength\exam@pendfigw{0bp}
\newlength\exam@optrowskip   \setlength\exam@optrowskip{0bp}
\newlength\exam@optindent    \setlength\exam@optindent{16.4bp}
\newlength\exam@optcol       \setlength\exam@optcol{209.33bp}
\newlength\exam@figgap       \setlength\exam@figgap{9bp}
\newlength\exam@tababove     \setlength\exam@tababove{-19bp}

%% ==================================================================
%% 2. 字体
%% ==================================================================
\IfFontExistsTF{Times New Roman}
  {\setmainfont{Times New Roman}}
  {\setmainfont{TeX Gyre Termes}}
\IfFontExistsTF{texgyretermes-math.otf}
  {\setmathfont{texgyretermes-math.otf}[ScriptPercentScaleDown=60,
     ScriptScriptPercentScaleDown=50]}
  {\setmathfont{latinmodern-math.otf}}

\newcommand\examsetcjk[2]{\setCJKfamilyfont{#1}{#2}}

%% 小写罗马序号是否用 Unicode（ⅰ U+2170）：方正/宋体有，Fandol 缺。
\newif\ifexam@romanuni
\exam@romanunifalse
\NewDocumentCommand \examromanascii {} {\exam@romanunifalse}
\NewDocumentCommand \examromanuni   {} {\exam@romanunitrue}

%% 字体目录：优先用户指定，否则自动向上探测 fonts/
\newcommand\exam@fontdir{}
\newcommand\exam@fontdiruser{}
\newcommand\exam@findfontdir{%
  \IfFileExists{fonts/FZShuSong-Z01.ttf}{\def\exam@fontdir{fonts/}}{%
  \IfFileExists{../fonts/FZShuSong-Z01.ttf}{\def\exam@fontdir{../fonts/}}{%
  \IfFileExists{../../fonts/FZShuSong-Z01.ttf}{\def\exam@fontdir{../../fonts/}}{%
  \IfFileExists{../../../fonts/FZShuSong-Z01.ttf}{\def\exam@fontdir{../../../fonts/}}{%
  \def\exam@fontdir{}}}}}}

%% 角色宏（在导言区由 \examsetup 写入；未写时由字体集设默认）
\newcommand\exam@defrole[2]{%
  \ifcsname exam@role@#1\endcsname
    \expandafter\ifx\csname exam@role@#1\endcsname\relax
      \expandafter\def\csname exam@role@#1\endcsname{#2}%
    \fi
  \else
    \expandafter\def\csname exam@role@#1\endcsname{#2}%
  \fi}
\newcommand\exam@setrole[2]{%
  \expandafter\def\csname exam@role@#1\endcsname{#2}}

\newcommand\exam@role[1]{\csname exam@role@#1\endcsname}

%% 用法：{\exam@usefont{title} ...}
\newcommand\exam@usefam@song{\CJKfamily{song}}
\newcommand\exam@usefam@hei{\CJKfamily{hei}}
\newcommand\exam@usefam@kai{\CJKfamily{kai}}
\newcommand\exam@usefam@xbs{\CJKfamily{xbs}}
\newcommand\exam@usefam@cusong{\CJKfamily{cusong}}
\newcommand\exam@usefam@xihei{\CJKfamily{xihei}}
\newcommand\exam@usefont[1]{%
  \edef\exam@fontrole{\csname exam@role@#1\endcsname}%
  \edef\exam@fontuse{exam@usefam@\exam@fontrole}%
  \csname\exam@fontuse\endcsname}
\newcommand\exam@usefamily[1]{\csname exam@usefam@#1\endcsname}

%% 可选字体文件：存在则用，否则执行回退
\newcommand\exam@fzopt[3]{%
  \IfFileExists{\exam@fontdir#2}%
    {\setCJKfamilyfont{#1}[Path=\exam@fontdir]{#2}}%
    {#3}}

%% 方正系统自带字体名探测（带引号不触发 TFM 查找）
\newcommand\exam@fzoptname[3]{%
  \IfFontExistsTF{"#2"}%
    {\setCJKfamilyfont{#1}{#2}}%
    {#3}}

\newcommand\exam@defaultroles{%
  \exam@defrole{body}{song}%
  \exam@defrole{header}{song}%
  \exam@defrole{subject}{xbs}%
  \exam@defrole{part}{hei}%
  \exam@defrole{heading}{hei}%
  \exam@defrole{footer}{kai}%
  \exam@defrole{label}{song}%
  \exam@defrole{bold}{cusong}%
  \exam@defrole{seal}{xihei}}

%% ---- 方正：本地文件 ------------------------------------------------
\newcommand\exam@setup@fzfile{%
  \exam@romanunitrue
  \setCJKfamilyfont{song}[Path=\exam@fontdir]{FZShuSong-Z01.ttf}%
  \exam@fzopt{hei}{FZHei-B01.ttf}%
    {\setCJKfamilyfont{hei}{FandolHei-Regular.otf}}%
  \exam@fzopt{kai}{FZKai-Z03.ttf}%
    {\setCJKfamilyfont{kai}{FandolKai-Regular.otf}}%
  \exam@fzopt{xbs}{FZXiaoBiaoSong-B05.ttf}%
    {\setCJKfamilyfont{xbs}[Path=\exam@fontdir,AutoFakeBold=1.4]{FZShuSong-Z01.ttf}}%
  \exam@fzopt{cusong}{FZCuSong-B09.ttf}%
    {\setCJKfamilyfont{cusong}[Path=\exam@fontdir,AutoFakeBold=1.0]{FZShuSong-Z01.ttf}}%
  \exam@fzopt{xihei}{FZXiHeiI-Z08.ttf}%
    {\setCJKfamilyfont{xihei}{FandolHei-Regular.otf}}%
  \setCJKmainfont[Path=\exam@fontdir]{FZShuSong-Z01.ttf}%
}

%% ---- 方正：系统字体 ------------------------------------------------
\newcommand\exam@setup@fzname{%
  \exam@romanunitrue
  \setCJKfamilyfont{song}{FZShuSong-Z01}%
  \exam@fzoptname{hei}{FZHei-B01}%
    {\setCJKfamilyfont{hei}{FandolHei-Regular.otf}}%
  \exam@fzoptname{kai}{FZKai-Z03}%
    {\setCJKfamilyfont{kai}{FandolKai-Regular.otf}}%
  \exam@fzoptname{xbs}{FZXiaoBiaoSong-B05}%
    {\setCJKfamilyfont{xbs}[AutoFakeBold=1.4]{FZShuSong-Z01}}%
  \exam@fzoptname{cusong}{FZCuSong-B09}%
    {\setCJKfamilyfont{cusong}[AutoFakeBold=1.0]{FZShuSong-Z01}}%
  \exam@fzoptname{xihei}{FZXiHeiI-Z08}%
    {\setCJKfamilyfont{xihei}{FandolHei-Regular.otf}}%
  \setCJKmainfont{FZShuSong-Z01}%
}

\newcommand\exam@setup@fz{%
  \IfFileExists{\exam@fontdir FZShuSong-Z01.ttf}%
    {\exam@setup@fzfile}%
    {\IfFontExistsTF{"FZShuSong-Z01"}%
       {\exam@setup@fzname}%
       {\PackageWarning{math-exam}{未找到方正字体，回退到宋体/黑体/楷体}%
        \exam@setup@win}}%
}

%% ---- Windows 字体 --------------------------------------------------
\newcommand\exam@winfam[3]{%
  \IfFontExistsTF{#2}{\setCJKfamilyfont{#1}{#2}}{#3}}

\newcommand\exam@setup@win@do{%
  \exam@romanunitrue
  \setCJKfamilyfont{song}{SimSun}%
  \exam@winfam{hei}{SimHei}{\setCJKfamilyfont{hei}{FandolHei-Regular.otf}}%
  \exam@winfam{kai}{KaiTi}{\setCJKfamilyfont{kai}{FandolKai-Regular.otf}}%
  \exam@winfam{xbs}{STZhongsong}{\setCJKfamilyfont{xbs}[AutoFakeBold=1.4]{SimSun}}%
  \exam@winfam{cusong}{STZhongsong}{\setCJKfamilyfont{cusong}[AutoFakeBold=1.0]{SimSun}}%
  \exam@winfam{xihei}{STXihei}{\setCJKfamilyfont{xihei}{FandolHei-Regular.otf}}%
  \setCJKmainfont{SimSun}%
}

\newcommand\exam@setup@win{%
  \IfFontExistsTF{SimSun}%
    {\exam@setup@win@do}%
    {\PackageWarning{math-exam}{未找到宋体，回退到 TeX Live 字体}%
     \exam@setup@fandol}%
}

%% ---- TeX Live 自带 -------------------------------------------------
\newcommand\exam@setup@fandol{%
  \exam@romanunifalse
  \setCJKfamilyfont{song}{FandolSong-Regular.otf}%
  \setCJKfamilyfont{hei}{FandolHei-Regular.otf}%
  \setCJKfamilyfont{kai}{FandolKai-Regular.otf}%
  \setCJKfamilyfont{xbs}[AutoFakeBold=1.4]{FandolSong-Regular.otf}%
  \setCJKfamilyfont{cusong}[AutoFakeBold=2]{FandolSong-Regular.otf}%
  \setCJKfamilyfont{xihei}{FandolHei-Regular.otf}%
  \setCJKmainfont{FandolSong-Regular.otf}%
}

\newcommand\exam@autofont{%
  \IfFileExists{\exam@fontdir FZShuSong-Z01.ttf}%
    {\let\exam@fontset\exam@fs@fz}%
    {\IfFontExistsTF{"FZShuSong-Z01"}%
      {\let\exam@fontset\exam@fs@fz}%
      {\IfFontExistsTF{SimSun}%
        {\let\exam@fontset\exam@fs@win}%
        {\let\exam@fontset\exam@fs@fandol}}}}

\newcommand\exam@selectfontset{%
  \ifx\exam@fontset\exam@fs@auto \exam@autofont \fi
  \ifx\exam@fontset\exam@fs@fz
    \exam@setup@fz
  \else\ifx\exam@fontset\exam@fs@win
    \exam@setup@win
  \else\ifx\exam@fontset\exam@fs@fandol
    \exam@setup@fandol
  \fi\fi\fi
  \exam@defaultroles
}

%% ==================================================================
%% 3. 编号、字体尺寸、分值
%% ==================================================================
\newcounter{examsec}
\newcounter{examq}
\newcounter{examsub}
\newcounter{examsubsub}
\newcounter{examqcount}

\newcommand\exam@ctrval@part{\value{examsec}}
\newcommand\exam@ctrval@question{\value{examq}}
\newcommand\exam@ctrval@sub{\value{examsub}}
\newcommand\exam@ctrval@subsub{\value{examsubsub}}

\newcommand\exam@thelabel[1]{%
  \csname exam@label@#1\endcsname{\csname exam@ctrval@#1\endcsname}}

%% 中文数字（1–99）
\newcommand\exam@cndigit[1]{%
  \ifcase#1\or 一\or 二\or 三\or 四\or 五\or 六\or 七\or 八\or 九\fi}
\newcommand\exam@chinese[1]{%
  \ifnum#1<10 \exam@cndigit{#1}%
  \else\ifnum#1<20 十%
    \ifnum\numexpr#1-10\relax>0 \exam@cndigit{\numexpr#1-10\relax}\fi
  \else\ifnum#1<100
    \exam@cndigit{\numexpr#1/10\relax}十%
    \ifnum\numexpr#1-10*(#1/10)\relax>0
      \exam@cndigit{\numexpr#1-10*(#1/10)\relax}\fi
  \else \number#1\relax\fi\fi\fi}

%% 罗马数字
\newcommand\exam@Roman[1]{%
  \ifexam@romanuni
    \ifcase#1\or Ⅰ\or Ⅱ\or Ⅲ\or Ⅳ\or Ⅴ\or Ⅵ\or Ⅶ\or Ⅷ\or Ⅸ\or Ⅹ\or Ⅺ\or Ⅻ
    \else\number#1\relax\fi
  \else
    \ifcase#1\or I\or II\or III\or IV\or V\or VI\or VII\or VIII\or IX\or X\or XI\or XII
    \else\number#1\relax\fi
  \fi}
\newcommand\exam@roman[1]{%
  \ifexam@romanuni
    \ifcase#1\or ⅰ\or ⅱ\or ⅲ\or ⅳ\or ⅴ\or ⅵ\or ⅶ\or ⅷ\or ⅸ\or ⅹ\or ⅺ\or ⅻ
    \else\number#1\relax\fi
  \else
    \ifcase#1\or i\or ii\or iii\or iv\or v\or vi\or vii\or viii\or ix\or x\or xi\or xii
    \else\number#1\relax\fi
  \fi}
\newcommand\exam@circled[1]{%
  \ifcase#1\or ①\or ②\or ③\or ④\or ⑤\or ⑥\or ⑦\or ⑧\or ⑨\or ⑩%
  \or ⑪\or ⑫\or ⑬\or ⑭\or ⑮\or ⑯\or ⑰\or ⑱\or ⑲\or ⑳%
  \else\number#1\relax\fi}

\def\exam@sty@arabic#1{\number#1}
\def\exam@sty@chinese#1{\exam@chinese{#1}}
\def\exam@sty@Roman#1{\exam@Roman{#1}}
\def\exam@sty@roman#1{\exam@roman{#1}}
\def\exam@sty@circled#1{\exam@circled{#1}}
\def\exam@sty@alph#1{\@alph{#1}}
\def\exam@sty@Alph#1{\@Alph{#1}}

%% \examnumberformat{level}{prefix}{style}{suffix}
\newcommand\examnumberformat[4]{%
  \expandafter\def\csname exam@style@#1\endcsname{#3}%
  \expandafter\def\csname exam@label@#1\endcsname##1{%
    {\xeCJKsetup{CJKecglue={},CJKmath=true}%
     #2\csname exam@sty@\csname exam@style@#1\endcsname\endcsname{##1}#4}}}

\newcommand\exam@preset@classic{%
  \examnumberformat{part}{}{chinese}{、}%
  \examnumberformat{question}{（}{arabic}{）}%
  \examnumberformat{sub}{（}{Roman}{）}%
  \examnumberformat{subsub}{（}{roman}{）}}
\newcommand\exam@preset@dot{%
  \examnumberformat{part}{}{chinese}{、}%
  \examnumberformat{question}{}{arabic}{.}%
  \examnumberformat{sub}{（}{Roman}{）}%
  \examnumberformat{subsub}{（}{roman}{）}}
\newcommand\exam@preset@mixed{%
  \examnumberformat{part}{}{chinese}{、}%
  \examnumberformat{question}{}{arabic}{.}%
  \examnumberformat{sub}{（}{arabic}{）}%
  \examnumberformat{subsub}{（}{roman}{）}}

%% 层级版式参数
\newlength\exam@left@part   \setlength\exam@left@part{0bp}
\newlength\exam@left@question \setlength\exam@left@question{-5bp}
\newlength\exam@left@sub    \setlength\exam@left@sub{-5bp}
\newlength\exam@left@subsub \setlength\exam@left@subsub{20bp}
\newlength\exam@sep@part    \setlength\exam@sep@part{0bp}
\newlength\exam@sep@question \setlength\exam@sep@question{0bp}
\newlength\exam@sep@sub     \setlength\exam@sep@sub{0bp}
\newlength\exam@sep@subsub  \setlength\exam@sep@subsub{0bp}
\newlength\exam@labw@part   \setlength\exam@labw@part{0bp}
\newlength\exam@labw@question \setlength\exam@labw@question{0bp}
\newlength\exam@labw@sub    \setlength\exam@labw@sub{0bp}
\newlength\exam@labw@subsub \setlength\exam@labw@subsub{0bp}
\newlength\exam@ts@part     \setlength\exam@ts@part{0bp}
\newlength\exam@ts@question \setlength\exam@ts@question{0bp}
\newlength\exam@ts@sub      \setlength\exam@ts@sub{0bp}
\newlength\exam@ts@subsub   \setlength\exam@ts@subsub{0bp}
\def\exam@width@part{auto}
\def\exam@width@question{auto}
\def\exam@width@sub{auto}
\def\exam@width@subsub{auto}
\def\exam@maxnum@part{9}
\def\exam@maxnum@question{10}
\def\exam@maxnum@sub{8}
\def\exam@maxnum@subsub{8}
\def\exam@align@part{l}
\def\exam@align@question{l}
\def\exam@align@sub{l}
\def\exam@align@subsub{l}
\def\exam@auto{auto}
\def\exam@natural{natural}
\newlength\exam@curlabw
\newlength\exam@curts

\ExplSyntaxOn
\tl_new:N \l_exam_level_tl
\keys_define:nn { exam/level }
  {
    left  .code:n = {\expandafter\setlength\csname exam@left@\l_exam_level_tl\endcsname{#1}},
    sep   .code:n = {\expandafter\setlength\csname exam@sep@\l_exam_level_tl\endcsname{#1}},
    width .code:n = {\expandafter\def\csname exam@width@\l_exam_level_tl\endcsname{#1}},
    max   .code:n = {\expandafter\def\csname exam@maxnum@\l_exam_level_tl\endcsname{#1}},
    align .code:n = {\expandafter\def\csname exam@align@\l_exam_level_tl\endcsname{#1}},
  }
\NewDocumentCommand \examlevelsetup { m m }
  { \tl_set:Nn \l_exam_level_tl {#1} \keys_set:nn { exam/level } {#2} }

\keys_define:nn { exam/section }
  { gap .code:n = {\setlength\exam@secqgap{#1}} }
\NewDocumentCommand \exam@sectionopts { m }
  { \keys_set:nn { exam/section } {#1} }
\ExplSyntaxOff

\examlevelsetup{question}{left=-5bp,sep=0bp,max=10,width=auto,align=l}
\examlevelsetup{sub}{left=-5bp,sep=0bp,max=8,width=auto,align=l}
\examlevelsetup{subsub}{left=20bp,sep=0bp,max=8,width=auto,align=l}
\examlevelsetup{part}{left=0bp,sep=0bp,max=9,width=auto,align=l}

%% 字体尺寸与角色
\newcommand\exam@bodyfont{\fontsize{10bp}{25.5bp}\selectfont\exam@usefont{body}}
\newcommand\exam@labelfont{\fontsize{10bp}{25.5bp}\selectfont\exam@usefont{label}}
\newcommand\exam@noticefont{\fontsize{10bp}{20bp}\selectfont\exam@usefont{body}}
\newcommand\exam@headerfont{\fontsize{14bp}{17bp}\selectfont\exam@usefont{header}}
\def\exam@songrole{song}
\newcommand\exam@subjectfont{%
  \fontsize{18bp}{22bp}\selectfont
  \edef\exam@subjectrole{\csname exam@role@subject\endcsname}%
  \ifx\exam@subjectrole\exam@songrole
    \exam@usefamily{cusong}%
  \else
    \exam@usefont{subject}%
  \fi}
\newcommand\exam@datefont{\fontsize{10bp}{12bp}\selectfont\exam@usefont{body}}
\newcommand\exam@partfont{\fontsize{12bp}{14bp}\selectfont\exam@usefont{part}}
\newcommand\exam@headingfont{\fontsize{10bp}{25.5bp}\selectfont\exam@usefont{heading}}
\newcommand\exam@footfont{\fontsize{10bp}{12bp}\selectfont\exam@usefont{footer}}
\newcommand\exam@boldfont{\fontsize{10bp}{25.5bp}\selectfont\exam@usefont{bold}}

\newcommand\songti{\CJKfamily{song}}
\newcommand\heiti{\CJKfamily{hei}}
\newcommand\kaiti{\CJKfamily{kai}}
\newcommand\xiaobiaosong{\CJKfamily{xbs}}
\newcommand\cusong{\CJKfamily{cusong}}
\newcommand\xihei{\CJKfamily{xihei}}

%% 标签宽度测量（begin document）
\newdimen\exam@wd
\newcommand\exam@measurewd[1]{%
  \expandafter\ifx\csname exam@width@#1\endcsname\exam@auto
    \settowidth\exam@wd{\csname exam@label@#1\endcsname{\csname exam@maxnum@#1\endcsname}}%
  \else\expandafter\ifx\csname exam@width@#1\endcsname\exam@natural
    \settowidth\exam@wd{\csname exam@label@#1\endcsname{\csname exam@maxnum@#1\endcsname}}%
  \else
    \exam@wd=\csname exam@width@#1\endcsname
  \fi\fi}
\newcommand\exam@measurelabels{%
  \begingroup
    \exam@labelfont
    \exam@measurewd{question}\global\exam@labw@question=\exam@wd
    \exam@measurewd{sub}\global\exam@labw@sub=\exam@wd
    \exam@measurewd{subsub}\global\exam@labw@subsub=\exam@wd
    \exam@measurewd{part}\global\exam@labw@part=\exam@wd
    \global\exam@ts@question=\dimexpr\exam@left@question+\exam@labw@question+\exam@sep@question\relax
    \global\exam@ts@sub=\dimexpr\exam@left@sub+\exam@labw@sub+\exam@sep@sub\relax
    \global\exam@ts@subsub=\dimexpr\exam@left@subsub+\exam@labw@subsub+\exam@sep@subsub\relax
    \global\exam@ts@part=\dimexpr\exam@left@part+\exam@labw@part+\exam@sep@part\relax
  \endgroup}
\newcommand\examrefreshwidths{\exam@measurelabels}
\newcommand\exam@setlabw[1]{%
  \settowidth\exam@curlabw{%
    \csname exam@label@#1\endcsname{\csname exam@ctrval@#1\endcsname}}%
  \expandafter\ifx\csname exam@width@#1\endcsname\exam@auto
    \ifdim\exam@curlabw<\csname exam@labw@#1\endcsname
      \exam@curlabw=\csname exam@labw@#1\endcsname
    \fi
  \else\expandafter\ifx\csname exam@width@#1\endcsname\exam@natural
  \else
    \exam@curlabw=\csname exam@labw@#1\endcsname
  \fi\fi
  \exam@curts=\dimexpr\csname exam@left@#1\endcsname
    +\exam@curlabw+\csname exam@sep@#1\endcsname\relax}
\newcommand\examshowwidths{%
  \typeout{EXAMW q=\the\exam@ts@question}%
  \typeout{EXAMW s=\the\exam@ts@sub}%
  \typeout{EXAMW ss=\the\exam@ts@subsub}%
  \typeout{EXAMW part=\the\exam@ts@part}%
  \typeout{EXAMW labq=\the\exam@labw@question}%
  \typeout{EXAMW labs=\the\exam@labw@sub}%
  \typeout{EXAMW labss=\the\exam@labw@subsub}}

%% ---- 分值累计 ------------------------------------------------------
\ExplSyntaxOn
\fp_new:N \g_exam_secpts_fp
\fp_new:N \g_exam_allpts_fp
\fp_zero:N \g_exam_secpts_fp
\fp_zero:N \g_exam_allpts_fp
\cs_new_protected:Npn \exam_addpoints:n #1
  {
    \fp_gadd:Nn \g_exam_secpts_fp {#1}
    \fp_gadd:Nn \g_exam_allpts_fp {#1}
  }
\cs_new:Npn \exam_secpts_str: { \fp_to_decimal:n { \g_exam_secpts_fp } }
\cs_new:Npn \exam_allpts_str: { \fp_to_decimal:n { \g_exam_allpts_fp } }
\ExplSyntaxOff

\ExplSyntaxOn
\newcommand\exam@addpoints[1]{\exam_addpoints:n{#1}}
\newcommand\exam@resetsecpoints{\fp_gzero:N \g_exam_secpts_fp}
\newcommand\exam@secpts{\fp_to_decimal:n{\g_exam_secpts_fp}}
\newcommand\exam@allpts{\fp_to_decimal:n{\g_exam_allpts_fp}}
\ExplSyntaxOff
\newcommand\exam@defaultpoints{0}

%% aux：大题总分与全卷总分
\newcommand\exam@totalaux{??}
\newcommand\examauxtotal[1]{\gdef\exam@totalaux{#1}}
\newcommand\examauxsec[2]{\expandafter\gdef\csname exam@sec@#1\endcsname{#2}}

\newcommand\exam@store@section{%
  \edef\exam@tmpa{\exam@secpts}%
  \immediate\write\@auxout{%
    \string\examauxsec{\the\value{examsec}}{\exam@tmpa}}}
\newcommand\exam@store@total{%
  \edef\exam@tmpa{\exam@allpts}%
  \immediate\write\@auxout{\string\examauxtotal{\exam@tmpa}}}

\newcommand\exam@secaux{%
  \ifcsname exam@sec@\the\value{examsec}\endcsname
    \csname exam@sec@\the\value{examsec}\endcsname
  \else ??\fi}

\def\exam@score@section{section}
\def\exam@score@total{total}
\def\exam@score@nowsection{nowsection}
\def\exam@score@now{now}
\def\exam@score@count{count}

\newcommand\examscore[1]{%
  \def\exam@tmparg{#1}%
  \ifx\exam@tmparg\exam@score@section \exam@secaux
  \else\ifx\exam@tmparg\exam@score@total \exam@totalaux
  \else\ifx\exam@tmparg\exam@score@nowsection \exam@secpts
  \else\ifx\exam@tmparg\exam@score@now \exam@allpts
  \else\ifx\exam@tmparg\exam@score@count \the\value{examqcount}
  \else ??\fi\fi\fi\fi\fi}

%% ==================================================================
%% 4. 试卷信息与接口键
%% ==================================================================
\ExplSyntaxOn
\tl_new:N \l_exam_region_tl
\tl_new:N \l_exam_term_tl
\tl_new:N \l_exam_name_tl
\tl_new:N \l_exam_subject_tl
\tl_new:N \l_exam_date_tl
\tl_new:N \l_exam_notice_tl
\tl_new:N \l_exam_footer_tl
\tl_new:N \l_exam_seal_tl

\keys_define:nn { exam }
  {
    region  .tl_set:N = \l_exam_region_tl,
    term    .tl_set:N = \l_exam_term_tl,
    name    .tl_set:N = \l_exam_name_tl,
    subject .tl_set:N = \l_exam_subject_tl,
    date    .tl_set:N = \l_exam_date_tl,
    notice  .tl_set:N = \l_exam_notice_tl,
    footer  .tl_set:N = \l_exam_footer_tl,
    seal    .tl_set:N = \l_exam_seal_tl,
    fontdir .code:n = {\def\exam@fontdiruser{#1}},
    points  .code:n = {\def\exam@defaultpoints{#1}},
    question-gap .code:n = {\setlength\exam@defaultqgap{#1}\setlength\exam@secqgap{#1}},
    fontset .choice:,
    fontset/fz     .code:n = {\let\exam@fontset\exam@fs@fz},
    fontset/win    .code:n = {\let\exam@fontset\exam@fs@win},
    fontset/fandol .code:n = {\let\exam@fontset\exam@fs@fandol},
    fontset/custom .code:n = {\let\exam@fontset\exam@fs@custom},
    fontset/auto   .code:n = {\let\exam@fontset\exam@fs@auto},
    numbering .choice:,
    numbering/classic .code:n = {\exam@preset@classic},
    numbering/dot     .code:n = {\exam@preset@dot},
    numbering/mixed   .code:n = {\exam@preset@mixed},
    numbering/custom  .code:n = {},
    samepage .choice:,
    samepage/true  .code:n = {\exam@samepagetrue\exam@keepblockstrue\exam@keepheadingstrue},
    samepage/false .code:n = {\exam@samepagefalse\exam@keepblocksfalse\exam@keepheadingsfalse},
    keep-blocks .choice:,
    keep-blocks/true  .code:n = {\exam@keepblockstrue},
    keep-blocks/false .code:n = {\exam@keepblocksfalse},
    keep-headings .choice:,
    keep-headings/true  .code:n = {\exam@keepheadingstrue},
    keep-headings/false .code:n = {\exam@keepheadingsfalse},
    roman .choice:,
    roman/unicode .code:n = {\examromanuni},
    roman/ascii   .code:n = {\examromanascii},
    body-font    .code:n = {\exam@setrole{body}{#1}},
    header-font  .code:n = {\exam@setrole{header}{#1}},
    title-font   .code:n = {\exam@setrole{subject}{#1}},
    subject-font .code:n = {\exam@setrole{subject}{#1}},
    part-font    .code:n = {\exam@setrole{part}{#1}},
    heading-font .code:n = {\exam@setrole{heading}{#1}},
    footer-font  .code:n = {\exam@setrole{footer}{#1}},
    label-font   .code:n = {\exam@setrole{label}{#1}},
    bold-font    .code:n = {\exam@setrole{bold}{#1}},
  }
\NewDocumentCommand \examsetup { m } { \keys_set:nn { exam } {#1} }
\NewDocumentCommand \examvalue { m } { \tl_use:c { l_exam_#1_tl } }
\NewDocumentCommand \examifseal { m m } { \tl_if_empty:NF \l_exam_seal_tl {#1} }
\ExplSyntaxOff

\ExplSyntaxOn
\cs_new_protected:Npn \exam_tracked:n #1
  {
    \bool_set_true:N \l_tmpa_bool
    \tl_map_inline:nn {#1}
      {
        \bool_if:NF \l_tmpa_bool { \hspace{\examtracklen} }
        ##1
        \bool_set_false:N \l_tmpa_bool
      }
  }
\NewDocumentCommand \examtracked { m } { \exam_tracked:n {#1} }
\ExplSyntaxOff

\examsetup{
  region  = 海淀区,
  term    = 2025—2026学年第二学期,
  name    = 期中练习,
  subject = 高三数学,
  date    = {2026. 04},
  footer  = 高三年级（数学）,
  seal    = 数,
  notice  = {本试卷共 \pageref{LastPage} 页，\examscore{total} 分。考试时长 120 分钟。考生务必将答案答在答题卡上，在试卷上作答无效。考试结束后，将本试卷和答题卡一并交回。}
}

\exam@preset@classic

\newcommand\exam@nobreakblock{\ifexam@keepblocks\nobreak\fi}
\newcommand\exam@nobreakhead{\ifexam@keepheadings\nobreak\fi}

%% ==================================================================
%% 5. 卷首 / 部分 / 大题标题
%% ==================================================================
\newcommand\exam@seal[1]{%
  \begin{tikzpicture}[remember picture,overlay]
    \fill ([yshift=-130.56bp]current page.north west)
      rectangle ([xshift=22.32bp,yshift=-147.36bp]current page.north west);
    \node[anchor=center,inner sep=0pt,text=white,
          font=\exam@usefont{seal}\fontsize{12bp}{12bp}\selectfont]
      at ([xshift=11.16bp,yshift=-138.96bp]current page.north west) {#1};
  \end{tikzpicture}%
}

\NewDocumentCommand \makeexamheader {}
  {
    \par
    \vspace*{\exam@headtop}%
    \nointerlineskip
    \hbox to \hsize{\hss\smash{\exam@headerfont
      \examvalue{region}\examvalue{term}\examvalue{name}}\hss}%
    \vspace{\exam@titlesep}\nointerlineskip
    \hbox to \hsize{\hss\smash{\exam@subjectfont\examvalue{subject}}\hss
      \makebox[0pt][r]{\smash{\exam@datefont\examvalue{date}}}}%
    \par
    \vspace{\exam@aftertitle}%
    {\exam@noticefont
     \parindent=20bp \examvalue{notice}\par}%
    \examifseal{\exam@seal{\examvalue{seal}}}{}%
  }

%% 卷末提示（居中，贴版心底）
\NewDocumentCommand \examfinalnote { m }
  {\exam@closeblockforce
   \par\vfill\noindent\hbox to \hsize{\hss{\exam@headingfont #1}\hss}\par}

\newlength\exam@parttop \setlength\exam@parttop{-4.2bp}
\newlength\exam@partw
\newlength\exam@tmpw

%% \exampart*{...}{...} 用于页首（不丢弃段前距）
\NewDocumentCommand \examparttop { m m }
  {
    \exam@closeblockforce
    \exam@startsection
    \par\vspace*{\exam@parttop}%
    \noindent\hbox to \hsize{\hss{\exam@partfont
      \xeCJKsetup{CJKecglue={\hskip 0.9bp}}%
      \exam@usefont{part}#1\exam@usefont{body}#2}\hss}\par\exam@nobreakhead
  }

%% \exampart{第一部分}{（选择题　共40分）}
\NewDocumentCommand \exampart { m m }
  {
    \exam@closeblockforce
    \exam@startsection
    \par\vspace{\exam@beforepart}%
    \noindent\hbox to \hsize{\hss{\exam@partfont
      \xeCJKsetup{CJKecglue={\hskip 0.9bp}}%
      \exam@usefont{part}#1\exam@usefont{body}#2}\hss}\par\exam@nobreakhead
  }

%% \examsection{选择题}{共 10 小题，每小题 4 分，共 \examscore{section} 分。……}
%% 自动生成“一、”，并开始统计本大题分值。
\NewDocumentCommand \examsection { s O{} m m }
  {
    \exam@closeblockforce
    \exam@startsection
    \exam@sectionopts{#2}%
    \par\vspace{\exam@parttosection}%
    \begingroup
      \exam@headingfont
      \settowidth{\exam@partw}{\exam@thelabel{part}}%
      \hangindent=\exam@partw \hangafter=1
      \noindent
      \IfBooleanF{#1}{\makebox[\exam@partw][l]{\exam@thelabel{part}}}%
      #3#4\par\exam@nobreakhead
    \endgroup
    \vspace{\exam@afterheading}\exam@nobreakhead
  }

%% 兼容旧接口：手写“一、选择题……”（不自动编号、不计分界）
\NewDocumentCommand \examheading { O{0bp} m }
  {
    \exam@closeblockforce
    \exam@startsection
    \par\vspace{\exam@parttosection}\vspace{#1}%
    \begingroup
      \exam@headingfont
      \hangindent=\examqindent \hangafter=1
      #2\par\exam@nobreakhead
    \endgroup
    \vspace{\exam@afterheading}\exam@nobreakhead
  }

%% ==================================================================
%% 6. 分页 / 悬挂缩进引擎
%% ==================================================================
\newcommand\exam@closeblockforce{%
  \ifexam@inblock
    \par\penalty0 \endgroup
    \exam@inblockfalse \exam@keepnextfalse
  \fi}
\newcommand\exam@startsection{%
  \setlength\exam@secqgap{\exam@defaultqgap}%
  \exam@insecqfalse
  \exam@secactivetrue
  \ifexam@secstarted\else
    \ifnum\value{examsec}>0 \exam@store@section\fi
    \stepcounter{examsec}%
    \exam@resetsecpoints
    \exam@secstartedtrue
  \fi}
\newcommand\exam@closeblock{%
  \ifexam@inblock
    \ifexam@keepnext
      \ifexam@keepblocks \par\exam@nobreakblock \else \par\penalty0 \fi
    \else \par\penalty0 \fi
    \endgroup
    \exam@inblockfalse \exam@keepnextfalse
  \fi}
\newcommand\exam@maybeqgap{%
  \ifexam@secactive
    \ifexam@insecq
      \ifdim\exam@secqgap>0bp
        \par\edef\exam@qgapglue{\the\exam@secqgap plus 0bp minus \the\exam@secqgap}\vskip\exam@qgapglue\relax
      \fi
    \fi
  \fi
  \exam@insecqtrue}
\newcommand\exam@startblock{%
  \begingroup
  \ifexam@keepblocks
    \interlinepenalty=10000 \clubpenalty=10000 \widowpenalty=10000
    \displaywidowpenalty=10000 \predisplaypenalty=10000
    \postdisplaypenalty=10000
  \fi
  \exam@inblocktrue}

%% \exam@setparshape{首行左缩进}{续行左缩进}{绕排行数}
\newcount\exam@pscount
\newcommand\exam@setparshape[3]{%
  \ifnum#3=0
    \parshape=2
      \dimexpr#1\relax \dimexpr\hsize-#1\relax
      \dimexpr#2\relax \dimexpr\hsize-#2\relax
  \else
    \edef\exam@theps{\the\numexpr#3+1\relax
      \space\the\dimexpr#1\relax
      \space\the\dimexpr\hsize-\exam@curfigw-\examfiggap-#1\relax}%
    \exam@pscount=2
    \loop\ifnum\exam@pscount<\numexpr#3+1\relax
      \edef\exam@theps{\exam@theps
        \space\the\dimexpr#2\relax
        \space\the\dimexpr\hsize-\exam@curfigw-\examfiggap-#2\relax}%
      \advance\exam@pscount\@ne
    \repeat
    \edef\exam@theps{\exam@theps
      \space\the\dimexpr#2\relax
      \space\the\dimexpr\hsize-#2\relax}%
    \expandafter\parshape\exam@theps\relax
  \fi}

%% 固定宽度编号盒；\exam@labbox{level}{label}
\newcommand\exam@labbox[2]{%
  \setlength\exam@tmpw{\exam@curlabw}%
  \edef\exam@tmpa{\csname exam@align@#1\endcsname}%
  \if\exam@tmpa r \makebox[\exam@tmpw][r]{#2}%
  \else\if\exam@tmpa c \makebox[\exam@tmpw][c]{#2}%
  \else \makebox[\exam@tmpw][l]{#2}\fi\fi}

%% ==================================================================
%% 7. 题目
%% ==================================================================
%% \question[<分值>]{题干}
\NewDocumentCommand \question { o m }
  {
    \exam@closeblockforce
    \exam@maybeqgap
    \IfNoValueTF{#1}
      {\exam@addpoints{\exam@defaultpoints}}
      {\exam@addpoints{#1}}%
    \exam@secstartedfalse
    \stepcounter{examq}%
    \stepcounter{examqcount}%
    \exam@startblock
    \par\vspace{\exam@qtop}%
    \setlength\exam@optavail{\hsize}%
    \global\exam@curfigw=\exam@pendfigw
    \global\exam@pendfigw=0bp\relax
    \exam@setlabw{question}%
    \exam@setparshape{\exam@left@question}{\exam@curts}{\exam@figlines}%
    \noindent
    \ifnum\exam@figlines>0 \exam@figplace{\exam@left@question}\fi
    {\exam@labelfont\exam@labbox{question}{\exam@thelabel{question}}}%
    \hspace{\exam@sep@question}%
    {\exam@bodyfont #2}\par
  }

%% \bigquestion{13}{题干}
\NewDocumentCommand \bigquestion { m m }
  {
    \exam@closeblockforce
    \exam@maybeqgap
    \exam@addpoints{#1}%
    \exam@secstartedfalse
    \stepcounter{examq}%
    \stepcounter{examqcount}%
    \exam@startblock
    \par\vspace{\exam@qsep}%
    \setlength\exam@optavail{\hsize}%
    \global\exam@curfigw=\exam@pendfigw
    \global\exam@pendfigw=0bp\relax
    %% 得分行
    \exam@setlabw{question}%
    \exam@setparshape{\exam@left@question}{\exam@curts}{0}%
    \noindent
    {\exam@labelfont\exam@labbox{question}{\exam@thelabel{question}}}%
    \hspace{\exam@sep@question}%
    {\exam@bodyfont （本小题#1分）}\par\exam@nobreakblock
    %% 题干：首行缩进 \examqindent，续行顶格
    \exam@setparshape{\examqindent}{0bp}{\exam@figlines}%
    \noindent
    \ifnum\exam@figlines>0 \exam@figplace{\examqindent}\fi
    {\exam@bodyfont #2}\par
    \exam@keepnexttrue
    \setcounter{examsub}{0}\setcounter{examsubsub}{0}%
  }

%% \subquestion[<续绕行数>]{小问}
\NewDocumentCommand \subquestion { o m }
  {
    \exam@closeblock
    \stepcounter{examsub}%
    \setcounter{examsubsub}{0}%
    \exam@startblock
    \par\vspace{\exam@qtop}%
    \def\exam@subfiglines{0}%
    \IfValueT{#1}{\def\exam@subfiglines{#1}}%
    \exam@setlabw{sub}%
    \exam@setparshape{\exam@left@sub}{\exam@curts}{\exam@subfiglines}%
    \noindent
    \ifnum\exam@subfiglines>0 \exam@figplace{\exam@left@sub}\fi
    {\exam@labelfont\exam@labbox{sub}{\exam@thelabel{sub}}}%
    \hspace{\exam@sep@sub}%
    {\exam@bodyfont #2}\par
  }

%% \subsubquestion{小问的小问}
\NewDocumentCommand \subsubquestion { m }
  {
    \exam@closeblock
    \stepcounter{examsubsub}%
    \exam@startblock
    \par\vspace{\exam@qtop}%
    \exam@setlabw{subsub}%
    \exam@setparshape{\exam@left@subsub}{\exam@curts}{0}%
    \noindent
    {\exam@labelfont\exam@labbox{subsub}{\exam@thelabel{subsub}}}%
    \hspace{\exam@sep@subsub}%
    {\exam@bodyfont #1}\par
  }

%% ==================================================================
%% 8. 选项（两栏）
%% ==================================================================
\newif\ifexam@optsecond
\newcommand\option[2]{%
  \ifexam@optsecond
    \ifdim\exam@optavail<\hsize
      \makebox[0.5\dimexpr\exam@optavail-\exam@optindent\relax][l]{{\exam@bodyfont\exam@tightlabel{#1}#2}}\par\exam@nobreakblock
    \else
      \makebox[\dimexpr\hsize-\exam@optindent-\exam@optcol\relax][l]{{\exam@bodyfont\exam@tightlabel{#1}#2}}\par\exam@nobreakblock
    \fi
    \exam@optsecondfalse
    \ignorespaces
  \else
    \par\vspace{\exam@optrowskip}\noindent\hspace*{\exam@optindent}%
    \ifdim\exam@optavail<\hsize
      \makebox[0.5\dimexpr\exam@optavail-\exam@optindent\relax][l]{{\exam@bodyfont\exam@tightlabel{#1}#2}}%
    \else
      \makebox[\exam@optcol][l]{{\exam@bodyfont\exam@tightlabel{#1}#2}}%
    \fi
    \exam@optsecondtrue
    \ignorespaces
  \fi
}
\newcommand\exam@tightlabel[1]{%
  {\xeCJKsetup{CJKecglue={}}\xeCJKsetup{CJKmath=true}（#1）}}

\NewDocumentEnvironment{options}{O{0bp} O{\exam@optindent} O{\exam@optcol}}
  {\par\begingroup
   \exam@optsecondfalse
   \setlength{\exam@optrowskip}{#1}%
   \setlength{\exam@optindent}{#2}%
   \setlength{\exam@optcol}{#3}%
   \ifdim\exam@curfigw>0bp
     \setlength\exam@optavail{\dimexpr\hsize-\exam@curfigw-\examfiggap\relax}%
   \fi
   \exam@nobreakblock}
  {\par\exam@nobreakblock
   \global\exam@curfigw=0bp\relax
   \setlength\exam@optavail{\hsize}\endgroup}

%% ==================================================================
%% 9. 缩进段 / 表格 / 填空线 / 右侧插图
%% ==================================================================
%% \examindent{左缩进}{续行附加缩进}{内容}
\NewDocumentCommand \examindent { m m m }
  {
    \exam@closeblock
    \par
    \begingroup
      \leftskip=#1\relax \hangindent=#2\relax
      {\exam@bodyfont #3}\par
    \endgroup
  }

\NewDocumentCommand \examansspace { m } { \par\vspace{#1} }

%% \examtable[<左缩进>]{<tabular 代码>}
\newbox\exam@tabbox
\newdimen\exam@tabht
\newdimen\exam@tabdp
\NewDocumentCommand \examtable { O{21.4bp} m }
  {%
    \exam@closeblock
    \par\vspace{\exam@tababove}%
    \begingroup
      \setlength\tabcolsep{0bp}%
      \setbox\exam@tabbox\hbox{#2}%
      \global\exam@tabht=\ht\exam@tabbox
      \global\exam@tabdp=\dp\exam@tabbox
      \noindent\hspace*{#1}%
      \smash{\raisebox{-\exam@tabht}{\box\exam@tabbox}}%
    \endgroup
    \par\vspace{\dimexpr\exam@tabht+\exam@tabdp-8bp\relax}%
  }

%% 填空横线（默认 40bp）
\newcommand\blank[1][40bp]{\rule[-0.5bp]{#1}{0.45bp}}

%% 右侧插图（文字绕排，无浮动）
\newlength\exam@figh
\newbox\exam@figbox
\def\exam@figcode{}
\def\exam@figlines{0}

%% \examfigright[绕排行数]{图宽}{<tikz 代码>}
\NewDocumentCommand \examfigright { O{5} m m }
  {
    \global\exam@pendfigw=#2\relax
    \gdef\exam@figlines{#1}%
    \gdef\exam@figcode{#3}%
  }

%% 在段落起点画出右侧插图（不占行高）
\def\exam@figplace#1{%
  \setbox\exam@figbox\hbox{\exam@figcode}%
  \setlength\exam@figh{\ht\exam@figbox}%
  \smash{\rlap{\kern\dimexpr\hsize-\exam@curfigw-#1\relax
    \raisebox{\dimexpr 8bp-\exam@figh\relax}{\usebox\exam@figbox}}}%
  \gdef\exam@figcode{}%
}

%% ==================================================================
%% 10. 页脚 / 初始化
%% ==================================================================
\pagestyle{fancy}
\fancyhf{}
\renewcommand\headrulewidth{0bp}
\renewcommand\footrulewidth{0bp}
\fancyfoot[C]{%
  \exam@footfont
  \examvalue{footer}\hspace{5.3bp}第\thepage 页（共\pageref{LastPage}页）%
}

\AtBeginDocument{%
  \ifx\exam@fontdiruser\@empty
    \exam@findfontdir
  \else
    \let\exam@fontdir\exam@fontdiruser
  \fi
  \exam@selectfontset
  \setlength\exam@figgap{\examfiggap}%
  \setlength\exam@tababove{\examtababove}%
  \setlength\exam@optindent{\examoptindent}%
  \setlength\exam@optcol{\examoptcol}%
  \songti\exam@bodyfont
  \exam@measurelabels
}

\AtEndDocument{%
  \exam@closeblockforce
  \exam@store@section
  \exam@store@total
}

\endinput
