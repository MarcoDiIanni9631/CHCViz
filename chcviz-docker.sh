#!/bin/bash
# Runs chcviz.py inside the Docker image.
# chcviz.py works in the current folder (it needs ./eld, swilgt_pl2dot.pl and
# dot_dias/ there) and then moves the results next to the input file.
# So it runs in a temporary folder next to the input, on the same disk.
args=(); target=""
for a in "$@"; do
    if [ -e "$a" ]; then
        a=$(readlink -f "$a")
        [ -z "$target" ] && { [ -d "$a" ] && target="$a" || target=$(dirname "$a"); }
    fi
    args+=("$a")
done
[ -z "$target" ] && exec python3 /opt/CHCViz/chcviz.py "$@"   # usage message
tmp=$(mktemp -d "$target/.chcviz_tmp.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
ln -s /opt/eldarica/eld "$tmp/eld"
cp /opt/CHCViz/swilgt_pl2dot.pl "$tmp/"
mkdir "$tmp/dot_dias"
cd "$tmp" && python3 /opt/CHCViz/chcviz.py "${args[@]}"
