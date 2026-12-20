#!/usr/bin/env python3
"""Convert a markdown file (default: origins_plain.md) to a print-ready A4 PDF via headless Chrome."""

from __future__ import annotations

import html
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent

CHROME_CANDIDATES = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
    "google-chrome",
    "chromium",
    "chromium-browser",
]

CSS = """
@page {
  size: A4 portrait;
  margin: 18mm 20mm 20mm 20mm;
  @bottom-center {
    content: counter(page);
    font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
    font-size: 9pt;
    color: #666;
  }
}

* { box-sizing: border-box; }

body {
  font-family: "Iowan Old Style", "Palatino Linotype", Georgia, "Times New Roman", serif;
  font-size: 10.5pt;
  line-height: 1.5;
  color: #1a1a1a;
  margin: 0;
  padding: 0;
}

h1 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
  font-size: 20pt;
  font-weight: 700;
  letter-spacing: -0.01em;
  margin: 0 0 6pt 0;
  padding-bottom: 6pt;
  border-bottom: 1.5pt solid #222;
  break-after: avoid;
}

h2 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
  font-size: 13pt;
  font-weight: 700;
  color: #111;
  margin: 16pt 0 6pt 0;
  padding-bottom: 2.5pt;
  border-bottom: 0.6pt solid #ccc;
  break-after: avoid;
}

h3 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
  font-size: 11pt;
  font-weight: 600;
  margin: 12pt 0 4pt 0;
  break-after: avoid;
}

p {
  margin: 0 0 7pt 0;
  orphans: 3;
  widows: 3;
}

p.note {
  font-size: 9.5pt;
  color: #555;
  font-style: italic;
}

ul {
  list-style: none;
  margin: 4pt 0 8pt 0;
  padding: 0;
}

li {
  margin: 0 0 6.5pt 0;
  padding-left: 14pt;
  text-indent: -14pt;
  break-inside: avoid;
}

.step-id {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
  font-size: 9.2pt;
  font-weight: 700;
  color: #333;
  margin-right: 4pt;
}

table {
  border-collapse: collapse;
  margin: 6pt 0 10pt 0;
  font-size: 9.5pt;
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
  break-inside: avoid;
}

th, td {
  border: 0.5pt solid #ccc;
  padding: 3.5pt 8pt;
  text-align: left;
}

th {
  background: #f4f4f4;
  font-weight: 600;
  color: #222;
}

code {
  font-family: ui-monospace, "SF Mono", Menlo, monospace;
  font-size: 9pt;
  background: #f4f4f4;
  padding: 0.5pt 3pt;
  border-radius: 2pt;
}
"""


def find_chrome() -> str:
    for candidate in CHROME_CANDIDATES:
        if Path(candidate).is_file():
            return candidate
        found = shutil.which(candidate)
        if found:
            return found
    raise SystemExit("No Chrome/Chromium binary found to render PDF.")


def render_inline(text: str) -> str:
    # Strip raw HTML anchor tags like <a id="..."></a>
    text = re.sub(r"<a\s+id=\"[^\"]*\"\s*>\s*</a>", "", text)
    # Replace markdown links [label](url) with plain label for clean print typography
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", text)
    # Escape HTML special chars
    text = html.escape(text, quote=False)
    # Inline code
    text = re.sub(r"`([^`]+)`", r"<code>\1</code>", text)
    # Bold
    text = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", text)
    # Italic
    text = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"<em>\1</em>", text)
    return text


def md_to_html(md_text: str, title: str) -> str:
    lines = md_text.splitlines()
    out: list[str] = []
    i = 0
    in_list = False

    def close_list() -> None:
        nonlocal in_list
        if in_list:
            out.append("</ul>")
            in_list = False

    while i < len(lines):
        raw = lines[i]
        s = raw.strip()

        # Skip blank lines, standalone anchor lines, and web-only navigation bars
        if not s or re.fullmatch(r"<a\s+id=\"[^\"]*\"\s*>\s*</a>", s):
            close_list()
            i += 1
            continue
        if s.startswith("See also:") or s.startswith("Jump to:"):
            close_list()
            i += 1
            continue

        # Headings
        m = re.match(r"^(#{1,3})\s+(.*)$", s)
        if m:
            close_list()
            lvl = len(m.group(1))
            out.append(f"<h{lvl}>{render_inline(m.group(2))}</h{lvl}>")
            i += 1
            continue

        # Markdown pipe table
        if s.startswith("|") and i + 1 < len(lines) and re.match(r"^\|[\s:\-|]+\|$", lines[i + 1].strip()):
            close_list()
            headers = [c.strip() for c in s.strip("|").split("|")]
            i += 2
            rows: list[list[str]] = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append([c.strip() for c in lines[i].strip().strip("|").split("|")])
                i += 1
            out.append("<table><thead><tr>" + "".join(f"<th>{render_inline(h)}</th>" for h in headers) + "</tr></thead><tbody>")
            for row in rows:
                out.append("<tr>" + "".join(f"<td>{render_inline(c)}</td>" for c in row) + "</tr>")
            out.append("</tbody></table>")
            continue

        # Bullet list items
        if s.startswith("- "):
            if not in_list:
                out.append("<ul>")
                in_list = True
            item_md = s[2:].strip()
            # Style leading **O12** step numbers cleanly
            step_m = re.match(r"^\*\*(O\d+)\*\*\s*(.*)$", item_md)
            if step_m:
                out.append(f'<li><span class="step-id">{step_m.group(1)}</span> {render_inline(step_m.group(2))}</li>')
            else:
                out.append(f"<li>• {render_inline(item_md)}</li>")
            i += 1
            continue

        # Regular paragraph (join consecutive plain lines)
        close_list()
        para = [s]
        i += 1
        while i < len(lines):
            nxt = lines[i].strip()
            if not nxt or nxt.startswith(("#", "- ", "|", "<a ", "See also:", "Jump to:")):
                break
            para.append(nxt)
            i += 1
        text = " ".join(para)
        cls = ' class="note"' if text.startswith(("Each step keeps its O number", "Later aliases are listed")) else ""
        out.append(f"<p{cls}>{render_inline(text)}</p>")

    close_list()
    body = "\n".join(out)
    return (
        "<!doctype html>\n"
        "<html lang=\"en\">\n"
        "<head>\n"
        "<meta charset=\"utf-8\">\n"
        f"<title>{html.escape(title)}</title>\n"
        f"<style>{CSS}</style>\n"
        "</head>\n"
        f"<body>\n{body}\n</body>\n"
        "</html>\n"
    )


def convert_md_to_pdf(md_path: Path, pdf_path: Path) -> None:
    chrome = find_chrome()
    html_doc = md_to_html(md_path.read_text(encoding="utf-8"), title=md_path.stem)
    pdf_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_dir = Path(tmpdir)
        tmp_html = tmp_dir / "doc.html"
        tmp_html.write_text(html_doc, encoding="utf-8")
        cmd = [
            chrome,
            "--headless=new",
            "--disable-gpu",
            "--no-first-run",
            "--no-default-browser-check",
            f"--user-data-dir={tmp_dir / 'profile'}",
            "--no-pdf-header-footer",
            f"--print-to-pdf={pdf_path.resolve()}",
            tmp_html.resolve().as_uri(),
        ]
        res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if res.returncode != 0:
            raise SystemExit(f"Chrome PDF export failed (exit {res.returncode}):\n{res.stderr.strip()}")


def main(argv: list[str]) -> int:
    md_path = Path(argv[1]) if len(argv) > 1 else ROOT_DIR / "origins_plain.md"
    pdf_path = Path(argv[2]) if len(argv) > 2 else md_path.with_suffix(".pdf")
    if not md_path.is_file():
        print(f"Input file not found: {md_path}", file=sys.stderr)
        return 1
    convert_md_to_pdf(md_path, pdf_path)
    print(f"Wrote A4 PDF: {pdf_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
