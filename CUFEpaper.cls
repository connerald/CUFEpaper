%% CUFEpaper.cls
%% Copyright 2025 Connerald
%
% This work may be distributed and/or modified under the
% conditions of the LaTeX Project Public License, either version 1.3
% of this license or (at your option) any later version.
% The latest version of this license is in
%   https://www.latex-project.org/lppl.txt
% and version 1.3c or later is part of all distributions of LaTeX
% version 2008 or later.
%
% This work has the LPPL maintenance status `maintained'.
% 
% The Current Maintainer of this work is Connerald.
%
% This work consists of the files CUFEpaper.tex and CUFEpaper.cls
% and the derived file CUFEpaper.pdf.

% 本模板遵循 LaTeX Project Public License (LPPL)，允许自由使用、分发和修改，但请保留本版权声明。
% 本模板按“原样”提供，不附带任何明示或暗示的担保，包括但不限于适销性或特定用途适用性的担保。使用本模板所产生的任何后果，作者不承担任何责任。

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{CUFEpaper}[2025/05/08 CUFE Paper Class]
\LoadClass[12pt,a4paper,fontset=none]{ctexart}
\RequirePackage[heading=true]{ctex}  % 中文支持
\RequirePackage[top=2.54cm, bottom=2.54cm, left=2.5cm, right=2.5cm]{geometry} % 页边距
\RequirePackage{graphicx} % 插图支持
\RequirePackage{titlesec} % 控制标题格式
\RequirePackage{zhnumber} % 中文数字支持
\RequirePackage{titletoc} % 控制目录格式
\RequirePackage{fancyhdr} % 页眉页脚
\RequirePackage{amsmath} % 数学公式支持
\RequirePackage{amsfonts} % 数学字体支持
\RequirePackage{amssymb} % 数学符号支持
\RequirePackage{setspace} % 行距设置
\RequirePackage{perpage} % 脚注按实际分页重新编号
\RequirePackage{hyperref} % 在 setspace 之后加载，以保留脚注的链接目标
\RequirePackage{float} % 浮动体支持
\RequirePackage{tabularx} % 表格支持
\RequirePackage{makecell} % 表格单元格支持
\RequirePackage{nameref} % 引用标题名称
\RequirePackage{listings} % 代码高亮支持
\RequirePackage{xcolor} % 颜色支持
\RequirePackage[
  backend=biber,
  style=gb7714-2015ay,
  sorting=none,
  gbalign=left,
  gbcitelabel=parensqj
]{biblatex} % 作者-年份制引文，编号制参考文献
\addbibresource{bib/references.bib} % 指定参考文献数据库文件

% 毕业论文规范第 7 页：两人并列，三人及以上只列首位，同作者同年的 a、b 由 Biber 生成。
\let\CUFE@originalmaxcitenames\blx@maxcitenames
\ExecuteBibliographyOptions{maxcitenames=2,mincitenames=1,uniquelist=false}
% 国标样式的 languageid 保存文献语种（中文条目的 langid 也可能是 english）。
\newcommand*\CUFE@ifchinesecite{\iffieldequalstr{languageid}{chinese}}
\newcommand*\CUFE@citecomma{\CUFE@ifchinesecite{，}{\addcomma\space}}
% 中文文献可同时有汉字姓名和拉丁字母姓名，按当前作者书写其全名。
\ExplSyntaxOn
\cs_new_protected:Npn \CUFE@ifhanfamily
  { \exp_args:NnV \regex_match:nnTF { [\x{3400}-\x{9FFF}\x{F900}-\x{FAFF}\x{20000}-\x{323AF}] } \namepartfamily }
\ExplSyntaxOff
\DeclareNameFormat{CUFElabelname}{%
  \ifboolexpr{test {\CUFE@ifchinesecite} and not test {\CUFE@ifhanfamily}}
    {\usebibmacro{name:given-family}
       {\namepartfamily}{\namepartgiven}{\namepartprefix}{\namepartsuffix}}
    {\usebibmacro{name:family}{\namepartfamily\CUFE@ifchinesecite{\namepartgiven}{}}
       {\namepartgiven}{\namepartprefix}{\namepartsuffix}}%
  \usebibmacro{name:andothers}}
\DeclareDelimFormat[cite,parencite]{finalnamedelim}{\CUFE@ifchinesecite{、}{\addspace and\space}}
\DeclareDelimFormat[cite,parencite]{andothersdelim}{\CUFE@ifchinesecite{}{\addspace}}
\DeclareDelimFormat[cite,parencite]{strandothersdelim}{\CUFE@ifchinesecite{等}{\bibstring{andothers}}}
\DeclareDelimFormat[cite,parencite]{nameyeardelim}{\CUFE@citecomma}
\DeclareDelimFormat[textcite]{finalnamedelim}{和}
\DeclareDelimFormat[textcite]{andothersdelim}{}
\DeclareDelimFormat[textcite]{strandothersdelim}{等}
\DeclareDelimFormat[textcite]{nameyeardelim}{}
\DeclareDelimFormat[cite,parencite,textcite]{postnotedelim}{\CUFE@citecomma}
\DeclareFieldFormat{CUFEpages}{\mknormrange{#1}}
% 只在正文作者—年份命令中切换姓名、引文页码与分隔符。
\AtEveryCite{%
  \ifnum\blx@maxcitenames=2\relax
    \let\blx@maxcitenames\CUFE@originalmaxcitenames
    \defcounter{maxnames}{\blx@maxcitenames}%
  \fi}
\AtEveryCitekey{%
  \ifboolexpr{test {\ifdefstring{\blx@delimcontext}{cite}} or
              test {\ifdefstring{\blx@delimcontext}{parencite}} or
              test {\ifdefstring{\blx@delimcontext}{textcite}}}
    {\defcounter{maxnames}{2}%
     \DeclareNameAlias{labelname}{CUFElabelname}%
     \iftoggle{blx@volcite}{}{\DeclareFieldAlias{postnote}{CUFEpages}}%
     \def\multicitedelim{；}%
     \def\textcitedelim{\iffinalcitedelim{和}{、}}%
     \def\compcitedelim{；}\let\compextradelim\compcitedelim
     \letbibmacro{cite:extradate}{cite:labeldate+extradate}}
    {}}

% 每篇并引的文献保留完整的作者和年份（包括 2010a、2010b），共用一对括号。
\newcommand*\CUFE@declareparencommand[1]{%
  \DeclareCiteCommand{#1}[\mkbiboutparens]
    {\usebibmacro{cite:init}\usebibmacro{prenote}}
    {\usebibmacro{citeindex}\usebibmacro{cite:reinit}\usebibmacro{cite}}
    {}{\usebibmacro{postnote}}}
\CUFE@declareparencommand{\cite}
\CUFE@declareparencommand{\parencite}
\DeclareMultiCiteCommand{\CUFE@parencites}[\mkbiboutparens]{\parencite}{；}
% 原有带星命令只列年份，沿用 biblatex 自己的分隔符和括号。
\let\CUFE@originalcites\cites
\let\CUFE@originalparencites\parencites
\renewrobustcmd*{\cites}{\@ifstar{\CUFE@originalcites*}{\CUFE@parencites}}
\renewrobustcmd*{\parencites}{\@ifstar{\CUFE@originalparencites*}{\CUFE@parencites}}

% 正文与中文字体切换命令共用同一组项目字体。
\renewcommand{\CJKrmdefault}{zhsong}
\renewcommand{\CJKsfdefault}{zhhei}
\renewcommand{\CJKttdefault}{zhsong}
\setCJKmainfont[Path=fonts/, FontIndex=0, AutoFakeBold=3]{simsun.ttc}
\setCJKsansfont[Path=fonts/]{simhei.ttf}
\setCJKfamilyfont{zhkai}[Path=fonts/]{simkai.ttf}
\providecommand{\songti}{\CJKfamily{zhsong}}
\providecommand{\heiti}{\CJKfamily{zhhei}}
\providecommand{\kaishu}{\CJKfamily{zhkai}}
\setmainfont[
    Path=fonts/,
    BoldFont=timesbd.ttf,
    ItalicFont=timesi.ttf,
    BoldItalicFont=timesbi.ttf
]{times.ttf}
\newfontfamily\CUFEcoverlatin[Path=fonts/]{simkai.ttf}
\newfontfamily\CUFE@songlatin[Path=fonts/, FontIndex=0, AutoFakeBold=3, AutoFakeSlant]{simsun.ttc}
% ① 至 ⑩ 由当前中文字体排印。
\xeCJKDeclareCharClass{CJK}{"2460 -> "2469}

% 正文沿用上标链接，页底注文以同一注号顶格起排。
\MakePerPage{footnote}
\renewcommand*\thefootnote{%
  \ifnum\value{footnote}>10
    \protect\textcircled{\protect\resizebox{.65em}{!}{\arabic{footnote}}}%
  \else
    \Uchar\numexpr"245F+\value{footnote}\relax
  \fi}
\renewcommand\@makefntext[1]{%
  \normalfont\songti\CUFE@songlatin\linespread{1}\zihao{5}%
  \parindent=0pt\interfootnotelinepenalty=\@M
  \noindent\@thefnmark\enspace#1}
% minipage 的局部注文沿用按栏宽计算的分隔线。
\let\CUFE@minipagerule\footnoterule
\AddToHook{env/minipage/begin}{\let\footnoterule\CUFE@minipagerule}
\renewcommand*\footnoterule{%
  \kern-3pt\hrule width .25\paperwidth height .4pt\kern2.6pt}

% 带出处的图表就地排版。将整块内容与页脚插入项放在同一行，避免页末分离。
\newsavebox\CUFE@sourcemark
\newbox\CUFE@sourceinsert
\newenvironment{sourcedisplay}[2]{%
  \par\addvspace{\intextsep}\noindent
  % 同时生成注号、链接和注文，以免图表内部的脚注改写链接目标。
  \sbox\CUFE@sourcemark{\footnotemark}%
  \setbox\CUFE@sourceinsert=\vbox{\footnotetext{#2}}%
  \begin{minipage}{\linewidth}%
  \def\@captype{#1}%
}{%
  \end{minipage}\vadjust{\unvbox\CUFE@sourceinsert}\par\addvspace{\intextsep}}
% 标题可能先测宽再排版；重复使用同一上标，目录只收录题名。
\newcommand*\sourcecaption[1]{\caption[#1]{#1\usebox\CUFE@sourcemark}}

\pagestyle{plain} % 只显示页码，不显示页眉

% 超链接设置
\hypersetup{
    plainpages=true,
    colorlinks=true,
    linkcolor=black,
    citecolor=black,
    urlcolor=black
}

% Setter命令和默认值
\newcommand\term[1]{\def\@term{#1}}
\newcommand\course[1]{\def\@course{#1}}
\newcommand\code[1]{\def\@code{#1}}
\newcommand\teacher[1]{\def\@teacher{#1}}
\newcommand\name[1]{\def\@name{#1}}
\newcommand\stuid[1]{\def\@stuid{#1}}
\newcommand\class[1]{\def\@class{#1}}
\newcommand\score[1]{\def\@score{#1}}
\newcommand\grader[1]{\def\@grader{#1}}
\newcommand\papertitle[1]{\def\@papertitle{#1}}

% 功能：定宽下划线，内容居中，防止内容向左溢出
\def\CenterUnderlineBox[#1]#2{\underline{\hbox to #1{\hfil#2\hfil}}}

% Word 的 22 磅对应 22bp。先选字号，再固定普通段落的基线距离。
\newdimen\CUFE@line
\CUFE@line=22bp
\newcommand*\CUFEfixedleading{%
  \linespread{1}\fontsize{\f@size}{\CUFE@line}\selectfont}

% 编号的独立公式用于后文引用，公式与正文之间各空一行。
\renewcommand*\tagform@[1]{\maketag@@@{（\ignorespaces#1\unskip\@@italiccorr）}}
\newcommand*\CUFE@equationspacing{%
  \abovedisplayskip=\CUFE@line
  \belowdisplayskip=\CUFE@line
  \abovedisplayshortskip=\CUFE@line
  \belowdisplayshortskip=\CUFE@line}
\newcommand*\CUFE@numbereddisplay[1]{\AddToHook{env/#1/begin}{\CUFE@equationspacing}}
\forcsvlist{\CUFE@numbereddisplay}{equation,align,alignat,xalignat,flalign,gather,multline,eqnarray}
\AddToHook{begindocument/end}{%
  \let\CUFE@originalstretch\baselinestretch
  \AddToHook{cmd/normalsize/after}{\CUFEfixedleading}%
  \CUFEfixedleading}

% 图表整体与正文之间留一行，适用于就地、页顶和页底浮动体。
\setlength{\intextsep}{\CUFE@line}
\setlength{\textfloatsep}{\CUFE@line}
\setlength{\dbltextfloatsep}{\CUFE@line}

% === 中文 section 标题设置 ===
\ctexset{
  section = {
    format = {\zihao{4}\bfseries\CUFEfixedleading\centering},
    name = {,、},           % “一、”
    aftername={\hspace{0pt}},
    number = \chinese{section}
  },
  subsection = {
    format = {\zihao{-4}\bfseries\CUFEfixedleading},
    name = {（,）},         % “（一）”
    aftername={\hspace{0pt}},
    number = \chinese{subsection},
    indent = 2em
  },
  subsubsection = {
    format = {\zihao{-4}\CUFEfixedleading},
    name = {},
    aftername={\hspace{0.5em}},
    number = {\arabic{subsubsection}.}, % “1.”
    indent = 2em
  }
}
\titlespacing{\section}{0pt}{\CUFE@line}{\CUFE@line}
\titlespacing{\subsection}{2em}{0pt}{0pt}
\titlespacing{\subsubsection}{2em}{0pt}{0pt}
% 四、五级标题保留原来的缩进和同行间距，只取消标题前的额外空白。
\titlespacing{\paragraph}{0pt}{0pt}{1em}
\titlespacing{\subparagraph}{\parindent}{0pt}{1em}

% 封面
\newcommand{\makecover}{%
  \begin{titlepage}
    \linespread{\CUFE@originalstretch}\selectfont
    \centering
    {\songti\fontsize{14pt}{22pt}\selectfont
      \vspace*{2\baselineskip}
      \includegraphics[width=0.65\textwidth]{figures/logo/school_logo.png}\par
    } % 这里完全参照中央财经大学课程论文、报告、案例分析考核封面
    % 考核封面的中西文填写栏均用楷体四号。
    {\kaishu\CUFEcoverlatin\fontsize{14pt}{18pt}\selectfont
      \vspace{1\baselineskip}
      \renewcommand{\baselinestretch}{2.0}\selectfont
      学年学期：\CenterUnderlineBox[8cm]{\@term}\\
      课程名称：\CenterUnderlineBox[8cm]{\@course}\\
      课程代码：\CenterUnderlineBox[8cm]{\@code}\\
      任课教师：\CenterUnderlineBox[8cm]{\@teacher}\\
      姓\hspace{2em}名：\CenterUnderlineBox[8cm]{\@name}\\
      学\hspace{2em}号：\CenterUnderlineBox[8cm]{\@stuid}\\
      班\hspace{2em}级：\CenterUnderlineBox[8cm]{\@class}\\
      \vspace{1\baselineskip}
      总\hspace{2em}分：\CenterUnderlineBox[8cm]{\@score}\\
      评\hspace{1ex}分\hspace{1ex}人：\CenterUnderlineBox[8cm]{\@grader}\\
    }
  \end{titlepage}
}

% 独立标题的末行和下文首行之间留一个空行。
\newcommand*\CUFE@centeredheading[2]{%
  \par{\centering #1\CUFEfixedleading #2\par}%
  \addvspace{\CUFE@line}}

% 只重置印刷页码。保留 page 计数器，既有 PDF 页面和章节链接仍指向原页。
\newcount\CUFE@pageoffset
\newcommand*\CUFE@restartpages{%
  \clearpage
  \CUFE@pageoffset=\numexpr\c@page-1\relax
  \renewcommand*\thepage{\number\numexpr\c@page-\CUFE@pageoffset\relax}}

\newcommand*\makepapertitle{%
  \CUFE@restartpages
  \CUFE@centeredheading{\zihao{-3}\bfseries}{\@papertitle}}

\renewenvironment{abstract}{%
  \CUFEfixedleading
  {\centering\heiti\zihao{2}\CUFEfixedleading \@papertitle\par}%
  % 题名至“内容摘要”沿用旧模板的 1.5 cm 留白和三号标题字行。
  \vspace{1.5cm}%
  {\centering\linespread{\CUFE@originalstretch}\zihao{3}\bfseries 内\quad 容\quad 摘\quad 要\par}%
  \addvspace{\CUFE@line}%
}{\par}

% 中文关键词之后空一行接排英文摘要，较长的摘要自然续页。
\newcommand{\makeenabstract}[2]{%
  \par\addvspace{\CUFE@line}%
  {\rmfamily\zihao{-4}\CUFEfixedleading
    \CUFE@centeredheading{\bfseries}{ABSTRACT}%
    #1\par
    \textbf{KEY WORDS:} #2\par
  }
}

% 目录页设置
\ctexset{
  contentsname = {\zihao{3}\bfseries\CUFEfixedleading 目\qquad 录},
  tocdepth = {2}, % 目录深度 显示到二级标题
}
\AddToHook{cmd/tableofcontents/before}{\CUFE@restartpages}

% 整条目录（包括点线和页码）使用宋体四号，一级加粗。
\titlecontents{section}[0pt]{\addvspace{0pt}\filright\songti\CUFE@songlatin\zihao{4}\bfseries\CUFEfixedleading}%
  {\contentspush{\thecontentslabel\ }}{}{\titlerule*[6pt]{·}\contentspage}

% 二级标题目录样式
\titlecontents{subsection}[2em]{\addvspace{0pt}\filright\songti\CUFE@songlatin\zihao{4}\CUFEfixedleading}%
  {\contentspush{\thecontentslabel\ }}{}{\titlerule*[6pt]{·}\contentspage}

% 条目内和相邻条目之间的行距均为 22 磅。
\renewcommand*\bibfont{\normalfont\normalsize\CUFEfixedleading}
\setlength{\bibitemsep}{0pt}

% 参考文献页设置
\ctexset{bibname = 参考文献}

% 只在文末调整期刊、电子文献的日期位置，沿用原样式的作者、载体和卷期页码。
\newcommand*\CUFE@ifjournal{\ifboolexpr{test {\ifentrytype{article}} and
                                         not test {\iffieldequalstr{entrysubtype}{news}}}}
\newcommand*\CUFE@onlinebibmacro[2]{%
  \letbibmacro{CUFE:original:#1}{#1}%
  \renewbibmacro*{#1}{\ifentrytype{online}{#2}{\usebibmacro{CUFE:original:#1}}}}
\AtBeginBibliography{%
  \renewcommand*\finentrypunct{．}%
  \letbibmacro{CUFE:author-year}{date+extradate}%
  \renewbibmacro*{date+extradate}{%
    \CUFE@ifjournal{}{\ifentrytype{online}{}{\usebibmacro{CUFE:author-year}}}}%
  \letbibmacro{CUFE:issue-date}{issue+date}%
  \renewbibmacro*{issue+date}{%
    \CUFE@ifjournal
      {\setunit*{\addcomma\space}%
       \iftoggle{bbx:gbstrict}{}{\printfield{issue}\setunit*{\addspace}}%
       \usebibmacro{CUFE:author-year}}
      {\usebibmacro{CUFE:issue-date}}}%
  \CUFE@onlinebibmacro{date}{}%
  \CUFE@onlinebibmacro{modifydate}{}%
  \CUFE@onlinebibmacro{url+urldate}{%
    \usebibmacro{CUFE:original:url+urldate}%
    \setunit*{\addcomma\space}\mkdaterangeiso{}%
    \setunit*{\addcomma\space}\mkdaterangeiso{event}%
    % 完整日期保持可读，同作者同年时另列与正文相同的年份标识。
    \iffieldundef{extradate}{}{\setunit{\addspace}\printtext[parens]{\printlabeldateextra}}}}

\newcommand*\CUFE@bibheading[1]{%
  \par\addvspace{2\CUFE@line}%
  \section*{#1}}
\defbibheading{bibliography}[\bibname]{\CUFE@bibheading{#1}}
\defbibheading{bibintoc}[\bibname]{%
  \CUFE@bibheading{\phantomsection#1}%
  \addcontentsline{toc}{section}{#1}}
