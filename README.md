# CUFEpaper

**自用的中央财经大学（CUFE）LaTeX 论文模板。** 提供课程论文和本科毕业论文两套独立模板。

| 想写哪种论文 | 从哪里开始 |
| --- | --- |
| 课程论文、报告或案例分析 | 编辑 [CUFEpaper.tex](CUFEpaper.tex)，可先看[课程论文 PDF 示例](CUFEpaper.pdf)。 |
| 本科毕业论文（全校通用版） | 编辑 [CUFEthesis.tex](CUFEthesis.tex)，可先看[毕业论文 PDF 示例](CUFEthesis.pdf)及[毕业论文排版要求](docs/本科毕业论文排版格式要求.md)。 |

本模板代码遵循 LaTeX Project Public License (LPPL)，允许自由使用、分发和修改，但请保留本版权声明。字体文件适用各自的许可。
本模板按“原样”提供，不附带任何明示或暗示的担保，包括但不限于适销性或特定用途适用性的担保。使用本模板所产生的任何后果，作者不承担任何责任。  

## 课程论文使用方法

1. 克隆本仓库。
   ```sh
   git clone https://github.com/Connerald/CUFEpaper.git
   ```
   也可在仓库首页选择 **Code → Download ZIP** 下载当前分支。按版本下载请看 [Releases](https://github.com/connerald/CUFEpaper/releases)；v0.3.1 及更早版本提供课程论文，毕业模板从包含该入口的版本开始提供。

2. 编辑 `CUFEpaper.tex`，填写课程、姓名、学号等信息，填入文章内容。

3. 按下方编译说明生成 PDF，并按任课教师的要求核对提交格式。

## 本科毕业论文使用方法

1. 下载并解压完整仓库，在根目录打开 [CUFEthesis.tex](CUFEthesis.tex)。填写题名、姓名、学号、学院、专业、指导教师姓名和日期。
2. 替换双语摘要、关键词和正文。文献放入 [毕业文献库](bib/thesis-references.bib)，配图放入 [毕业示例图目录](figures/thesis/)。参考文献、原创性声明与版权使用授权书、致谢依次排在正文后。有附录时填写附录标题和内容。
3. 单面打印 A4 论文。线下装订时，在封面与中文摘要之间依次加入已填写的开题报告表、指导过程记录表、中期检查表、推荐答辩意见书、答辩记录表。

通用模板依据教务处全校附件 1。法学院、社会与心理学院心理学系、外国语学院另有专门格式，分别见材料包中的附件 2、3、4。[教务处材料下载页](https://jwc.cufe.edu.cn/info/1124/3608.htm)

## 编译说明

从仓库根目录运行所选入口的命令。保留 [fonts/](fonts/) 中的字体、[校徽](figures/logo/school_logo.png)和所选模板的文献库、配图。latexmk 会自动运行 XeLaTeX、Biber 并更新目录和交叉引用。

```sh
latexmk -xelatex -outdir=build CUFEpaper.tex
latexmk -xelatex -outdir=build CUFEthesis.tex
```

两份结果分别位于 `build/CUFEpaper.pdf` 和 `build/CUFEthesis.pdf`。

如果你使用 **TeXstudio**，可以在“选项” → “配置 TeXstudio” → “构建” → “用户命令”中添加如下自定义编译链：

```bash
xelatex %.tex | biber % | xelatex %.tex | xelatex %.tex
```

然后在“构建”菜单里选择刚刚创建的命令即可完成完整编译流程。

### 详细步骤：

1. 打开 TeXstudio，进入“选项” → “配置 TeXstudio” → “构建”。

2. 在“用户命令”里添加一个新命令，命名如 `xelatex+biber`，内容为：

   ```
   xelatex %.tex | biber % | xelatex %.tex | xelatex %.tex
   ```

3. 回到主界面，从“构建”菜单选择刚添加的 `xelatex+biber` 命令进行编译。

## 课程论文的适用范围

封面采用中央财经大学课程论文考核封面，正文参照金融学院的课程论文样例和写作格式。学校期末考核通知要求开课单位规定正文格式，允许参照毕业论文格式，具体以本门课程的布置为准。[教务处通知（创新发展学院转载）](https://sind.cufe.edu.cn/info/1029/1155.htm)

金融学院 2024 年 5 月版出题模板要求第一页放封面，第二页首行写论文题目，随后写摘要，英文摘要和英文关键词可省略。示例在中文关键词后空一行接排英文摘要。只交中文摘要时，在 `CUFEpaper.tex` 中删去整段 `\makeenabstract{…}{…}` 即可。编译封面时请保留 `figures/logo/school_logo.png`。[金融学院课程论文材料（附件 1 至 4）](https://sf.cufe.edu.cn/info/1121/11752.htm)

摘要、目录和正文各从第 1 页开始编号，参考文献接续正文页码。无论是否包含英文摘要，摘要、目录、正文和参考文献条目内均采用固定 22 磅行距。

## 课程论文已支持功能

- 自动封面生成
- 中文摘要与可选英文摘要
- 目录自动生成，点线填充
- 章节标题中文编号（如“一、”“（一）”）
- 宋体中文正文
- 章节标题、目录样式
- 作者-年份制引文，编号制参考文献
- 表格支持

## 课程论文待完善的功能

- 按金融学院附件 1、3、4 核对参考文献的引用先后顺序。
- 图片注解、代码展示及数学公式的课程排版细节。

## 跨平台验证与发行

每次 push 都会在 macOS、Windows、Linux 分别编译两套示例。每套 PDF 单独与 macOS 产物逐页比较，同时检查尺寸和脚注链接。毕业示例另检查封面六行填写栏的宽度和整组居中。发布含两套入口的版本时，源码包应含两份示例的全部依赖，并附上同一版本的两份 PDF 预览。

## 参考资料

1. 中央财经大学金融学院（2022-05-24）。《本科课程论文考核出题模板、报告格式等》。[学院发布页](https://sf.cufe.edu.cn/info/1121/11752.htm)

   - 附件 1《〈XXX〉课程期末论文考核出题模板》（202405）。[Word 原件](docs/template-sources/course-paper/附件1：《XXX》课程期末论文考核出题模板-202405.docx)
   - 附件 2《中央财经大学课程论文、报告、案例分析考核封面》。[Word 原件](docs/template-sources/course-paper/附件2：中央财经大学课程论文、报告、案例分析考核封面.docx) · [仓库 PDF 预览](docs/template-sources/course-paper/附件2：中央财经大学课程论文、报告、案例分析考核封面.pdf)
   - 附件 3《课程论文、报告模板（参照本科生毕业论文模板）》。[Word 原件](docs/template-sources/course-paper/附件3：课程论文、报告模板（参照本科生毕业论文模板）.doc) · [仓库 PDF 预览](docs/template-sources/course-paper/附件3：课程论文、报告模板（参照本科生毕业论文模板）.pdf)
   - 附件 4《课程论文、报告写作格式（参照本科生毕业论文格式要求）》。[Word 原件](docs/template-sources/course-paper/附件4：课程论文、报告写作格式（参照本科生毕业论文格式要求）.doc)

2. 中央财经大学教务处（2024-03-01）。《本科毕业论文材料（2025届及以后）》。本科毕业论文通用模板以该材料包中的全校版为准。[教务处发布页及完整材料包](https://jwc.cufe.edu.cn/info/1124/3608.htm)

   - [附件 1《本科生毕业论文（设计）格式要求（全校本科生）》](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文%28设计）格式要求/附件1：本科生毕业论文（设计）格式要求（全校本科生）.pdf)
   - [本科生毕业论文（设计）封面](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）封面.docx)
   - [本科生毕业论文（设计）开题报告表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）开题报告表.doc)
   - [本科生毕业论文（设计）指导过程记录表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）指导过程记录表.doc)
   - [本科生毕业论文（设计）中期检查表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）中期检查表.doc)
   - [本科生毕业论文（设计）推荐答辩意见书](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）推荐答辩意见书.doc)
   - [本科生毕业论文（设计）答辩记录表](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）答辩记录表.doc)
   - [本科生毕业论文（设计）原创性声明（含版权使用授权书）](docs/template-sources/undergraduate-thesis/本科毕业论文材料（2025届及以后）/本科生毕业论文（设计）原创性声明.docx)

3. 中央财经大学教务处（2026-11-13）。《关于做好2027届本科生毕业论文（设计）工作的通知》（教字〔2026〕174 号）。第四条指定《中央财经大学本科生毕业论文（设计）撰写规范》（校发〔2024〕51 号），第五条列出装订顺序。[教务处通知](https://jwc.cufe.edu.cn/info/1101/8339.htm)

4. 中央财经大学教务处（2022-11-29）。《关于做好2022年秋季学期本科生期末课程考核工作的通知》。第六条说明课程论文的考核封面和正文格式要求。[创新发展学院转载](https://sind.cufe.edu.cn/info/1029/1155.htm)

5. 中国知网大学生毕业论文管理系统（学生端）。《中央财经大学通用本科生毕业论文（设计）模板》。作为历史样例存档。[本地 Word 示例](docs/template-sources/undergraduate-thesis/cnki/中央财经大学通用本科生毕业论文（设计）模板.docx)

6. CTeX 宏集（2022-07-14）。《CTeX 宏集手册》。[手册全文](https://texdoc.org/serve/ctex/0)

7. biblatex-gb7714-2015（2025-03-03）。《符合 GB/T 7714-2015 标准的 biblatex 参考文献样式》。[样式手册全文](https://ctan.math.illinois.edu/macros/latex/contrib/biblatex-contrib/biblatex-gb7714-2015/biblatex-gb7714-2015.pdf)

8. 中央财经大学（2019-05-11）。《中央财经大学视觉形象识别系统》。两套模板的封面校徽均裁自 A 基础系统 A-2-2《标志与中英文标准组合（横式）》页面下方的组合图，已去除外围尺寸标记。[学校发布页及素材包](https://www.cufe.edu.cn/info/1033/1072.htm) · [封面校徽 PNG](figures/logo/school_logo.png)

此前归档的样例比较见[参考资料核对记录](docs/template-sources/README.md#全校版与知网示例的差异)，核对日期为 2026-11-24。
