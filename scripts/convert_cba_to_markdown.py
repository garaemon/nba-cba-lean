# /// script
# requires-python = ">=3.12"
# dependencies = ["markitdown[pdf]"]
# ///
"""Convert the NBA CBA PDF into structured Markdown."""

import argparse
import re
from dataclasses import dataclass
from pathlib import Path

PAGE_LABEL = r"(?:Article [IVXL]+|Exhibit [A-J](?:-\d+)?|Table of Contents)"
PAGE_NUMBER = r"(?:\d+|[ivxl]+|[A-J](?:-\d+)?-\d+)"
PAGE_HEADER_PATTERN = re.compile(
    rf"^(?:{PAGE_LABEL}\s+{PAGE_NUMBER}|{PAGE_NUMBER}\s+{PAGE_LABEL})$"
)
TOP_LEVEL_PATTERN = re.compile(r"^(?:ARTICLE [IVXL]+|EXHIBIT [A-J](?:-\d+)?)$")
SECTION_PATTERN = re.compile(r"^Section \d+\. ")
MAX_TOP_LEVEL_TITLE_LINES = 4
MAX_SECTION_TITLE_LINES = 3
# Lowercase words that may appear in a Title Case section heading.
TITLE_CASE_EXEMPT_WORDS = frozenset(
    {
        "a",
        "an",
        "and",
        "as",
        "at",
        "by",
        "for",
        "from",
        "in",
        "of",
        "on",
        "or",
        "the",
        "to",
        "under",
        "who",
        "with",
    }
)
MIN_CAPITALIZED_WORD_RATIO = 0.8


@dataclass(frozen=True)
class HeadingMatch:
    """A Markdown heading built from one or more consecutive source lines."""

    markdown: str
    consumed_line_count: int


def is_page_header(line: str) -> bool:
    """Return True when the line is a running page header such as "Article I 5"."""
    return PAGE_HEADER_PATTERN.match(line.strip()) is not None


def remove_page_headers(lines: list[str]) -> list[str]:
    """Return the lines without page headers and the blank lines of page breaks."""
    kept_lines: list[str] = []
    for line in lines:
        if not is_page_header(line):
            kept_lines.append(line)
        elif kept_lines and kept_lines[-1] == "":
            # Drop the page-break blank line so a paragraph split by the page
            # break becomes contiguous again.
            kept_lines.pop()
    return kept_lines


def is_uppercase_title_line(line: str) -> bool:
    """Return True when the line looks like part of an all-caps title."""
    return (
        line.strip() != ""
        and line == line.upper()
        and any(character.isalpha() for character in line)
    )


def find_top_level_heading(lines: list[str], start_index: int) -> HeadingMatch | None:
    """Return an ARTICLE or EXHIBIT heading starting at the index, if any."""
    label = lines[start_index].strip()
    if TOP_LEVEL_PATTERN.match(label) is None:
        return None
    # Some exhibits put a blank line between the label and the title.
    title_start_index = next(
        (i for i in range(start_index + 1, len(lines)) if lines[i].strip() != ""),
        len(lines),
    )
    title_lines: list[str] = []
    for line in lines[
        title_start_index : title_start_index + MAX_TOP_LEVEL_TITLE_LINES
    ]:
        if not is_uppercase_title_line(line):
            break
        title_lines.append(line.strip())
    if not title_lines:
        return HeadingMatch(markdown=f"# {label}", consumed_line_count=1)
    return HeadingMatch(
        markdown=f"# {label}: {' '.join(title_lines)}",
        consumed_line_count=title_start_index - start_index + len(title_lines),
    )


def is_title_case(text: str) -> bool:
    """Return True when most significant words of the text are capitalized."""
    # Skip letters right after "(" so that "401(k)" does not count as a word.
    words = re.findall(r"(?<![\w(])[A-Za-z][\w'’/-]*", text)
    significant_words = [w for w in words if w.lower() not in TITLE_CASE_EXEMPT_WORDS]
    if not significant_words:
        return False
    capitalized_count = sum(1 for w in significant_words if w[0].isupper())
    return capitalized_count / len(significant_words) >= MIN_CAPITALIZED_WORD_RATIO


def find_section_heading(lines: list[str], start_index: int) -> HeadingMatch | None:
    """Return a "Section N. Title." heading starting at the index, if any."""
    if SECTION_PATTERN.match(lines[start_index]) is None:
        return None
    candidate_lines = lines[start_index : start_index + MAX_SECTION_TITLE_LINES]
    for line_count in range(1, len(candidate_lines) + 1):
        title = " ".join(line.strip() for line in candidate_lines[:line_count])
        if title.endswith("."):
            if not is_title_case(title.split(". ", 1)[1]):
                return None
            return HeadingMatch(markdown=f"## {title}", consumed_line_count=line_count)
    return None


def mark_body_headings(lines: list[str]) -> list[str]:
    """Return the body lines with ARTICLE, EXHIBIT, and Section headings marked."""
    output_lines: list[str] = []
    index = 0
    while index < len(lines):
        heading = find_top_level_heading(lines, index) or find_section_heading(
            lines, index
        )
        if heading is None:
            output_lines.append(lines[index])
            index += 1
            continue
        output_lines.extend(["", heading.markdown, ""])
        index += heading.consumed_line_count
    return output_lines


def restructure_markdown(raw_text: str) -> str:
    """Return the markitdown output with page headers removed and headings marked.

    The front matter before the first standalone ARTICLE or EXHIBIT line, such
    as the table of contents, keeps its lines as they are except for page
    headers.
    """
    lines = remove_page_headers(raw_text.splitlines())
    body_start_index = next(
        (i for i, line in enumerate(lines) if TOP_LEVEL_PATTERN.match(line.strip())),
        len(lines),
    )
    front_matter_lines = lines[:body_start_index]
    body_lines = mark_body_headings(lines[body_start_index:])
    markdown_text = "\n".join(front_matter_lines + body_lines)
    return re.sub(r"\n{3,}", "\n\n", markdown_text).strip() + "\n"


def extract_pdf_text(pdf_path: Path) -> str:
    """Return the plain text that markitdown extracts from the PDF."""
    # Import lazily so the tests of the text processing do not need markitdown.
    from markitdown import MarkItDown

    return MarkItDown().convert(str(pdf_path)).text_content


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf_path", type=Path)
    parser.add_argument("markdown_path", type=Path)
    args = parser.parse_args()
    markdown_text = restructure_markdown(extract_pdf_text(args.pdf_path))
    args.markdown_path.write_text(markdown_text, encoding="utf-8")


if __name__ == "__main__":
    main()
