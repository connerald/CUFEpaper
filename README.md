# CUFEpaper

[![最新版本](https://img.shields.io/github/v/release/connerald/CUFEpaper)](https://github.com/connerald/CUFEpaper/releases/latest)
[![跨平台编译与版面对比](https://github.com/connerald/CUFEpaper/actions/workflows/verify-pdf.yml/badge.svg?branch=main)](https://github.com/connerald/CUFEpaper/actions/workflows/verify-pdf.yml)
[![许可证](https://img.shields.io/github/license/connerald/CUFEpaper)](LICENSE)

CUFEpaper 是由中央财经大学学生编写的非官方 LaTeX 论文模板，适用于课程论文和本科毕业论文。你可以在示例中填写个人信息，替换正文和参考文献。

两套模板均支持 Windows、macOS 和 Linux。每次推送后，GitHub Actions 在三个平台上编译两份示例，并以 macOS 生成的 PDF 为基准，按 144 DPI 逐页比对版面。

## 模板预览

| 模板 | 源文件 | 效果预览 | 格式要求 |
| --- | --- | --- | --- |
| 课程论文、报告、案例分析 | [CUFEpaper.tex](CUFEpaper.tex) | [CUFEpaper.pdf](CUFEpaper.pdf) | [课程论文排版格式要求](docs/课程论文排版格式要求.md) |
| 本科毕业论文（全校通用版） | [CUFEthesis.tex](CUFEthesis.tex) | [CUFEthesis.pdf](CUFEthesis.pdf) | [本科毕业论文排版格式要求](docs/本科毕业论文排版格式要求.md) |

## 快速开始

### 下载模板

在 [Releases](https://github.com/connerald/CUFEpaper/releases/latest) 的 Assets 中下载 **Source code (zip)**，完整解压并保留原有目录结构。两个单独的 PDF 附件用于预览。写课程论文打开根目录的 `CUFEpaper.tex`，写本科毕业论文打开 `CUFEthesis.tex`。日常写作无需运行 `tests/` 里的改稿测试，也无需安装 Python。

本文对应当前分支，已发布版本的用法请看压缩包内的 README。想使用最新改动，可在仓库首页选择 Code → Download ZIP，或用 Git 克隆仓库。

```sh
git clone https://github.com/connerald/CUFEpaper.git
```

### 环境准备

建议完整安装 TeX Live，使用 XeLaTeX 排版、Biber 处理参考文献。编辑器可选用 TeXstudio。第一次使用时，可以先按[编译方法](#编译方法)生成示例 PDF，再开始改写。

### 课程论文

1. 打开 [CUFEpaper.tex](CUFEpaper.tex)，核对学期、课程名称、课程代码和任课教师，填写姓名、学号和班级。`\score{}` 和 `\grader{}` 留给阅卷教师。
2. 在 `\papertitle{...}` 中填写题目，摘要页和正文首页会自动使用同一题目。替换中文摘要和关键词。课程不要求英文摘要时，删去整段 `\makeenabstract{...}{...}`，包括两个参数中的示例文字。
3. 替换正文和图表，将配图放入 [figures/](figures/)，将参考文献写入 [bib/references.bib](bib/references.bib)。编译后按任课教师的要求检查文件名和提交格式。

### 本科毕业论文

1. 打开 [CUFEthesis.tex](CUFEthesis.tex)，填写姓名、学号、学院、专业和日期。`\advisor{...}` 只填指导教师姓名。`\papertitle{...}` 中的题名会用于封面、正文首页和原创性声明。
2. 替换中英文摘要、关键词、正文和图表。配图放入 [figures/thesis/](figures/thesis/)，参考文献写入 [bib/thesis-references.bib](bib/thesis-references.bib)。
3. 保留参考文献后的 `\makedeclaration`，在 `acknowledgements` 环境中填写致谢。声明和授权书的签名、签字日期留待本人填写。
4. 有附录时，每个附录用一条 `\thesisappendix{调查问卷}` 开头，将括号内的文字换成附录标题。需要引用时，在标题命令后紧接 `\label{app:survey}`，在正文写 `附录\ref{app:survey}`。第一个附录会显示为“附录一”。没有附录时，删去示例附录的标题和内容。

## 编译方法

### 命令行（推荐）

推荐在仓库根目录（两份 `.tex` 文件所在的文件夹）使用 `latexmk`。它会自动运行 XeLaTeX 和 Biber，更新目录、引文和交叉引用。在终端中按论文类型运行其中一条命令。

```sh
latexmk -xelatex -outdir=build CUFEpaper.tex
latexmk -xelatex -outdir=build CUFEthesis.tex
```

课程论文输出到 `build/CUFEpaper.pdf`，本科毕业论文输出到 `build/CUFEthesis.pdf`。

### TeXstudio

打开对应的 `.tex` 文件，在“选项” → “配置 TeXstudio” → “构建” → “用户命令”中添加一条命令，命名为 `xelatex+biber`。

```text
xelatex %.tex | biber % | xelatex %.tex | xelatex %.tex
```

从“构建”菜单运行这条命令。按默认设置，生成的 PDF 与源文件在同一目录，会覆盖同名示例 PDF。

## 模板功能

两套模板都能生成封面和目录，自动编号各级标题、图、表和公式。脚注用带圈数字，每页从 ① 重新编号。正文采用作者—年份制引文，文末参考文献用方括号连续编号。

| 项目 | 课程论文 | 本科毕业论文 |
| --- | --- | --- |
| 摘要 | 英文摘要可省略，保留时接排在中文关键词后 | 中英文摘要分别起页 |
| 页码 | 摘要、目录、正文各从 1 开始 | 中文摘要、英文摘要、目录、正文各从 1 开始 |
| 图表来源 | 在图题或表题处加脚注 | 在图题或表格下方左对齐 |
| 表格行距 | 示例表格和表下注释均为固定 22 磅 | 示例表内为单倍行距，表下注释为固定 22 磅 |
| 文献排序 | 按首次引用顺序，中外文混排 | 中文在前、英文在后，分别按作者姓名拼音和英文姓氏排序 |
| 文献数量 | 金融学院要求至少 6 篇 | 全校版要求至少 10 篇 |
| 文末编排 | 正文结束后空两行接排参考文献 | 参考文献另起页，后接声明与授权书、致谢和可选附录 |

## 适用范围与注意事项

课程论文采用学校考核封面，正文参照金融学院的样例和写作格式。正文格式由开课单位规定，具体以任课教师的要求为准。模板默认不设题名页眉，金融学院《写作格式》要求从正文首页起设置。严格按该文件交稿时，请一并核对[页码和图表格式](docs/课程论文排版格式要求.md)。

本科毕业论文按教务处材料包的附件 1 编排。法学院、社会与心理学院心理学系、外国语学院另有专门格式，分别见[材料包](https://jwc.cufe.edu.cn/info/1124/3608.htm)中的附件 2、3、4。提交前请查看本届学校和学院的通知，确认提交格式。

全校版指定使用 Word 自带的公式编辑器或 MathType。模板统一使用 LaTeX 原生数学环境，便于编辑、编号和交叉引用。这项工具差异不影响论文在本模板中的正常编译、阅读和打印。提交时以所在学院对公式编辑工具的要求为准。

纸质毕业论文用 A4 纸单面打印。模板不生成[五张过程表](docs/template-sources/README.md#毕业论文过程表)。装订时，在封面和中文摘要之间依次放入开题报告表、指导过程记录表、中期检查表、推荐答辩意见书和答辩记录表。

## 常见问题

### 为什么参考文献没有显示？

确认修改的是对应模板的 `.bib` 文件，并在正文引用了条目。例如，示例中的 `\textcite{zhao2024}` 将作者写入句子，`\parencite{zhao2024}` 将作者和年份放在括号里。花括号内的名称要与文献库中的条目标识一致。修改后用 `latexmk` 或上面的 TeXstudio 命令完整编译。

### 为什么目录页码没有更新，或引用显示为 `??`？

先完整编译一次。如果仍有 `??`，检查 `\ref{...}` 与 `\label{...}` 中的名称是否相同，每个标签是否只定义了一次。在 `sourcedisplay` 中，`\label` 紧跟 `\sourcecaption`。在毕业论文的 `longtable` 中，`\label` 紧跟首个 `\caption`，续表不再定义标签。公式的 `\label` 放在 `equation` 环境内。

### 如何替换配图和图表来源？

把图片放入对应的配图目录，更新 `\includegraphics` 中的路径。示例中 `sourcedisplay` 的第二个参数填写来源，`\sourcecaption{...}` 填写图题或表题。更换图表后同步修改这两处。

### 毕业论文的回归表太宽或太长怎么办？

六列回归可以把标准误放在系数下一行，用分组表头缩短列名。参见[基准回归表](tests/thesis/chapters/results.tex)和[外部表格导入示例](docs/本科毕业论文排版格式要求.md#回归表和跨页表)。优先调整列宽和内容，字号一般保持在五号至小四之间。

一页放得下的表格继续用 `sourcedisplay`。确实超过一页时，在导言区加载 `longtable`，按[跨页表和续表表头示例](tests/thesis/chapters/appendix.tex)单独排版。修改后核对表号、每页表头和表尾的数据来源。

### 编译时提示找不到文件怎么办？

如果缺少字体、校徽或文献库，检查 [fonts/](fonts/)、[封面校徽](figures/logo/school_logo.png) 和 [bib/](bib/) 是否还在原来的位置。如果缺少 `.sty` 文件，用 TeX Live 管理器安装相应宏包。

## 维护与测试

日常写作只需使用根目录的示例。[毕业论文改稿测试](tests/thesis/README.md)用模拟数据演示从初稿到定稿的增删和重排，附有[测试报告](tests/thesis/REPORT.md)。只有运行这套测试才需要额外的 Python 依赖。

## 参考资料

[参考资料索引](docs/template-sources/README.md)列出学校和学院各份文件的用途。

### 课程论文

中央财经大学金融学院（2022-05-24）。《本科课程论文考核出题模板、报告格式等》。[学院发布页](https://sf.cufe.edu.cn/info/1121/11752.htm)

- 附件 1《〈XXX〉课程期末论文考核出题模板》（202405）。[Word 原件](docs/template-sources/course-paper/附件1：《XXX》课程期末论文考核出题模板-202405.docx)
- 附件 2《中央财经大学课程论文、报告、案例分析考核封面》。[Word 原件](docs/template-sources/course-paper/附件2：中央财经大学课程论文、报告、案例分析考核封面.docx) · [PDF 预览](docs/template-sources/course-paper/附件2：中央财经大学课程论文、报告、案例分析考核封面.pdf)
- 附件 3《课程论文、报告模板（参照本科生毕业论文模板）》。[Word 原件](docs/template-sources/course-paper/附件3：课程论文、报告模板（参照本科生毕业论文模板）.doc) · [PDF 预览](docs/template-sources/course-paper/附件3：课程论文、报告模板（参照本科生毕业论文模板）.pdf)
- 附件 4《课程论文、报告写作格式（参照本科生毕业论文格式要求）》。[Word 原件](docs/template-sources/course-paper/附件4：课程论文、报告写作格式（参照本科生毕业论文格式要求）.doc)

中央财经大学教务处（2022-11-29）。《关于做好2022年秋季学期本科生期末课程考核工作的通知》。第六条说明课程论文的考核封面和正文格式要求。[创新发展学院转载](https://sind.cufe.edu.cn/info/1029/1155.htm)

### 本科毕业论文

中央财经大学教务处（2024-03-01）。《本科毕业论文材料（2025届及以后）》。本科毕业论文通用模板以该材料包中的全校版为准。[教务处发布页及完整材料包](https://jwc.cufe.edu.cn/info/1124/3608.htm)

- [附件 1《本科生毕业论文（设计）格式要求（全校本科生）》](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文%28设计）格式要求/附件1：本科生毕业论文（设计）格式要求（全校本科生）.pdf)
- [本科生毕业论文（设计）封面](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）封面.docx)
- [本科生毕业论文（设计）开题报告表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）开题报告表.doc)
- [本科生毕业论文（设计）指导过程记录表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）指导过程记录表.doc)
- [本科生毕业论文（设计）中期检查表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）中期检查表.doc)
- [本科生毕业论文（设计）推荐答辩意见书](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）推荐答辩意见书.doc)
- [本科生毕业论文（设计）答辩记录表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）答辩记录表.doc)
- [本科生毕业论文（设计）原创性声明（含版权使用授权书）](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）原创性声明.docx)

中央财经大学教务处（2026-11-13）。《关于做好2027届本科生毕业论文（设计）工作的通知》（教字〔2026〕174 号）。第四条指定《中央财经大学本科生毕业论文（设计）撰写规范》（校发〔2024〕51 号），第五条列出装订顺序。[教务处通知](https://jwc.cufe.edu.cn/info/1101/8339.htm)

中国知网大学生毕业论文管理系统（学生端）。《中央财经大学通用本科生毕业论文（设计）模板》。仅供参考。[本地 Word 示例](docs/template-sources/undergraduate-thesis/cnki/中央财经大学通用本科生毕业论文（设计）模板.docx)

### 学校视觉识别系统

中央财经大学（2019-05-11）。《中央财经大学视觉形象识别系统》。两套模板的封面校徽均裁自 A 基础系统 A-2-2《标志与中英文标准组合（横式）》页面下方的组合图，已去除外围尺寸标记。[学校发布页及素材包](https://www.cufe.edu.cn/info/1033/1072.htm) · [封面校徽 PNG](figures/logo/school_logo.png)

### LaTeX 技术资料

- [《CTeX 宏集手册》](https://texdoc.org/serve/ctex/0)
- [《符合 GB/T 7714-2015 标准的 biblatex 参考文献样式》](https://ctan.math.illinois.edu/macros/latex/contrib/biblatex-contrib/biblatex-gb7714-2015/biblatex-gb7714-2015.pdf)（biblatex-gb7714-2015）

## 许可证

本模板代码遵循 [LaTeX Project Public License (LPPL) 1.3c](LICENSE)，允许自由使用、分发和修改，但请保留本版权声明。字体文件适用各自的许可。

本模板按“原样”提供，不附带任何明示或暗示的担保，包括但不限于适销性或特定用途适用性的担保。使用本模板所产生的任何后果，作者不承担任何责任。
