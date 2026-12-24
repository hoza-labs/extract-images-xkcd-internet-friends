#!/usr/bin/env bash
set -eu

# to facilitate printing the verrrrry tall image here
# this script extracts separate parts of the image as a sequence
# of smaller images that fit nicely on 8.5x11 paper

# defaults
file="xkcd-internet-friends.png"
cuts="${file%.png}.cuts.txt"
outdir="./extracted/"
clean="false"
padding=5

# extract parameters passed as '--flag value'
while [[ $# -gt 0 ]]; do
    case "$1" in
        --file) file="${2}"; shift 2 ;;
        --cuts) cuts="${2}"; shift 2 ;;
        --outdir) outdir="${2}"; shift 2 ;;
        --clean) clean="true"; shift 1 ;;
        --padding) padding="${2}"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

# remove tailing slashes from outdir
outdir="${outdir%/}"

echo "Extracting images"
echo "- from '$file'"
echo "- using cuts from '$cuts'"
echo "- to directory '$outdir'"
echo "- clean mode: $clean"
echo "- padding: $padding"

mkdir -p "$outdir"
if [[ "$clean" == "true" ]]; then
    echo "Cleaning output directory '$outdir'..."
    rm -f "$outdir"/*.png
fi


# we use vips instead of magick for speed and simplicity
# magick command format: magick foo.png -crop WxH+X+Y +repage bar.png
# vips command format: vips crop foo.png bar.png X Y W H
# cuts file format: X Y W H [# comment]
# blank lines and lines that start with # are ignored


while IFS=$'\r\n' read -r line; do
    # ignore blank lines and comments
    [[ -z "$line" || "$line" =~ ^# ]] && continue

    # extract X Y W H from the line
    read -r x y w h _ <<< "$line"
    crop="${x} ${y} ${w} ${h}"

    # generate output filename based on crop parameters
    output="${file%.png}-${crop}.png"
    printf -v output "%s/%s-%0*d-%0*d-%0*d-%0*d.png" \
        "$outdir" "${file%.png}" "$padding" "$x" "$padding" "$y" "$padding" "$w" "$padding" "$h"

    printf -- "- extracting X Y W H: %*s %*s %*s %*s\n" \
        "$padding" "$x" "$padding" "$y" "$padding" "$w" "$padding" "$h"
    # set -x
    vips crop "$file" "$output" "$x" "$y" "$w" "$h"
    { set +x; } 2>/dev/null

done < "$cuts"

echo "Done extracting images."
