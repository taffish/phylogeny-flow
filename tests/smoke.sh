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

if ! command -v taf >/dev/null 2>&1; then
    echo "smoke: taf command not found in PATH." >&2
    exit 127
fi

if ! command -v taffish >/dev/null 2>&1; then
    echo "smoke: taffish command not found in PATH." >&2
    exit 127
fi

for dep in \
    taf-seqkit-v2.13.0-r2 \
    taf-mafft-v7.525-r3 \
    taf-trimal-v1.5.1-r1 \
    taf-iqtree-v3.1.2-r1 \
    taf-fasttree-v2.2.0-r1 \
    taf-clipkit-v2.12.0-r1 \
    taf-muscle-v5.3-r4 \
    taf-clustal-omega-v1.2.4-r1 \
    taf-bioconductor-bioviz-v3.23-r2
do
    if ! command -v "$dep" >/dev/null 2>&1; then
        echo "smoke: dependency wrapper not found in PATH: $dep" >&2
        exit 127
    fi
done

TAFFISH_CONTAINER_BACKEND=${TAFFISH_CONTAINER_BACKEND:-podman}
export TAFFISH_CONTAINER_BACKEND

tmpdir=$(mktemp -d "$project_dir/.taf-smoke.XXXXXX")
cleanup() {
    cd "$project_dir" 2>/dev/null || :
    rm -rf "$tmpdir"
}
trap cleanup EXIT INT TERM HUP

cd "$project_dir"

echo "[SMOKE] taf check"
taf check

echo "[SMOKE] taf build"
taf build

flow_cmd="$project_dir/target/taf-phylogeny-flow-v0.2.0-r1"
report_check="$project_dir/../../../templates/flow-report/scripts/check-rendered-report.py"
if [ ! -x "$flow_cmd" ]; then
    echo "smoke: built flow command is missing or not executable: $flow_cmd" >&2
    exit 1
fi

echo "[SMOKE] help and version"
"$flow_cmd" --help >/dev/null
"$flow_cmd" --version >/dev/null

run_dir="$tmpdir/run"
mkdir -p "$run_dir"

echo "[SMOKE] phylogeny-flow toy IQ-TREE route"
(
    cd "$run_dir"
    "$flow_cmd" \
        --input "$project_dir/testdata/toy-protein/sequences.fa" \
        --outdir smoke-out \
        --model LG \
        --bootstrap 0 \
        --alrt 0 \
        --threads 1 \
        @seqkit-stats-step: -a @:
)

out="$run_dir/smoke-out"

echo "[SMOKE] output checks"
test -s "$out/00_inputs/input.fa"
test -s "$out/00_inputs/input_summary.tsv"
test -s "$out/00_inputs/input_seqkit_stats.tsv"
test -s "$out/00_inputs/sequence_id_map.tsv"
test -s "$out/01_logs/flow.log"
test -s "$out/03_results/alignment/aligned.fa"
test -s "$out/03_results/alignment/trimmed.fa"
test -s "$out/03_results/alignment/alignment_stats.tsv"
test -s "$out/03_results/alignment/trimming_summary.tsv"
test -s "$out/03_results/tree/tree.nwk"
test -s "$out/03_results/tree/tree.unrooted.nwk"
test -s "$out/03_results/tree/model_summary.tsv"
test -s "$out/03_results/tree/support_summary.tsv"
test -s "$out/03_results/tree/plots/tree.pdf"
test -s "$out/03_results/tree/plots/tree.png"
test -s "$out/03_results/tree/plots/tree.svg"
test -s "$out/03_results/tree/plots/tree_plot_summary.tsv"
test -s "$out/03_results/tree/plots/tree_tip_annotations.tsv"
test -s "$out/03_results/tree/plots/tree_plot_gallery.tsv"
for layout in rectangular circular
do
    test -s "$out/03_results/tree/plots/$layout/tree.pdf"
    test -s "$out/03_results/tree/plots/$layout/tree.png"
    test -s "$out/03_results/tree/plots/$layout/tree.svg"
    test -s "$out/03_results/tree/plots/$layout/tree_plot_summary.tsv"
    grep -F "layout	$layout" "$out/03_results/tree/plots/$layout/tree_plot_summary.tsv" >/dev/null
done
test -s "$out/04_reports/phylogeny_report.html"
test -s "$out/04_reports/commands.sh"
test -s "$out/04_reports/versions.tsv"
test -s "$out/04_reports/methods.txt"
test -s "$out/04_reports/flow_summary.tsv"
test -s "$out/run.manifest.json"

grep -F 'sequence_count	6' "$out/00_inputs/input_summary.tsv" >/dev/null
grep -F 'tree_engine	iqtree' "$out/04_reports/flow_summary.tsv" >/dev/null
grep -F 'taf-mafft-v7.525-r3' "$out/04_reports/commands.sh" >/dev/null
grep -F 'taf-trimal-v1.5.1-r1' "$out/04_reports/commands.sh" >/dev/null
grep -F 'taf-iqtree-v3.1.2-r1' "$out/04_reports/commands.sh" >/dev/null
grep -F 'taf-bioconductor-bioviz-v3.23-r2' "$out/04_reports/commands.sh" >/dev/null
grep -F 'taf-fasttree	2.2.0-r1' "$out/04_reports/versions.tsv" >/dev/null
grep -F 'taf-bioconductor-bioviz	3.23-r2' "$out/04_reports/versions.tsv" >/dev/null
grep -F 'tree_plot_status	generated' "$out/04_reports/flow_summary.tsv" >/dev/null
grep -F 'tree_plot_style	journal' "$out/04_reports/flow_summary.tsv" >/dev/null
grep -F 'tree_plot_gallery_layouts	rectangular,circular' "$out/04_reports/flow_summary.tsv" >/dev/null
grep -F 'tree_plot_label_align	none' "$out/04_reports/flow_summary.tsv" >/dev/null
grep -F 'label_transform	pretty' "$out/03_results/tree/plots/tree_plot_summary.tsv" >/dev/null
grep -F 'layout	rectangular' "$out/03_results/tree/plots/tree_plot_summary.tsv" >/dev/null
grep -F 'data-lang-toggle="zh"' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -F 'data-template="taffish-flow-report"' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -E 'data:image/(svg\+xml|png);base64,[A-Za-z0-9+/=]{40,}' "$out/04_reports/phylogeny_report.html" >/dev/null
if grep -E 'src="data:image/[^;]+;base64,"' "$out/04_reports/phylogeny_report.html" >/dev/null; then
    echo "smoke: report contains an empty embedded image payload." >&2
    exit 1
fi
grep -F 'TAFFISH logo' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -F 'TAFFISH Hub' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -F '系统发育分析报告' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -F 'Tree Layout Gallery' "$out/04_reports/phylogeny_report.html" >/dev/null
grep -F 'seqkit stats -T -a' "$out/04_reports/commands.sh" >/dev/null
grep -F 'rectangular	03_results/tree/plots/rectangular/tree.svg' "$out/03_results/tree/plots/tree_plot_gallery.tsv" >/dev/null
grep -F '"name": "phylogeny-flow"' "$out/run.manifest.json" >/dev/null

if command -v python3 >/dev/null 2>&1; then
    python3 -m json.tool "$out/run.manifest.json" >/dev/null
    if [ -f "$report_check" ]; then
        python3 "$report_check" --require-logo-data-uri "$out/04_reports/phylogeny_report.html" >/dev/null
    fi
fi

stray=$(find "$run_dir" -mindepth 1 -maxdepth 1 ! -name smoke-out -print)
if [ -n "$stray" ]; then
    echo "smoke: flow wrote unexpected files outside outdir:" >&2
    printf '%s\n' "$stray" >&2
    exit 1
fi

echo "[SMOKE] ok"
