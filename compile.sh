#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN_TYP="$ROOT_DIR/main.typ"

fail() {
    echo "Error: $*" >&2
    exit 1
}

for tool in typst pdftk gs; do
    command -v "$tool" >/dev/null || fail "Missing required command: $tool"
done

# Stage on the same filesystem so each completed PDF can be renamed atomically.
work=$(mktemp -d "$ROOT_DIR/.dissertation.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# Typst's pretty JSON puts each string on one line. Only allow simple filenames
# without JSON escapes, path separators or the --input key delimiter.
read_manifest() {
    local manifest line pattern
    pattern='^[[:space:]]*"([1-9][0-9]*) ([^"/\\=]+[.]pdf)",?$'
    manifest=$(typst eval --in "$MAIN_TYP" "$@" --pretty \
        'query(<publication-pdf>).map(it => str(it.location().page()) + " " + it.value)')
    papers=()
    ends=()
    while IFS= read -r line; do
        case "$line" in
            '['|']'|'[]') continue ;;
        esac
        [[ $line =~ $pattern ]] || fail "Invalid publication entry: $line"
        ends+=("${BASH_REMATCH[1]}")
        papers+=("${BASH_REMATCH[2]}")
    done <<< "$manifest"
    (( ${#papers[@]} > 0 )) || fail "No publication covers found in main.typ."
}

page_count() {
    local count
    count=$(pdftk "$1" dump_data | awk '/^NumberOfPages:/ {print $2}') || return 1
    [[ $count =~ ^[1-9][0-9]*$ ]] || fail "Cannot determine page count: $1"
    echo "$count"
}

echo "Reading publications..."
read_manifest
original_papers=("${papers[@]}")
inputs=()
counts=()
added=0
for pdf in "${papers[@]}"; do
    path="$ROOT_DIR/paper/$pdf"
    [[ -f $path ]] || fail "Missing paper PDF: $path"
    pages=$(page_count "$path")
    counts+=("$pages")
    inputs+=(--input "pages-$pdf=$pages")
    added=$((added + pages))
done

echo "Compiling thesis..."
typst compile "${inputs[@]}" "$MAIN_TYP" "$work/main.pdf"
# Page numbering can change the layout. Query the same inputs used for the PDF.
read_manifest "${inputs[@]}"
(( ${#papers[@]} == ${#original_papers[@]} )) || fail "Publication count changed during build."
pdftk "$work/main.pdf" dump_data_utf8 output "$work/main.txt"
total=$(awk '/^NumberOfPages:/ {print $2}' "$work/main.txt")
[[ $total =~ ^[1-9][0-9]*$ ]] || fail "Cannot determine thesis page count."

# PDFtk handles are uppercase letters. Use M for the thesis and P, PP, ... for papers.
sources=("M=$work/main.pdf")
ranges=()
handle=
start=1
for i in "${!papers[@]}"; do
    [[ ${papers[i]} == "${original_papers[i]}" ]] || fail "Publication list changed during build."
    end=${ends[i]}
    (( start <= end && end <= total )) || fail "Invalid insertion page $end for ${papers[i]}"
    echo "Inserting ${papers[i]} (${counts[i]} pages) after thesis page $end"
    scaled="$work/paper-$i.pdf"
    gs -q -o "$scaled" -sDEVICE=pdfwrite -sPAPERSIZE=a4 -dPDFFitPage "$ROOT_DIR/paper/${papers[i]}"
    handle+=P
    sources+=("$handle=$scaled")
    ranges+=("M$start-$end" "$handle")
    echo "$end ${counts[i]}" >> "$work/insertions.txt"
    start=$((end + 1))
done
if (( start <= total )); then
    ranges+=("M$start-end")
fi
pdftk "${sources[@]}" cat "${ranges[@]}" output "$work/merged.pdf"

# Keep document metadata and shift bookmarks only for papers preceding their target.
awk '
    NR == FNR { inserted[$1] = $2; next }
    /^BookmarkPageNumber:/ {
        page = $2
        for (after in inserted)
            if (after + 0 < page) $2 += inserted[after]
    }
    /^(Info|Bookmark)/
' "$work/insertions.txt" "$work/main.txt" > "$work/metadata.txt"
pdftk "$work/merged.pdf" update_info_utf8 "$work/metadata.txt" output "$work/dissertation.pdf"

expected=$((total + added))
actual=$(page_count "$work/dissertation.pdf")
[[ $actual == "$expected" ]] || fail "Expected $expected pages, got $actual."
mv -f "$work/main.pdf" "$ROOT_DIR/main.pdf"
mv -f "$work/dissertation.pdf" "$ROOT_DIR/dissertation.pdf"
echo "Wrote dissertation.pdf ($actual pages)."
