%% CUFEthesis.cls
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
% This work consists of the files CUFEthesis.tex and CUFEthesis.cls
% and the derived file CUFEthesis.pdf.

% 本模板遵循 LaTeX Project Public License (LPPL)，允许自由使用、分发和修改，但请保留本版权声明。
% 本模板按“原样”提供，不附带任何明示或暗示的担保，包括但不限于适销性或特定用途适用性的担保。使用本模板所产生的任何后果，作者不承担任何责任。

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{CUFEthesis}[2026/12/02 CUFE Undergraduate Thesis Class]
\LoadClass[zihao=-4,a4paper,fontset=none]{ctexart}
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
\RequirePackage{float} % 在 hyperref 之前加载，以保留图表题名的链接目标
\RequirePackage{hyperref} % 在 setspace 之后加载，以保留脚注的链接目标
\RequirePackage{tabularx} % 表格支持
\RequirePackage{makecell} % 表格单元格支持
\RequirePackage{nameref} % 引用标题名称
\RequirePackage{listings} % 代码高亮支持
\RequirePackage{xcolor} % 颜色支持
\RequirePackage[
  backend=biber,
  bibstyle=gb7714-2015,
  citestyle=gb7714-2015ay,
  sorting=gb7714-2015,
  sortlocale=zh__pinyin,
  gbnamefmt=lowercase,
  gbalign=left,
  gbcitelabel=parensqj
]{biblatex} % 作者-年份制引文，编号制参考文献
\addbibresource{bib/thesis-references.bib} % 指定参考文献数据库文件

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
\providecommand{\songti}{\CJKfamily{zhsong}}
\providecommand{\heiti}{\CJKfamily{zhhei}}
\setmainfont[
    Path=fonts/,
    BoldFont=timesbd.ttf,
    ItalicFont=timesi.ttf,
    BoldItalicFont=timesbi.ttf
]{times.ttf}
\RequirePackage{mathfont}
\AtBeginDocument{%
  \mathfont[upper,lower,greekupper,greeklower,digits]{\rmdefault}}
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

% 题号与题名之间留两个汉字宽。题名与图表在同一块内分页。
\long\def\@makecaption#1#2{%
  \par{\centering\songti\zihao{5}\CUFEfixedleading
       #1\hspace{2em}#2\par}}
% longtable 另排表题，默认在表号后加冒号。沿用普通表题的间距，
% 保留长表的栏宽设置和 \caption* 的无编号行为。
\AddToHook{package/longtable/after}{%
  \renewcommand*\LT@makecaption[3]{%
    \LT@mcol\LT@cols c{\hbox to\z@{\hss
      \parbox[t]\LTcapwidth{\centering\songti\zihao{5}\CUFEfixedleading
        #1{#2\hspace{2em}}#3\par}%
      \hss}}}}
\newenvironment{sourcedisplay}[2]{%
  \par\addvspace{\intextsep}\noindent
  \begin{minipage}{\linewidth}%
  \def\@captype{#1}\def\CUFE@source{#2}%
}{%
  \par
  \ifx\CUFE@source\@empty\else
    {\raggedright\songti\zihao{5}\CUFEfixedleading\CUFE@source\par}%
  \fi
  \end{minipage}\par\addvspace{\intextsep}}
\newcommand*\sourcecaption[1]{\caption{#1}}

\pagestyle{plain} % 只显示页码，不显示页眉

% 超链接设置
\hypersetup{
    plainpages=true,
    colorlinks=true,
    linkcolor=black,
    citecolor=black,
    urlcolor=black
}

% 封面元数据；题名还用于正文与原创性声明。
\newcommand\name[1]{\def\@name{#1}}
\newcommand\stuid[1]{\def\@stuid{#1}}
\newcommand\college[1]{\def\@college{#1}}
\newcommand\major[1]{\def\@major{#1}}
\newcommand\advisor[1]{\def\@advisor{#1}}
\newcommand\thesisdate[1]{\def\@thesisdate{#1}}
\newcommand\papertitle[1]{\def\@papertitle{#1}}
\name{}\stuid{}\college{}\major{}\advisor{}\thesisdate{}\papertitle{}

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

% 原件填写线宽 168 磅。整张表居中，较长字段在同一列内自动换行。
\newcommand*\CUFE@coverrow[2]{%
  #1：&#2\\\noalign{\vskip-4bp}\cline{2-2}\noalign{\vskip4bp}}
\newcommand{\makecover}{%
  \thispagestyle{empty}%
  \begingroup
    \centering\songti\CUFE@songlatin\xeCJKsetup{PunctStyle=plain}
    \vspace*{37bp}%
    \includegraphics[width=310.6bp]{figures/logo/school_logo.png}\par
    \vspace{11bp}%
    {\fontsize{36bp}{44bp}\selectfont\bfseries 本科生毕业论文（设计）\par}%
    {\heiti\fontsize{22bp}{30bp}\selectfont
      % 题名前空两行二号字，另留 21bp 衔接上方的大标题。
      \vspace{\dimexpr 2\baselineskip+21bp\relax}%
      \noindent\strut\@papertitle\strut\par}%
    {\zihao{3}\setlength{\arrayrulewidth}{.7bp}%
      % 题名末行后按填写栏行距空三行，另留 6bp 衔接三号字。
      \vspace{\dimexpr 31.2bp*3+6bp\relax}%
      \noindent\begin{tabular}[t]{@{}l@{}>{\centering\arraybackslash}p{168bp}@{}}
        \CUFE@coverrow{学生姓名}{\@name}\noalign{\vskip 12bp}
        \CUFE@coverrow{学\hfill 号}{\@stuid}\noalign{\vskip 12bp}
        \CUFE@coverrow{学\hfill 院}{\@college}\noalign{\vskip 12bp}
        \CUFE@coverrow{专\hfill 业}{\@major}\noalign{\vskip 12bp}
        \CUFE@coverrow{指导教师}{\@advisor}\noalign{\vskip 12bp}
        \CUFE@coverrow{日\hfill 期}{\@thesisdate}
      \end{tabular}\par}%
  \endgroup
  \clearpage}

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

\AddToHook{env/abstract/before}{\CUFE@restartpages}
\renewenvironment{abstract}{%
  \CUFE@centeredheading{\songti\zihao{3}\bfseries}{内\quad 容\quad 摘\quad 要}%
  \ignorespaces
}{\par}

\newcommand{\makeenabstract}[2]{%
  \CUFE@restartpages
  {\rmfamily\zihao{-4}\CUFEfixedleading
    \CUFE@centeredheading{\zihao{3}\bfseries}{ABSTRACT}%
    \indent #1\par
    \indent\textbf{KEYWORDS:} #2\par}}

% 目录页设置
\ctexset{
  contentsname = {\zihao{3}\bfseries\CUFEfixedleading 目\qquad 录},
  tocdepth = {2}, % 目录深度 显示到二级标题
}
\AddToHook{cmd/tableofcontents/before}{\CUFE@restartpages}

% 整条目录（包括点线和页码）使用宋体四号，一级加粗。
\titlecontents{section}[0pt]{\addvspace{0pt}\filright\songti\CUFE@songlatin\zihao{4}\bfseries\CUFEfixedleading}%
  {\contentspush{\thecontentslabel\hspace{.25em}}}{}{\titlerule*[.5em]{.}\contentspage}

% 二级标题目录样式
\titlecontents{subsection}[2em]{\addvspace{0pt}\filright\songti\CUFE@songlatin\zihao{4}\CUFEfixedleading}%
  {\contentspush{\thecontentslabel}}{}{\titlerule*[.5em]{.}\contentspage}

% 条目内和相邻条目之间的行距均为 22 磅。
\renewcommand*\bibfont{\normalfont\normalsize\CUFEfixedleading}
\setlength{\bibitemsep}{0pt}
% 学位论文在授予单位之后列出学位种类（全校版第 9 页）。
\DeclareListWrapperFormat[thesis]{institution}{#1\iffieldundef{type}{}{\addspace\printfield{type}}}
% 论文集中的会议论文用句点分隔题名与出处。
\AtEveryBibitem{\ifentrytype{inproceedings}{\renewbibmacro*{in:}{\setunit{\addperiod\space}}}{}}

% 参考文献页设置
\ctexset{bibname = 参考文献}

% 期刊、专著等按编号制著录；电子文献的发表或更新日期排在地址后。
\newcommand*\CUFE@onlinebibmacro[2]{%
  \letbibmacro{CUFE:original:#1}{#1}%
  \renewbibmacro*{#1}{\ifentrytype{online}{#2}{\usebibmacro{CUFE:original:#1}}}}
\AtBeginBibliography{%
  \renewcommand*\finentrypunct{．}%
  \letbibmacro{CUFE:date}{date}%
  \renewbibmacro*{date}{%
    \ifentrytype{online}{}{\iffieldundef{extradate}{\usebibmacro{CUFE:date}}{\printlabeldateextra}}}%
  \CUFE@onlinebibmacro{modifydate}{}%
  \CUFE@onlinebibmacro{url+urldate}{%
    \usebibmacro{CUFE:original:url+urldate}%
    \setunit*{\addcomma\space}\mkdaterangeiso{}%
    \setunit*{\addcomma\space}\mkdaterangeiso{event}%
    \iffieldundef{extradate}{}{\setunit{\addspace}\printtext[parens]{\printlabeldateextra}}}}

\newcommand*\CUFE@backheading[1]{%
  \clearpage\phantomsection\section*{#1}\addcontentsline{toc}{section}{#1}}
\defbibheading{bibliography}[\bibname]{\clearpage\section*{#1}}
\defbibheading{bibintoc}[\bibname]{\CUFE@backheading{#1}}

\newcommand*\CUFE@signdate{签字日期：\hspace{52.5bp}年\hspace{36bp}月\hspace{30bp}日}
\newcommand*\CUFE@signrow[2]{\noindent #1\hfill\makebox[214.5bp][l]{#2}\par}
\newcommand*\makedeclaration{%
  \CUFE@backheading{中央财经大学本科毕业论文（设计）原创性声明}%
  本人郑重声明：所提交的毕业论文（设计）《{\let\\\relax\@papertitle}》，是本人在指导老师的指导下独立进行研究工作所取得的成果。除文中已经注明引用的内容外，不含任何其他个人或集体已经发表或撰写过的作品成果，不存在购买、由他人代写、剽窃和伪造数据等作假行为。对本文研究/设计做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果，如违反有关规定或上述声明，愿意承担由此产生的一切后果。\par
  \vspace{3\CUFE@line}%
  \CUFE@signrow{论文作者签名：}{\CUFE@signdate}%
  \vspace{5\CUFE@line}%
  \CUFE@centeredheading{\zihao{4}\bfseries}{本科毕业论文（设计）版权使用授权书}%
  \vspace{-6bp}%
  本人完全了解中央财经大学有权保留并向国家有关部门或机构送交本论文的复印件和磁盘，允许论文被查阅和借阅。本人授权中央财经大学可以将本人的毕业论文（设计）的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编论文。\par
  \vspace{3\CUFE@line}%
  \CUFE@signrow{论文作者签名：}{导师签名：}%
  \vspace{\CUFE@line}%
  \CUFE@signrow{\CUFE@signdate}{\CUFE@signdate}}

\newenvironment{acknowledgements}{\CUFE@backheading{\texorpdfstring{致\quad 谢}{致谢}}}{\par}
\newcounter{thesisappendix}
\newcommand*\thesisappendix[1]{%
  \stepcounter{thesisappendix}%
  \CUFE@backheading{附录\chinese{thesisappendix}：#1}%
  \protected@edef\@currentlabel{\chinese{thesisappendix}}}
