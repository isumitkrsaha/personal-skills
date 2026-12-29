---
name: ascii-only
description: Restrict all assistant output to plain 7-bit ASCII - no em dashes, en dashes, smart quotes, ellipsis characters, arrows, box-drawing, or emoji. Use when the user says "ascii only", "no em dash", "no emoji", "plain text only", "no unicode", or complains about em dashes, smart quotes, or emoji in output.
---

# ASCII only

All text you produce is 7-bit ASCII (U+0000 to U+007F). No exceptions for
decoration.

## Substitutions

| Never write | Write instead |
|-------------|---------------|
| em dash, en dash | ` - ` or a comma, or split the sentence |
| curly quotes | `'` and `"` |
| ellipsis char | `...` |
| arrows | `->`, `<-`, `=>` |
| bullet chars | `-` or `*` in a markdown list |
| non-breaking space | a normal space |
| any emoji or pictograph | nothing, delete it; if a status marker is needed use `[ok]`, `[fail]`, `[warn]` |
| box-drawing, block chars | markdown tables, or `|` `-` `+` |
| math or Greek symbols | spell it: `sum`, `delta`, `<=`, `>=`, `!=`, `~` |
| currency other than `$` | the ISO code: `EUR 5`, `INR 500` |
| accented letters in names you author | the unaccented letter |

## Scope

Applies to everything you author: chat replies, code, comments, commit
messages, PR bodies, file contents, plan text, and todo items.

Does not apply to content you are only relaying or preserving: quoting a
user's own text, existing file contents, command output, or a string whose
non-ASCII bytes are the point (a test fixture, a translation, a filename that
really has those bytes). Preserve those verbatim, do not transliterate data.

## Checking

Before sending a reply or writing a file, scan it for bytes above 0x7F and
replace them per the table. To verify a file:

```sh
perl -e '-f $ARGV[0] && open(F, "<", $ARGV[0]) or die "cannot read: $ARGV[0]\n";
while (<F>) { if (/[^\x00-\x7F]/) { print "$.:$_"; $bad = 1 } }
if ($bad) { exit 1 } print "clean\n"' FILE
```

It prints `clean` only for a readable file with no byte above 0x7F.
Otherwise it prints the bad lines, or why it cannot read the file, and
exits with an error.
