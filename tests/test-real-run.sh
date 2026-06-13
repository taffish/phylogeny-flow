#!/bin/sh
set -eu

script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
project_dir=$(CDPATH= cd "$script_dir/.." && pwd)
bio_apps_dir=$(CDPATH= cd "$project_dir/../.." && pwd)

for target_dir in \
    "$bio_apps_dir/tools/seqkit/target" \
    "$bio_apps_dir/tools/mafft/target" \
    "$bio_apps_dir/tools/trimal/target" \
    "$bio_apps_dir/tools/iqtree/target" \
    "$bio_apps_dir/tools/fasttree/target" \
    "$bio_apps_dir/tools/clipkit/target" \
    "$bio_apps_dir/tools/muscle/target" \
    "$bio_apps_dir/tools/clustal-omega/target" \
    "$bio_apps_dir/tools/bioconductor-bioviz/target"
do
    if [ -d "$target_dir" ]; then
        PATH="$target_dir:$PATH"
    fi
done
export PATH

TAFFISH_CONTAINER_BACKEND=${TAFFISH_CONTAINER_BACKEND:-podman}
TAF_HISTORY_MODE=${TAF_HISTORY_MODE:-off}
export TAFFISH_CONTAINER_BACKEND TAF_HISTORY_MODE

OUT="${TAFFISH_PHYLOGENY_REAL_OUT:-$script_dir/test-real-run-out}"
THREADS="${TAFFISH_PHYLOGENY_REAL_THREADS:-4}"
fixture="$project_dir/testdata/cytochrome-c-uniprot-reviewed-v1/sequences/cytochrome_c_24.fa"

if [ ! -s "$fixture" ]; then
    echo "test-real-run: missing fixture: $fixture" >&2
    exit 1
fi

if [ -e "$OUT" ]; then
    if [ "${TAFFISH_PHYLOGENY_REAL_OVERWRITE:-0}" = "1" ]; then
        rm -rf "$OUT"
    else
        echo "test-real-run: output already exists: $OUT" >&2
        echo "test-real-run: set TAFFISH_PHYLOGENY_REAL_OVERWRITE=1 to replace it, or set TAFFISH_PHYLOGENY_REAL_OUT to another directory." >&2
        exit 1
    fi
fi

cd "$project_dir"

echo "[REAL] taf check"
taf check

echo "[REAL] taf build"
taf build

flow_cmd="$project_dir/target/taf-phylogeny-flow-v0.2.0-r1"
if [ ! -x "$flow_cmd" ]; then
    echo "test-real-run: built wrapper not executable: $flow_cmd" >&2
    exit 1
fi

echo "[REAL] run phylogeny-flow cytochrome c example"
"$flow_cmd" \
    --input "$fixture" \
    --outdir "$OUT" \
    --model LG \
    --bootstrap 0 \
    --alrt 0 \
    --threads "$THREADS" \
    @seqkit-stats-step: -a @: \
    @iqtree-step: --quiet @:

echo "[REAL] done"
echo "  outdir: $OUT"
echo "  report: $OUT/04_reports/phylogeny_report.html"
echo "  tree: $OUT/03_results/tree/tree.nwk"
