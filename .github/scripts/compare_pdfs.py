"""Compare native CI builds against the macOS PDF and mark differing pixels."""

import argparse
import re
import subprocess
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageChops
from pypdf import PdfReader


def inspect_pdf(pdf):
    """Check footnote link targets and return paper and visible page sizes in points."""
    reader = PdfReader(pdf)
    destinations = reader.named_destinations
    sizes = []
    for number, page in enumerate(reader.pages, start=1):
        for ref in page.get("/Annots", []):
            annotation = ref.get_object()
            if "/A" not in annotation:
                continue
            action = annotation["/A"]
            target = action.get("/D")
            if (action.get("/S") == "/GoTo" and isinstance(target, str)
                    and target.startswith("Hfootnote.") and target not in destinations):
                raise ValueError(f"{pdf}: page {number} links to missing footnote {target}")
        dimensions = []
        for box in (page.mediabox, page.cropbox):
            width, height = box.width * page.user_unit, box.height * page.user_unit
            if page.rotation % 180 == 90:
                width, height = height, width
            dimensions.append((width, height))
        sizes.append(tuple(dimensions))
    if not sizes:
        raise ValueError(f"{pdf} has no pages")
    return sizes


def render(pdf, number):
    command = [
        "pdftoppm", "-r", "144", "-cropbox", "-singlefile",
        "-f", str(number), "-l", str(number), str(pdf),
    ]
    ppm = subprocess.run(command, check=True, stdout=subprocess.PIPE).stdout
    with Image.open(BytesIO(ppm)) as image:
        return image.convert("RGB")


def check_thesis_cover(image):
    """At 144 DPI the official 168-point writing lines span 336 pixels."""
    ink = image.convert("L").point(lambda value: 255 if value < 192 else 0)
    width, height = ink.size
    top = height // 2
    rows = ink.crop((0, top, width, height)).tobytes()
    rules = []
    for y in range(top, height):
        offset = (y - top) * width
        match = re.search(b"\xff{240,}", rows[offset:offset + width])
        if match and (not rules or y > rules[-1][0] + 2):
            rules.append((y, *match.span()))
    if len(rules) != 6:
        raise ValueError(f"thesis cover: found {len(rules)} writing lines, expected 6")
    for index, (y, start, end) in enumerate(rules, start=1):
        label = ink.crop((0, top, start, y)).getbbox()
        # The leftmost ink can sit inside the label's 16-point character cell.
        if abs(end - start - 336) > 2 or not label or abs(label[0] + end - width) > 8:
            raise ValueError(f"thesis cover row {index}: check field width and centering")
        top = y + 3


def compare(artifacts, differences, template="paper"):
    platforms = ("Windows", "Linux")
    filename = f"CUFE{template}.pdf"
    differences = differences / template
    print(f"### {filename}")
    pdfs = {
        name: artifacts / f"{template}-{name}" / filename
        for name in ("macOS", *platforms)
    }
    missing = [pdf for pdf in pdfs.values() if not pdf.is_file()]
    if missing:
        for pdf in missing:
            print(f"- Missing artifact: `{pdf}`.")
        return False
    sizes = {name: inspect_pdf(pdf) for name, pdf in pdfs.items()}
    reference = sizes["macOS"]
    passed = True
    for name in platforms:
        if len(sizes[name]) != len(reference):
            print(f"- {name} page count differs: macOS {len(reference)}, {name} {len(sizes[name])}.")
            passed = False

    for number, expected_size in enumerate(reference, start=1):
        expected = render(pdfs["macOS"], number)
        if template == "thesis" and number == 1:
            try:
                check_thesis_cover(expected)
            except ValueError as error:
                print(f"- {error}.")
                passed = False
        for name in platforms:
            if number > len(sizes[name]):
                continue
            size = sizes[name][number - 1]
            if size != expected_size:
                print(f"- {name} page {number} size differs (paper, visible area in pt): "
                      f"macOS {expected_size}, {name} {size}.")
                passed = False
                continue

            actual = render(pdfs[name], number)
            if actual.size != expected.size:
                print(f"- {name} page {number} raster size differs: macOS {expected.size}, {name} {actual.size}.")
                passed = False
                continue
            red, green, blue = ImageChops.difference(expected, actual).split()
            maximum = ImageChops.lighter(red, ImageChops.lighter(green, blue))
            mask = maximum.point(lambda value: 255 if value > 8 else 0)
            if mask.getbbox():
                differences.mkdir(parents=True, exist_ok=True)
                filename = f"{name}-page-{number}.png"
                actual.paste((255, 0, 0), mask=mask)
                actual.save(differences / filename)
                print(f"- {name} page {number} differs. Changed pixels are marked in `{filename}`.")
                passed = False

    if passed:
        print(f"Windows and Linux match all {len(reference)} macOS pages at 144 DPI.")
    return passed


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifacts", type=Path, help="directory containing the three platform artifacts")
    parser.add_argument("differences", type=Path, help="output directory for annotated PNGs")
    parser.add_argument("--template", choices=("paper", "thesis"), default="paper")
    args = parser.parse_args()
    raise SystemExit(0 if compare(args.artifacts, args.differences, args.template) else 1)
