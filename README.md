# phylogeny-flow

`phylogeny-flow` is a TAFFISH flow for small, transparent phylogenetic analyses:

```text
homologous FASTA
-> multiple sequence alignment
-> optional alignment trimming
-> phylogenetic tree inference
-> static tree visualization
-> report and provenance
```

It is intended for teaching, examples, small marker-gene/protein analyses, and
paper-supporting reproducible command records. It does not search for homologs,
choose orthologs, infer species trees, or replace large workflow engines.

## Package

- Name: `phylogeny-flow`
- Command: `taf-phylogeny-flow`
- Version: `0.2.0-r1`
- Kind: `flow`
- License: `Apache-2.0`

## Dependencies

The flow pins all core bioinformatics tools as TAFFISH dependencies:

- `taf-seqkit 2.13.0-r2`
- `taf-mafft 7.525-r3`
- `taf-trimal 1.5.1-r1`
- `taf-iqtree 3.1.2-r1`
- `taf-fasttree 2.2.0-r1`
- `taf-clipkit 2.12.0-r1`
- `taf-muscle 5.3-r4`
- `taf-clustal-omega 1.2.4-r1`
- `taf-bioconductor-bioviz 3.23-r2`

The default route is `MAFFT -> trimAl -> IQ-TREE`. FastTree is available as a
fast approximate route. MUSCLE, Clustal Omega and ClipKIT are exposed as
alternate route components. Static tree plots are generated with
`taf-bioconductor-bioviz bioviz-tree` in journal style with readable labels.
The report is bilingual and follows the TAFFISH standalone flow-report
template: the real TAFFISH logo, rendered tree images, evidence tables,
interpretation text, navigation, and report runtime are embedded in one HTML
file for offline review.

## Input

Use one of:

```sh
taf-phylogeny-flow --input sequences.fa --outdir phylogeny-out
taf-phylogeny-flow --alignment aligned.fa --outdir phylogeny-out
```

The input sequences must already be homologous. By default the flow normalizes
FASTA identifiers to Newick-safe IDs and writes `00_inputs/sequence_id_map.tsv`.

## Common Examples

IQ-TREE route:

```sh
taf-phylogeny-flow \
  --input testdata/cytochrome-c-uniprot-reviewed-v1/sequences/cytochrome_c_24.fa \
  --outdir cytc-iqtree-out \
  --model LG \
  --bootstrap 0 \
  --alrt 0 \
  --threads 2
```

FastTree route:

```sh
taf-phylogeny-flow \
  --input testdata/cytochrome-c-uniprot-reviewed-v1/sequences/cytochrome_c_24.fa \
  --outdir cytc-fasttree-out \
  --tree-engine fasttree \
  --model LG \
  --bootstrap 0 \
  --alrt 0 \
  --threads 2
```

Existing alignment route:

```sh
taf-phylogeny-flow \
  --alignment previous-alignment.fa \
  --outdir tree-from-alignment-out \
  --trimmer none \
  --model LG \
  --bootstrap 0 \
  --alrt 0
```

Disable static plotting:

```sh
taf-phylogeny-flow \
  --input sequences.fa \
  --outdir phylogeny-out \
  --plot-tree false
```

## Advanced Step Parameters

The normal flow options cover the stable analysis interface. For special cases,
`0.2.0-r1` also exposes default-empty `@step: ... @:` passthrough slots at each
real TAFFISH tool call. These slots are not used by default, so existing
commands keep the same behavior. They are intended for advanced users who need
an upstream option that the flow does not promote as a first-class parameter.

Available slots:

| Slot | Underlying call |
| --- | --- |
| `@seqkit-stats-step:` | `taf-seqkit seqkit stats` |
| `@mafft-align-step:` | `taf-mafft mafft` |
| `@muscle-align-step:` | `taf-muscle muscle` |
| `@clustalo-align-step:` | `taf-clustal-omega clustalo` |
| `@trimal-trim-step:` | `taf-trimal trimal` |
| `@clipkit-trim-step:` | `taf-clipkit clipkit` |
| `@iqtree-step:` | `taf-iqtree iqtree3` |
| `@fasttree-dna-step:` | `taf-fasttree FastTree` for DNA |
| `@fasttree-protein-step:` | `taf-fasttree FastTree` for protein |
| `@bioviz-tree-step:` | `taf-bioconductor-bioviz bioviz-tree` |

Example:

```sh
taf-phylogeny-flow \
  --input sequences.fa \
  --outdir phylogeny-out \
  --model LG \
  @iqtree-step: --quiet @:
```

Use these slots carefully: they are appended to a specific internal call, so
the requested option must be valid for that upstream tool and compatible with
the flow-managed input/output arguments.

## Output

All generated files are written under the explicit output directory:

```text
<outdir>/
  00_inputs/
    input.fa
    input_summary.tsv
    input_seqkit_stats.tsv
    parameters.tsv
    sequence_id_map.tsv
  01_logs/
    flow.log
    steps/
  02_intermediate/
  03_results/
    alignment/
      aligned.fa
      trimmed.fa
      alignment_stats.tsv
      trimming_summary.tsv
    tree/
      tree.nwk
      tree.unrooted.nwk
      model_summary.tsv
      support_summary.tsv
      plots/
        tree.pdf
        tree.png
        tree.svg
        tree_plot_summary.tsv
        tree_tip_annotations.tsv
        tree_plot_gallery.tsv
        rectangular/
          tree.pdf
          tree.png
          tree.svg
        circular/
          tree.pdf
          tree.png
          tree.svg
      iqtree/
      fasttree/
  04_reports/
    phylogeny_report.html
    commands.sh
    versions.tsv
    methods.txt
    flow_summary.tsv
  run.manifest.json
```

`03_results/tree/tree.nwk` is the canonical final Newick tree.
`03_results/tree/plots/` contains the primary selected layout at top level and
also keeps rectangular and circular layout subdirectories for quick inspection,
reports and teaching examples. If `--plot-layout fan` is selected, a `fan/`
subdirectory is additionally retained for that explicit primary view.
`04_reports/phylogeny_report.html` collects bilingual run metrics, tree layout
gallery, interpretation guidance, biological/bioinformatics context, result
links and provenance tables in a single standalone static report. The displayed
tree figures and readable tables are embedded inside the HTML, while the
ordinary output files remain available in the result directory for reuse.

## Test Data

r1 includes a tiny real formal fixture:

```text
testdata/cytochrome-c-uniprot-reviewed-v1/
```

It contains 24 UniProtKB/Swiss-Prot reviewed eukaryotic cytochrome c protein
sequences, plus accession metadata and checksums. The data are small enough to
ship with the app and do not require a separate data app.

`tests/smoke.sh` uses the tiny `testdata/toy-protein/` fixture. `tests/formal.sh`
and `tests/test-real-run.sh` use the cytochrome c fixture. The real-run script
builds the local wrapper and writes an inspectable example result to
`tests/test-real-run-out/` by default.

The fixture can be regenerated with:

```sh
scripts/fetch-cytochrome-c-fixture.sh
```

## Scientific Boundary

The final tree is a gene/protein tree under the selected sequence set,
alignment, trimming and tree-inference settings. It should not automatically be
interpreted as a species tree. Homolog selection, paralogy, recombination,
taxon sampling, trimming choices and model choices can all affect topology and
support values. The static tree plots are convenience visualizations of the
inferred Newick tree; the canonical downstream result remains
`03_results/tree/tree.nwk`.
