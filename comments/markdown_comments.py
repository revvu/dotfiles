import sys

from markdown_it import MarkdownIt

PARSER = MarkdownIt("commonmark")


def html_comment_lines(text):
    lines = []
    for token in PARSER.parse(text):
        if token.type == "html_block" and "<!--" in token.content:
            lines.append(token.map[0] + 1)
        for child in token.children or []:
            if child.type == "html_inline" and child.content.startswith("<!--"):
                lines.append(token.map[0] + 1)
    return lines


def main(paths):
    found = False
    for path in paths:
        with open(path, encoding="utf-8") as handle:
            for line in html_comment_lines(handle.read()):
                print(f"{path}:{line}: Markdown comment")
                found = True
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
