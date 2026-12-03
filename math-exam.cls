%% math-exam.cls —— 中学数学试卷版式类
%% 版式逆向自2026年海淀一模数学PDF：
%%   页面 185mm × 260mm；正文区 150mm 宽（左右各 17.5mm）；首行基线 57.1bp；
%%   正文 10bp 书宋 / 行距 25.5bp；说明段 10/20；部分标题 12bp（首段加 0.5em 字距）；
%%   主标题 14bp 小标宋、科目 18bp 粗宋、日期 10bp；
%%   题目编号悬挂于左边界外 5bp，续行缩进 20bp；小问（Ⅰ）25.6bp、（ⅰ）47.7bp；
%%   选项两栏：首栏距正文左边界 16.4bp，栏距 209.33bp；填空线 40bp；
%%   题干带右侧插图时，该题选项两栏按剩余宽度等比收窄，图宽不跨题传递；
%%   表格行高 20.4bp；页脚 10bp 楷体「高三年级（数学） 第 X 页（共 Y 页）」。
%%
%% 字体：原卷为方正书宋/黑体/楷体/小标宋/粗宋/细黑一 + Times New Roman。
%% 类选项 fontset=fz|win|fandol|custom 选择字体；fz/win 找不到字体时自动回退，
%% 版式参数不随字体变化；装有方正字体时即为原卷字形。
%%
%% 常用接口：
%%   \examsetup{region=,years=,term=,subject=,date=,notice=,footer=,seal=}
%%   \makeexamheader
%%   \exampart{第一部分}{（选择题　共40分）}    % 页中使用 \examparttop 保留段前距
%%   \examheading{一、选择题共 10 小题，……}
%%   \question{题干} + \begin{options} \option{A}{…} … \end{options}
%%   \bigquestion{13}{题干} + \subquestion[续绕行数]{…} + \subsubquestion{…}
%%   \examindent{左缩进}{续行附加缩进}{内容}  \blank[宽度]
%%   \examtable[左缩进]{<tabular>}   （表前距由 \examtababove 控制，默认 -19bp）
%%   \examfigright[绕排行数]{宽}{<tikz>}   \examfinalnote{…}
%%   插图续绕：图在题干用 \bigquestion/\question（自动绕首段），
%%             后续段落用 \subquestion[<剩余行数>]{…} 继续让开右侧。
%%
%% 可调版式参数（导言区直接 \setlength，单位建议 bp；均不含 @，可直接使用）：
%%   \examfiggap      题干与右侧插图的留白（默认 9bp，只扣文字侧）
%%   \examtababove    表格前间距（默认 -19bp）
%%   \examhang        题号外挂量（默认 5bp）
%%   \examqindent     题干续行缩进（默认 20bp）
%%   \examoptindent   选项首栏缩进（默认 16.4bp）
%%   \examoptcol      选项栏距（默认 209.33bp）
%%   \examtracklen    「第一部分」等部分标题的字距（默认 0bp，字间已有 CJK 间距）
%% 示例：\setlength{\examfiggap}{14bp}
%%
%% 编译：xelatex 两遍（页码与卷首浮层需要第二遍）。
%% ------------------------------------------------------------------
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{math-exam}[2026/12/01 v1.0 数学试卷版式]

\LoadClass[10pt]{article}

%% ---- 字体集选项 -------------------------------------------------
%% fontset=fz     方正书宋/黑体/楷体/小标宋/粗宋/细黑一——原卷字形
%% fontset=win    宋体/黑体/楷体/华文中宋/华文细黑——中文 Windows 常见
%% fontset=fandol TeX Live 自带（任何环境均可编译）
%% fontset=custom 不设置，全部由 \examsetcjk 自行指定
\def\exam@fs@fz{fz}
\def\exam@fs@win{win}
\def\exam@fs@fandol{fandol}
\def\exam@fs@custom{custom}
\DeclareOption{fz}{\let\exam@fontset\exam@fs@fz}
\DeclareOption{win}{\let\exam@fontset\exam@fs@win}
\DeclareOption{fandol}{\let\exam@fontset\exam@fs@fandol}
\DeclareOption{custom}{\let\exam@fontset\exam@fs@custom}
\ExecuteOptions{win}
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

%% ==================================================================
%% 1. 版式参数（单位 bp = PDF 点，与原卷量取值一致）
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

%% 纵向间距（25.5bp 行距之外的附加值）
\newlength\exam@headtop       \setlength\exam@headtop{10.7bp}
\newlength\exam@titlesep      \setlength\exam@titlesep{35.1bp}
\newlength\exam@aftertitle    \setlength\exam@aftertitle{38.8bp}
\newlength\exam@beforepart    \setlength\exam@beforepart{11.4bp}
\newlength\exam@parttosection \setlength\exam@parttosection{6.5bp}
\newlength\exam@afterheading  \setlength\exam@afterheading{1.3bp}
\newlength\exam@qsep       \setlength\exam@qsep{6bp}    % 大题之间的间距
\newlength\exam@qtop          \setlength\exam@qtop{0bp}

%% 横向参数
\newlength\exam@hang          \setlength\exam@hang{5bp}
\newlength\examhang           \setlength\examhang{5bp}      % 公开别名
\newlength\exam@qindent       \setlength\exam@qindent{20bp}
\newlength\examqindent        \setlength\examqindent{20bp}  % 公开别名
\newlength\exam@optavail     \setlength\exam@optavail{\hsize}
\newlength\exam@curfigw      \setlength\exam@curfigw{0bp}    % 当前题生效的图宽
\newlength\exam@pendfigw     \setlength\exam@pendfigw{0bp}   % 下一题待生效的图宽
\newlength\exam@optrowskip     \setlength\exam@optrowskip{0bp}
\newlength\examoptindent   \setlength\examoptindent{16.4bp}   % 公开别名
\newlength\exam@optindent     \setlength\exam@optindent{16.4bp}
\newlength\exam@optcol        \setlength\exam@optcol{209.33bp}
\newlength\examoptcol         \setlength\examoptcol{209.33bp} % 公开别名
\newlength\examtracklen       \setlength\examtracklen{0bp}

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

%% 小写罗马序号是否使用 Unicode（ⅰ U+2170 起）：方正/宋体有此字形，
%% Fandol 缺 ⅰ–ⅸ（大写 Ⅰ–Ⅲ 齐全），故该档改用拉丁 i/ii/iii，避免缺字方框。
%% fontset=custom 时默认走拉丁 i/ii/iii（未知字体最安全），
%% 若自定字体含 ⅰ 等字形，可在导言区调用 \examromanuni 切回。
\newif\ifexam@romanuni
\exam@romanunifalse
\NewDocumentCommand \examromanascii {}  {\exam@romanunifalse}
\NewDocumentCommand \examromanuni  {}  {\exam@romanunitrue}

%% ---- 字体可用性探测（带引号的名字不会触发 TFM 查找，静默返回真假）----
\newcommand\exam@probe[3]{% #1 字体名, #2 可用, #3 不可用
  \IfFontExistsTF{"#1"}{#2}{#3}}
\newcommand\exam@fz@song{FZShuSong-Z01}
\newcommand\exam@fz@hei{FZHei-B01}
\newcommand\exam@fz@kai{FZKai-Z03}
\newcommand\exam@fz@xbs{FZXiaoBiaoSong-B05}
\newcommand\exam@fz@cusong{FZCuSong-B09}
\newcommand\exam@fz@xihei{FZXiHeiI-Z08}
\newcommand\exam@fz@probe{FZShuSong-Z01}

%% fontset=auto：按 方正 → 宋体/黑体 → TeX Live 依次回退
\newcommand\exam@setfonts@fz{%
  \exam@romanunitrue
  \setCJKfamilyfont{song}{\exam@fz@song}%
  \setCJKfamilyfont{hei}{\exam@fz@hei}%
  \setCJKfamilyfont{kai}{\exam@fz@kai}%
  \setCJKfamilyfont{xbs}{\exam@fz@xbs}%
  %% 方正粗宋（FZCuSong-B09）不随 WPS 套装分发；缺失时用书宋加粗代替
  \exam@probe{\exam@fz@cusong}
    {\setCJKfamilyfont{cusong}{\exam@fz@cusong}}%
    {\setCJKfamilyfont{cusong}{\exam@fz@song}[AutoFakeBold=1.0]%
     \PackageWarning{math-exam}{未找到方正粗宋，改用书宋加粗}}%
  \setCJKfamilyfont{xihei}{\exam@fz@xihei}%
}
\newcommand\exam@setfonts@win{%
  \exam@romanunitrue
  \setCJKfamilyfont{song}{SimSun}%
  \setCJKfamilyfont{hei}{SimHei}%
  \setCJKfamilyfont{kai}{KaiTi}%
  \setCJKfamilyfont{xbs}{STZhongsong}%
  \setCJKfamilyfont{cusong}{STZhongsong}[AutoFakeBold=1.0]%
  \setCJKfamilyfont{xihei}{STXihei}%
  \setCJKmainfont{SimSun}%
}
\newcommand\exam@setfonts@fandol{%
  \exam@romanunifalse
  \setCJKfamilyfont{song}{FandolSong-Regular.otf}%
  \setCJKfamilyfont{hei}{FandolHei-Regular.otf}%
  \setCJKfamilyfont{kai}{FandolKai-Regular.otf}%
  \setCJKfamilyfont{xbs}{FandolSong-Regular.otf}[AutoFakeBold=1.4]%
  \setCJKfamilyfont{cusong}{FandolSong-Regular.otf}[AutoFakeBold=2]%
  \setCJKfamilyfont{xihei}{FandolHei-Regular.otf}%
  \setCJKmainfont{FandolSong-Regular.otf}%
}

\ifx\exam@fontset\exam@fs@fz
  \exam@probe{\exam@fz@probe}{\exam@setfonts@fz}{%
    \PackageWarning{math-exam}{未找到方正字体，改用宋体/黑体/楷体}\exam@setfonts@win}
\else\ifx\exam@fontset\exam@fs@win
  \exam@probe{SimSun}{\exam@setfonts@win}{%
    \PackageWarning{math-exam}{未找到宋体，改用 TeX Live 字体}\exam@setfonts@fandol}
\else\ifx\exam@fontset\exam@fs@fandol
  \exam@setfonts@fandol
\fi\fi\fi

%% 罗马数字（Ⅰ Ⅱ …／ⅰ ⅱ …）与带圈数字（①…）按 CJK 字符取字，
%% 否则会落到 Times New Roman 而缺字（显示为方框）。
%% 破折号 U+2014 交由西文字体：中文字体若缺此字会显示为空白，
%% 而 Times 与宋体的破折号同为 1em 宽，原卷亦为 1em。
%% 行首标点挤压会把行首的（、① 等左移约 0.46em，导致选项/小问缩进
%% 比设定值偏左；原卷（InDesign）无此行为，故关闭标点挤压。
\xeCJKsetup{PunctStyle=plain}
\xeCJKDeclareCharClass{Default}{"2014}
\xeCJKDeclareCharClass{CJK}{"2160 -> "217F, "2460 -> "24FF}

\newcommand\songti{\CJKfamily{song}}
\newcommand\heiti{\CJKfamily{hei}}
\newcommand\kaiti{\CJKfamily{kai}}
\newcommand\xiaobiaosong{\CJKfamily{xbs}}
\newcommand\cusong{\CJKfamily{cusong}}
\newcommand\xihei{\CJKfamily{xihei}}

%% 字号 / 行距
\newcommand\exam@bodyfont{\fontsize{10bp}{25.5bp}\selectfont}
\newcommand\exam@noticefont{\fontsize{10bp}{20bp}\selectfont\songti}
\newcommand\exam@titlefont{\fontsize{14bp}{17bp}\selectfont\songti}
\newcommand\exam@subjectfont{\fontsize{18bp}{22bp}\selectfont\xiaobiaosong}
\newcommand\exam@datefont{\fontsize{10bp}{12bp}\selectfont}
\newcommand\exam@partfont{\fontsize{12bp}{14bp}\selectfont}
\newcommand\exam@footfont{\fontsize{10bp}{12bp}\selectfont\kaiti}

%% 公开别名 -> 内部量（用户可只改别名）
\AtBeginDocument{%
  \setlength\exam@figgap{\examfiggap}%
  \setlength\exam@tababove{\examtababove}%
  \setlength\exam@hang{\examhang}%
  \setlength\exam@qindent{\examqindent}%
  \setlength\exam@optcol{\examoptcol}%
  \setlength\exam@optindent{\examoptindent}%
  \songti\exam@bodyfont}

%% ==================================================================
%% 3. 试卷信息（键值接口）
%% ==================================================================
\ExplSyntaxOn
\tl_new:N \l_exam_region_tl
\tl_new:N \l_exam_years_tl
\tl_new:N \l_exam_term_tl
\tl_new:N \l_exam_subject_tl
\tl_new:N \l_exam_date_tl
\tl_new:N \l_exam_notice_tl
\tl_new:N \l_exam_footer_tl
\tl_new:N \l_exam_seal_tl

\keys_define:nn { exam }
  {
    region  .tl_set:N = \l_exam_region_tl,
    years   .tl_set:N = \l_exam_years_tl,
    term    .tl_set:N = \l_exam_term_tl,
    subject .tl_set:N = \l_exam_subject_tl,
    date    .tl_set:N = \l_exam_date_tl,
    notice  .tl_set:N = \l_exam_notice_tl,
    footer  .tl_set:N = \l_exam_footer_tl,
    seal    .tl_set:N = \l_exam_seal_tl,
  }
\NewDocumentCommand \examsetup { m } { \keys_set:nn { exam } {#1} }

%% 取字段内容
\NewDocumentCommand \examvalue { m } { \tl_use:c { l_exam_#1_tl } }
%% \examifseal{非空时执行}{空时执行}
\NewDocumentCommand \examifseal { m m }
  { \tl_if_empty:NF \l_exam_seal_tl {#1} }

%% 字距（「第一部分」四字加宽 0.5em）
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

%% 缺省值（示例卷取值；换卷时在导言区用 \examsetup 覆盖）
\examsetup{
  region  = 海淀区,
  years   = 2025—2026,
  term    = 学年第二学期期中练习,
  subject = 高三数学,
  date    = {2026. 04},
  footer  = 高三年级（数学）,
  seal    = 数,
  notice  = {本试卷共 6 页，150 分。考试时长 120 分钟。考生务必将答案答在答题卡上，在试卷上作答无效。考试结束后，将本试卷和答题卡一并交回。}
}

%% ==================================================================
%% 4. 卷首
%% ==================================================================
\newcommand\exam@seal[1]{%
  \begin{tikzpicture}[remember picture,overlay]
    \fill ([yshift=-130.56bp]current page.north west)
      rectangle ([xshift=22.32bp,yshift=-147.36bp]current page.north west);
    \node[anchor=center,inner sep=0pt,text=white,
          font=\xihei\fontsize{12bp}{12bp}\selectfont]
      at ([xshift=11.16bp,yshift=-138.96bp]current page.north west) {#1};
  \end{tikzpicture}%
}

\NewDocumentCommand \makeexamheader {}
  {
    \par
    \vspace*{\exam@headtop}%
    \nointerlineskip
    \hbox to \hsize{\hss\smash{\exam@titlefont
      \examvalue{region}\examvalue{years}\examvalue{term}}\hss}%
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
  {\par\vfill\noindent\hbox to \hsize{\hss{\exam@bodyfont\heiti #1}\hss}\par}

\newlength\exam@parttop \setlength\exam@parttop{-4.2bp}

%% ==================================================================
%% 5. 部分 / 大题标题
%% ==================================================================
%% \exampart*{...}{...} 用于页首（不丢弃段前距）
\NewDocumentCommand \examparttop { m m }
  {
    \par\vspace*{\exam@parttop}%
    \noindent\hbox to \hsize{\hss{\exam@partfont
      \xeCJKsetup{CJKecglue={\hskip 0.9bp}}%
      \heiti #1\songti #2}\hss}\par
  }

%% \exampart{第一部分}{（选择题　共40分）}
\NewDocumentCommand \exampart { m m }
  {
    \par\vspace{\exam@beforepart}%
    \noindent\hbox to \hsize{\hss{\exam@partfont
      \xeCJKsetup{CJKecglue={\hskip 0.9bp}}%
      \heiti #1\songti #2}\hss}\par
  }

%% \examheading{一、选择题共 10 小题，……}   （黑体，续行缩进 2 字）
\NewDocumentCommand \examheading { O{0bp} m }
  {
    \par\vspace{\exam@parttosection}\vspace{#1}%
    \begingroup
      \exam@bodyfont\heiti
      \hangindent=\exam@qindent \hangafter=1
      #2\par
      \vspace{\exam@afterheading}%
    \endgroup
  }

%% ==================================================================
%% 6. 题目
%% ==================================================================
\newcounter{examq}
\newcounter{examsub}
\newcounter{examsubsub}
\newlength\exam@lw

%% 编号标签：全角括号内不插入中西文间距（与原卷一致）
\newcommand\exam@tightlab[1]{{%
  \xeCJKsetup{CJKecglue={}}%
  \xeCJKsetup{CJKmath=true}%
  （#1）}}

\newcommand\exam@Roman[1]{%
  \ifcase#1\or Ⅰ\or Ⅱ\or Ⅲ\or Ⅳ\or Ⅴ\or Ⅵ\or Ⅶ\or Ⅷ\fi}
%% 小写罗马序号：方正/宋体含 U+2170 起字形；Fandol 缺 ⅰ–ⅸ，
%% 故按字体档位决定用 Unicode 小写罗马字还是拉丁 i/ii/iii，避免缺字方框。
\newcommand\exam@roman[1]{%
  \ifexam@romanuni
    \ifcase#1\or ⅰ\or ⅱ\or ⅲ\or ⅳ\or ⅴ\or ⅵ\or ⅶ\or ⅷ\fi
  \else
    \ifcase#1\or i\or ii\or iii\or iv\or v\or vi\or vii\or viii\fi
  \fi}

%% 选择题 / 填空题题干：编号外挂 5bp，续行与编号右端对齐
\newcommand\question[1]{%
  \par\vspace{\exam@qtop}%
  \setlength\exam@optavail{\hsize}%
  \global\exam@curfigw=\exam@pendfigw
  \global\exam@pendfigw=0bp\relax
  \stepcounter{examq}%
  \settowidth{\exam@lw}{\exam@tightlab{\arabic{examq}}}%
  \begingroup
    \parindent=0bp
    \ifx\exam@figcode\@empty
      \hangindent=\dimexpr\exam@lw-\exam@hang\relax
      \hangafter=1
      \noindent\hspace*{-\exam@hang}\exam@tightlab{\arabic{examq}}#1\par
    \else
      %% 首行 0bp（题号外挂），续行回到题号右端；图示紧贴版心右侧
      \exam@psx{\exam@figlines}{\dimexpr\exam@lw-\exam@hang\relax}{0bp}%
      \noindent\exam@figplace{0bp}\hspace*{-\exam@hang}\exam@tightlab{\arabic{examq}}#1\par
    \fi
  \endgroup
  \setcounter{examsub}{0}\setcounter{examsubsub}{0}%
}

%% 选项：两栏，一行两问
\newif\ifexam@optsecond
\newcommand\option[2]{%
  \ifexam@optsecond
    \ifdim\exam@optavail<\hsize
      \makebox[0.5\dimexpr\exam@optavail-\exam@optindent\relax][l]{\exam@tightlab{#1}#2}\par
    \else
      \makebox[\dimexpr\hsize-\exam@optindent-\exam@optcol\relax][l]{\exam@tightlab{#1}#2}\par
    \fi
    \exam@optsecondfalse
    \ignorespaces
  \else
    \par\vspace{\exam@optrowskip}\noindent\hspace*{\exam@optindent}%
    \ifdim\exam@optavail<\hsize
      \makebox[0.5\dimexpr\exam@optavail-\exam@optindent\relax][l]{\exam@tightlab{#1}#2}%
    \else
      \makebox[\exam@optcol][l]{\exam@tightlab{#1}#2}%
    \fi
    \exam@optsecondtrue
    \ignorespaces
  \fi
}
%% \begin{options}[<行间附加距>]：原卷第 1 页各选项行间距为 30bp，用 [4.5bp] 复现
%% 选项两栏；若题干带插图（\examfigright），选项行同样让开右侧图区
\NewDocumentEnvironment{options}{O{0bp} O{\exam@optindent} O{\exam@optcol}}
  {\par\begingroup\exam@optsecondfalse\setlength{\exam@optrowskip}{#1}%
   \setlength{\exam@optindent}{#2}\setlength{\exam@optcol}{#3}%
   \ifdim\exam@curfigw>0bp
     \setlength\exam@optavail{\dimexpr\hsize-\exam@curfigw-\exam@figgap\relax}%
   \fi}
  {\par\vspace{\exam@optrowskip}%
   \global\exam@curfigw=0bp\relax\setlength\exam@optavail{\hsize}\endgroup}

%% 解答题：\bigquestion{13}{题干}
\newcommand\bigquestion[2]{%
  \par\vspace{\exam@qsep}\setlength\exam@optavail{\hsize}%
  \global\exam@curfigw=\exam@pendfigw
  \global\exam@pendfigw=0bp\relax%
  \stepcounter{examq}%
  \noindent\exam@tightlab{\arabic{examq}}（本小题#1分）\par
  \begingroup
    \parindent=\exam@qindent
    \ifx\exam@figcode\@empty
      #2\par
    \else
      %% 首行缩进 \exam@qindent、续行回到版心；图示紧贴版心右侧
      \exam@psx{\exam@figlines}{0bp}{0bp}%
      \exam@figplace{0bp}#2\par
    \fi
  \endgroup
  \setcounter{examsub}{0}\setcounter{examsubsub}{0}%
}

%% 一道大题结束后的答题留白（作者按需在最后一个小问后调用）
\NewDocumentCommand \examansspace { m } { \par\vspace{#1} }

%% 小问：（Ⅰ）（Ⅱ）……
\newcommand\subquestion[2][]{%
  \par\vspace{\exam@qtop}%
  \stepcounter{examsub}\setcounter{examsubsub}{0}%
  \settowidth{\exam@lw}{\exam@tightlab{\exam@Roman{\value{examsub}}}}%
  \begingroup
    \parindent=0bp
    \ifx\relax#1\relax
      \hangindent=\dimexpr\exam@lw-\exam@hang\relax
      \hangafter=1
    \else
      \exam@ps{#1}{\dimexpr\exam@lw-\exam@hang\relax}%
    \fi
    \noindent\hspace*{-\exam@hang}\exam@tightlab{\exam@Roman{\value{examsub}}}#2\par
  \endgroup
}

%% 小问中的小问：（ⅰ）（ⅱ）……
\newcommand\subsubquestion[1]{%
  \par\vspace{\exam@qtop}%
  \stepcounter{examsubsub}%
  \settowidth{\exam@lw}{\exam@tightlab{\exam@roman{\value{examsubsub}}}}%
  \begingroup
    \parindent=0bp
    \leftskip=\exam@qindent
    \hangindent=\dimexpr\exam@lw-\exam@hang\relax
    \hangafter=1
    \noindent\exam@tightlab{\exam@roman{\value{examsubsub}}}#1\par
  \endgroup
}

%% 缩进段落（条件①②③、注、结论序号、表格后的说明）
%% \examindent{左缩进}{续行附加缩进}{内容}
\NewDocumentCommand \examindent { m m m }
  {
    \par
    \begingroup
      \leftskip=#1\relax \hangindent=#2\relax
      #3\par
    \endgroup
  }

%% 表格：独立成块，不影响行距模型
%% \examtable[<左缩进>]{<tabular 代码>}
\newbox\exam@tabbox
\newdimen\exam@tabht
\newdimen\exam@tabdp
\newlength\exam@tababove \setlength\exam@tababove{-19bp}
\newlength\examtababove  \setlength\examtababove{-19bp}   % 公开别名
\NewDocumentCommand \examtable { O{21.4bp} m }
  {%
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
%% \examfigright[绕排行数]{图宽}{<tikz 代码>}
\newlength\exam@figgap      \setlength\exam@figgap{9bp}    % 文字与图之间的留白
\newlength\examfiggap       \setlength\examfiggap{9bp}     % 公开别名
\newlength\exam@figw
\newlength\exam@figh
\newbox\exam@figbox
\def\exam@figcode{}
\def\exam@figlines{0}
\NewDocumentCommand \examfigright { O{5} m m }
  {
    \setlength\exam@figw{#2}%
    \global\exam@pendfigw=#2\relax
    \gdef\exam@figlines{#1}%
    \gdef\exam@figcode{#3}%
  }



%% 依据绕排行数生成 \parshape：#1 行数，#2 续行缩进，#3 首行缩进（缺省 0bp）
\newcount\exam@psi
\newlength\exam@figindent
\newlength\exam@figfirst
\def\exam@ps#1#2{\exam@psx{#1}{#2}{0bp}}
\def\exam@psx#1#2#3{%
  \setlength\exam@figindent{#2}%
  \setlength\exam@figfirst{#3}%
  \edef\exam@theps{\the\numexpr#1+1\relax}%
  \edef\exam@theps{\exam@theps\space
     \the\exam@figfirst\space
     \the\dimexpr\hsize-\exam@figw-\exam@figgap-\exam@figfirst\relax}%
  \exam@psi=2
  \loop\ifnum\exam@psi<\numexpr#1+1\relax
    \edef\exam@theps{\exam@theps\space
       \the\dimexpr\exam@figindent\relax\space
       \the\dimexpr\hsize-\exam@figw-\exam@figgap-\exam@figindent\relax}%
    \advance\exam@psi by 1
  \repeat
  \edef\exam@theps{\exam@theps\space
     \the\dimexpr\exam@figindent\relax\space
     \the\dimexpr\hsize-\exam@figindent\relax}%
  \expandafter\parshape\exam@theps\relax
}

%% 在段落起点画出右侧插图（不占行高）
\def\exam@figplace#1{%
  \setbox\exam@figbox\hbox{\exam@figcode}%
  \setlength\exam@figh{\ht\exam@figbox}%
  \smash{\rlap{\kern\dimexpr\hsize-\exam@figw-#1\relax
    \raisebox{\dimexpr 8bp-\exam@figh\relax}{\usebox\exam@figbox}}}%
  \gdef\exam@figcode{}%
}

%% ==================================================================
%% 7. 页脚
%% ==================================================================
\pagestyle{fancy}
\fancyhf{}
\renewcommand\headrulewidth{0bp}
\renewcommand\footrulewidth{0bp}
\fancyfoot[C]{%
  \exam@footfont
  \examvalue{footer}\hspace{5.3bp}第\thepage 页（共\pageref{LastPage}页）%
}

\endinput
