from markdown_comments import html_comment_lines

CASES = {
    "<!-- x -->\n": [1],
    "# Title\n\nProse.\n\n<!--\nmany\nlines\n-->\n": [5],
    "Text <!-- inline --> more.\n": [1],
    "Inline `<style>` code first.\n\n<!-- x -->\n": [3],
    "`<!-- in a code span -->`\n": [],
    "```\n<!-- in a fence -->\n```\n": [],
    "    <!-- in an indented code block -->\n": [],
    "<div>html, no comment</div>\n": [],
    "&lt;!-- escaped --&gt;\n": [],
}

failures = [(text, html_comment_lines(text), want) for text, want in CASES.items() if html_comment_lines(text) != want]
for text, got, want in failures:
    print(f"markdown_comments: {text!r} gave {got}, want {want}")
if failures:
    raise SystemExit(1)
print(f"markdown_comments: {len(CASES)} cases passed")
