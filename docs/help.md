phylogeny-flow 0.2.0-r1

Purpose:
  Build a small, reproducible phylogeny workflow from homologous FASTA
  sequences or an existing multiple-sequence alignment, then write alignment,
  trimmed alignment, inferred tree, static tree plots, a bilingual HTML report,
  logs, commands, versions, methods, and a manifest under one explicit output
  directory.

Flow family role:
  This is the first TAFFISH phylogeny flow. It can be run directly for small
  gene/protein tree analyses, teaching examples, method checks, and article
  demonstrations. The stable canonical output is the Newick tree under
  03_results/tree/tree.nwk; static plots and the HTML report are interpretation
  and communication layers around that tree.

Usage:
  taf-phylogeny-flow \
    --input sequences.fa \
    --outdir phylogeny-out \
    [options]

  taf-phylogeny-flow \
    --alignment aligned.fa \
    --outdir phylogeny-out \
    [options]

Required inputs:
  Provide --input or --alignment, not both:

  --input PATH, -i PATH
      Unaligned homologous protein or DNA FASTA. The flow aligns these
      sequences before trimming and tree inference.

  --alignment PATH, -a PATH
      Existing aligned FASTA. Alignment rows must have the same length. This
      route skips the aligner and records aligner=none.

Required output:
  --outdir PATH, -o PATH
      Dedicated output directory. Existing directories are refused unless
      --force is set.

Main options:
  --seq-type auto|dna|protein
      Sequence type. Default: auto.

  --aligner mafft|muscle|clustalo|none
      Aligner for raw FASTA input. Default: mafft.
      Existing-alignment input forces aligner=none.

  --trimmer trimal|clipkit|none
      Alignment trimming step. Default: trimal.

  --threads N, -t N
      Thread count for supported tools. Default: 4.

  --sanitize-ids true|false
      Normalize FASTA IDs to Newick-safe identifiers and write
      00_inputs/sequence_id_map.tsv. Default: true.

Tree inference options:
  --tree-engine iqtree|fasttree
      Tree inference engine. Default: iqtree.
      iqtree is the stricter model-based default route; fasttree is a faster
      approximate route.

  --model MODEL
      IQ-TREE model. Use auto for MFP. Default: auto.

  --bootstrap N
      IQ-TREE UFBoot replicates. Use 0 to disable. Default: 1000.

  --alrt N
      IQ-TREE SH-aLRT replicates. Use 0 to disable. Default: 1000.

  --seed N
      Random seed for supported tree inference modes. Default: 20260528.

Plot and report options:
  --plot-tree true|false
      Generate static tree plots with taf-bioconductor-bioviz bioviz-tree.
      The bundled plot route uses journal style, readable labels, no dotted
      guide lines, and an automatic scale bar. Default: true.

  --plot-layout rectangular|circular|fan
      Primary static tree plot layout copied to 03_results/tree/plots/tree.*.
      The report keeps rectangular and circular layout subdirectories by
      default. If fan is selected here, a fan subdirectory is also retained for
      that explicit primary view. Default: rectangular.

  --plot-formats pdf,png,svg
      Comma-separated static tree plot formats. Default: pdf,png,svg.

  --force
      Replace phylogeny-flow outputs under an existing --outdir.

Advanced step parameters:
  Most users should use the stable flow options above. Advanced users may pass
  extra options directly to selected underlying TAFFISH tool calls with
  @step: ... @:. These slots are empty by default and do not change normal
  runs.

  Available step slots:
      @seqkit-stats-step:
      @mafft-align-step:
      @muscle-align-step:
      @clustalo-align-step:
      @trimal-trim-step:
      @clipkit-trim-step:
      @iqtree-step:
      @fasttree-dna-step:
      @fasttree-protein-step:
      @bioviz-tree-step:

  Example:
      taf-phylogeny-flow --input sequences.fa --outdir out \
        @iqtree-step: --quiet @:

Output tree:
  <outdir>/00_inputs/
      Original input copy, working FASTA/alignment snapshot, input summaries,
      parameters.tsv, and sequence_id_map.tsv.

  <outdir>/01_logs/
      flow.log and per-step logs.

  <outdir>/02_intermediate/
      Safe-id FASTA, raw/trimmed working alignments, and tree work files.

  <outdir>/03_results/alignment/
      aligned.fa, trimmed.fa, alignment_stats.tsv, and trimming_summary.tsv.

  <outdir>/03_results/tree/
      tree.nwk, tree.unrooted.nwk, model_summary.tsv, support_summary.tsv,
      selected IQ-TREE/FastTree native outputs, and static plots under plots/.

  <outdir>/03_results/tree/plots/
      Primary tree.pdf/tree.png/tree.svg, tree_plot_summary.tsv,
      tree_tip_annotations.tsv, tree_plot_gallery.tsv, and layout
      subdirectories for rectangular and circular views.

  <outdir>/04_reports/
      phylogeny_report.html, commands.sh, versions.tsv, methods.txt, and
      flow_summary.tsv. phylogeny_report.html embeds the TAFFISH logo,
      rendered tree plots, evidence tables, interpretation text, and
      navigation in one standalone file for offline review.

  <outdir>/run.manifest.json
      Machine-readable run manifest.

Report contents:
  The HTML report is a static bilingual TAFFISH project report with the real
  TAFFISH logo embedded in the HTML, one-click English/Chinese switching,
  active sidebar navigation, TAFFISH ecosystem links, overview metrics, route
  summary, embedded tree plots, evidence tables, interpretation guidance,
  deliverable links, methods, versions, command provenance, and manifest
  pointers.

  The top-level 03_results/tree/plots/tree.* files contain the primary layout
  selected by --plot-layout. Rectangular and circular layout subdirectories are
  produced by default. A fan subdirectory is produced only when --plot-layout
  fan is selected.

Examples:
  taf-phylogeny-flow \
    --input testdata/cytochrome-c-uniprot-reviewed-v1/sequences/cytochrome_c_24.fa \
    --outdir cytc-iqtree-out \
    --model LG \
    --bootstrap 0 \
    --alrt 0 \
    --threads 2

  taf-phylogeny-flow \
    --input testdata/cytochrome-c-uniprot-reviewed-v1/sequences/cytochrome_c_24.fa \
    --outdir cytc-fasttree-out \
    --tree-engine fasttree \
    --model LG \
    --bootstrap 0 \
    --alrt 0

Dependencies:
  taf-seqkit 2.13.0-r2
  taf-mafft 7.525-r3
  taf-trimal 1.5.1-r1
  taf-iqtree 3.1.2-r1
  taf-fasttree 2.2.0-r1
  taf-clipkit 2.12.0-r1
  taf-muscle 5.3-r4
  taf-clustal-omega 1.2.4-r1
  taf-bioconductor-bioviz 3.23-r2

Boundaries:
  phylogeny-flow assumes the input sequences are already homologous. It does
  not search databases, select orthologs, build species trees, perform
  time-calibration, run Bayesian inference, perform ancestral reconstruction,
  or provide an interactive tree platform. FastTree is a fast approximate
  route; use IQ-TREE for the default stricter model-based route. Static plots
  are convenience views of 03_results/tree/tree.nwk. The report includes
  biological and bioinformatics interpretation guidance, but it does not
  replace expert review of homology, orthology, sampling, alignment quality,
  support values, or model choice.

Wrapper options:
  -h, --help       Show this help.
  -v, --version    Show package and command version.
  --compile        Print generated shell code instead of running it.

Detailed documentation:
  https://github.com/taffish/phylogeny-flow
