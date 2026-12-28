"""Exercise the thesis like an author revising one document. Run from repo root."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

import pymupdf as pdf

ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path("tests/thesis/stress.tex")
OUTPUT = Path("build/thesis")
STAGES = ["框架", "初稿", "一审", "二审", "答辩前", "答辩后", "定稿"]
# Expected content by revision. Page breaks depend on fonts and TeX, so derive them.
# (sections, tables, figures, equations, footnotes, cited works)
EXPECTED = [(3, 0, 0, 0, 0, 0), (4, 5, 2, 6, 8, 11), (5, 5, 2, 6, 10, 35),
            (6, 10, 4, 9, 17, 37), (6, 11, 5, 10, 17, 37),
            (6, 11, 5, 9, 17, 36), (6, 11, 5, 9, 17, 36)]


def require(condition, message):
    if not condition:
        raise ValueError(message)


def check_log(stem):
    log = stem.with_suffix(".log").read_text(encoding="utf-8", errors="replace")
    failures = re.findall(r"^.*(?:Missing character:|undefined references|undefined citations|"
                          r"multiply defined|multiply-defined|[Rr]erun (?:LaTeX|Biber)|"
                          r"(?:Citation|Reference) .* undefined|LaTeX Error:).*$", log, re.M)
    blg = stem.with_suffix(".blg")
    if blg.exists():
        failures += [line for line in blg.read_text(encoding="utf-8").splitlines()
                     if "ERROR -" in line or "WARN - I didn't find" in line]
    require(not failures, f"{stem} 编译未收敛或内容缺失\n" + "\n".join(failures))
    for warning in re.findall(r"^(?:Over|Under)full .*$", log, re.M):
        print(f"  需要查阅版面  {warning}")


def check_links(doc, names, start):
    for page in doc:
        footnotes = []
        for link in page.get_links():
            name = link.get("nameddest")
            if not name:
                continue
            require(name in names and link.get("page", -1) >= 0,
                    f"第 {page.number+1} 页缺少链接目标 {name}")
            if name.startswith("Hfootnote."):
                require(link["page"] == page.number, f"脚注 {name} 与正文分离")
                footnotes.append(name)
        circles = re.findall("[①-⑩]", page.get_text())
        expected = list("①②③④⑤⑥⑦⑧⑨⑩"[:len(footnotes)])
        require(circles == expected * 2, f"第 {page.number+1} 页脚注标记有误 {circles}")

    contents = []
    for page in doc.pages(3, start):
        links = [link for link in page.get_links() if "nameddest" in link]
        printed = [int(x) for x in re.findall(r"\.{2,}\s*(\d+)", page.get_text())]
        targets = [link["page"] - start + 1 for link in links]
        require(printed == targets, f"目录页码与跳转不符 {printed} / {targets}")
        contents.extend(link["nameddest"] for link in links)
    headings = {k for k in names if k.startswith(("section.", "section*.", "subsection."))}
    require(set(contents) == headings and len(contents) == len(headings),
            f"目录遗漏、重复或出现三级标题 {set(contents) ^ headings}")


def check_tables(doc, names, stage):
    margin = 25 * 72 / 25.4
    for name, target in names.items():
        if name.startswith("table."):
            page = doc[target["page"]]
            rules = [d["rect"] for d in page.get_drawings()]
            require(sum(abs(r.x0 - margin) < 1 and abs(r.x1 - page.rect.width + margin) < 1
                        and r.height < 1 for r in rules) >= 3,
                    f"{name} 所在页缺少与版心对齐的三线表")
    if stage < 4:
        return
    first = names["table.11"]["page"]
    for i in range(first, len(doc)):
        page = doc[i]
        rules = [d["rect"] for d in page.get_drawings() if d["rect"].width > 140]
        require(rules and all(abs(r.width - page.rect.width + 2 * margin) < 1 for r in rules),
                f"第 {i+1} 页长表宽度异常")
        words = page.get_text("words")
        title = next(w for w in words if w[4] == "不同初始规模企业在各观察期的平均表现")
        # Measure the gap on the title line; compact text alone loses whitespace.
        left = [w[2] for w in words if abs(w[1]-title[1]) < 2 and w[2] < title[0]]
        require(left and abs(title[0]-max(left)-21) < 1, f"第 {i+1} 页表题未空两格")


def check_labels(stem, names, pages, start, stage):
    aux = stem.with_suffix(".aux").read_text(encoding="utf-8")
    labels = {}
    pattern = r"\\newlabel\{([^}]+)\}\{\{([^}]+)\}\{(\d+)\}\{(.*?)\}\{([^}]+)\}"
    for key, num, printed, title, dest in re.findall(pattern, aux):
        page = names[dest]["page"]
        require(page-start+1 == int(printed), f"{key} 页码和链接目标不符")
        labels[key] = num
        if key.startswith(("tab:", "fig:")):
            kind = "表" if key.startswith("tab:") else "图"
            require(kind + num + title in pages[page], f"{key} 第 {page+1} 页题名、序号或间隔符有误")
        if key.startswith("eq:"):
            require(f"（{num}）" in pages[page], f"式 {num} 未找到")
    for prefix, count in zip(("tab:", "fig:", "eq:"), EXPECTED[stage][1:4]):
        nums = sorted(int(v) for k, v in labels.items() if k.startswith(prefix))
        require(nums == list(range(1, count+1)), f"{prefix} 编号或数量有误 {nums}")
    require(("eq:draft" in labels) == (stage in (3, 4)), "被删公式残留或初稿公式缺失")
    if stage >= 4:
        require(labels.get("app:annual") == "一" and labels.get("app:detail") == "二",
                "附录编号与正文引用不符")
        require(labels["tab:annual"] == "10" and labels["tab:main"] == "6", "移表后未重新编号")
        require("续表11" in pages[-1] and "2020–2022年" in pages[-1], "缺少续表表头或末段记录")
        require("附录一的表10" in "".join(pages[start:-3]), "正文没有引用迁移后的年度表")
    if stage == 3:
        require(labels["tab:annual"] == "4" and labels["tab:main"] == "7", "移表前编号异常")
    cited = set(re.findall(r"\\abx@aux@cite\{0\}\{([^}]+)\}", aux))
    targets = {k.split("@", 1)[1] for k in names if k.startswith("cite.0@")}
    require(cited == targets and len(cited) == EXPECTED[stage][-1], "正文与文献表不一致")
    require(("w2191" in cited) == (stage in (3, 4)), "增删文献未生效")
    if stage:
        front = names["section*.1"]["page"]
        bib = "".join(pages[front:names["section*.2"]["page"]])
        nums = [int(x) for x in re.findall(r"\[(\d+)\]", bib)]
        require(nums == list(range(1, len(cited)+1)), "文末参考文献序号不连续")
        require("2015a" in bib and "2015b" in bib, "同作者同年未区分")
        if stage >= 2:
            require(bib.startswith("参考文献[1]陈修德") and "[8]Abadie" in bib and
                    "[D]" in bib and "[R" in bib and "[EB/OL]" in bib, "中外文分组或类型异常")


def inspect(stem, stage):
    check_log(stem)
    with pdf.open(stem.with_suffix(".pdf")) as doc:
        names = doc.resolve_names()
        start = names["section.1"]["page"]
        pages = ["".join(page.get_text().split()) for page in doc]
        require(pages[1].startswith("内容摘要") and pages[2].startswith("ABSTRACT")
                and pages[3].startswith("目录"), "前置页顺序异常或封面溢出")
        title = ("企业数字化与专利申请" if stage < 2 else
                 "数字化转型对企业创新绩效的影响研究——基于中国A股上市公司的经验证据")
        require(title in pages[0] and pages[start].startswith(title)
                and f"《{title}》" in "".join(pages[start:]), "三处题名不一致")
        rules = [item["rect"] for item in doc[0].get_drawings()
                 if abs(item["rect"].width-168) < 1 and item["rect"].height < 1]
        require(len(rules) == 6 and max(r.y1 for r in rules) < 771, "封面填写线异常")
        for page in doc:
            i = page.number
            require(abs(page.rect.width-595.28) < 1 and abs(page.rect.height-841.89) < 1,
                    f"第 {i+1} 页非 A4")
            require(len(pages[i]) > 2 and "??" not in pages[i], f"第 {i+1} 页为空或存在 ??")
            words = page.get_text("words")
            footer = [w[4] for w in words if w[1] >= 780]
            expected = [] if not i else [str(1 if i < 3 else i-2 if i < start else i-start+1)]
            require(footer == expected, f"第 {i+1} 页页脚异常 {footer} / {expected}")
            # Allow punctuation hanging into the margin by up to one Chinese character.
            overflow = [w[4][:24] for w in words if w[0] < 58 or w[2] > 537 or w[1] < 57]
            require(not overflow, f"第 {i+1} 页文字越界 {overflow[:3]}")
        counts = tuple(sum(k.startswith(p) for k in names) for p in
                       ("section.", "table.", "figure.", "equation.", "Hfootnote.", "cite.0@"))
        require(counts == EXPECTED[stage], f"数量不符 {counts} / {EXPECTED[stage]}")
        if stage == 6:
            body = "".join(pages[start:names["section*.1"]["page"]])
            chars = len(re.findall("[一-龥]", body))
            cn = len(re.findall("[一-龥]", pages[1].split("关键词")[0])) - 4
            en = doc[2].get_text().split("KEYWORDS")[0].replace("-\n", "")
            words = len(en.split()) - 1
            require(12000 <= chars <= 15000 and 300 <= cn <= 500 and 250 <= words <= 350,
                    f"测试样本规模变化，正文 {chars} 个汉字，摘要 {cn} 字和 {words} 词")
            require(start > 4 and names["section*.2"]["page"] > names["section*.1"]["page"] + 1,
                    "未覆盖目录或参考文献跨页")
        check_links(doc, names, start)
        check_labels(stem, names, pages, start, stage)
        check_tables(doc, names, stage)
        print(f"{STAGES[stage]}  {len(doc)} 页，目录 {start-3} 页，"
              f"{counts[1]} 表，{counts[2]} 图，{counts[3]} 式，{counts[4]} 脚注，{counts[5]} 篇文献",
              flush=True)


def build(source, out, log):
    cmd = ["latexmk", "-xelatex", "-file-line-error", "-halt-on-error",
           "-interaction=nonstopmode", f"-outdir={out.as_posix()}", source.as_posix()]
    with log.open("wb") as f:
        result = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT)
    if result.returncode:
        print(log.read_text(encoding="utf-8", errors="replace")[-3000:])
        raise RuntimeError(f"编译失败，见 {log}")
    return out / "stress"


def compare(first, second):
    with pdf.open(first) as a, pdf.open(second) as b:
        require(len(a) == len(b), "增量与全新编译的总页数不同")
        for i, (left, right) in enumerate(zip(a, b), 1):
            require(left.get_pixmap(dpi=144).samples == right.get_pixmap(dpi=144).samples,
                    f"增量与全新编译版面不一致，第 {i} 页")
        print(f"增量与全新编译的 {len(a)} 页在 144 DPI 下逐页一致")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--final-only", action="store_true", help="跳过改稿，仅全新编译定稿")
    args = parser.parse_args()
    os.chdir(ROOT)
    OUTPUT.mkdir(parents=True, exist_ok=True)
    os.environ.setdefault("MPLCONFIGDIR", str(ROOT / "build/matplotlib"))
    subprocess.run([sys.executable, "tests/thesis/generate.py"], check=True)
    # Isolate auxiliary files from previous runs, but reuse them throughout one editing session.
    with tempfile.TemporaryDirectory(dir=OUTPUT) as temp:
        work = Path(temp).relative_to(ROOT)
        if not args.final_only:
            source = work / "stress.tex"
            for i in range(len(STAGES)):
                source.write_text(r"\def\revision{" + str(i) + r"}\input{tests/thesis/stress.tex}" + "\n",
                                  encoding="utf-8")
                stem = build(source, work / "incremental", OUTPUT / f"stage-{i}.txt")
                shutil.copyfile(stem.with_suffix(".pdf"), OUTPUT / f"stage-{i}.pdf")
                inspect(stem, i)
        stem = build(SOURCE, work / "clean", OUTPUT / "clean.txt")
        inspect(stem, 6)
        if not args.final_only:
            compare(OUTPUT / "stage-6.pdf", stem.with_suffix(".pdf"))
        shutil.copyfile(stem.with_suffix(".pdf"), OUTPUT / "stress.pdf")


if __name__ == "__main__":
    main()
