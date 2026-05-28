#!/bin/sh
set -eu

script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
project_dir=$(CDPATH= cd "$script_dir/.." && pwd)
fixture_dir="$project_dir/tests/fixtures/cytochrome-c-uniprot-reviewed-v1"
seq_dir="$fixture_dir/sequences"
meta_dir="$fixture_dir/metadata"
expected_dir="$fixture_dir/expected"

mkdir -p "$seq_dir" "$meta_dir" "$expected_dir"

accessions="$meta_dir/source_accessions.tsv"
sequences="$seq_dir/cytochrome_c_24.fa"
metadata="$meta_dir/sequence_metadata.tsv"
checksums="$meta_dir/checksums.tsv"
expected="$expected_dir/expected_summary.tsv"

cat > "$accessions" <<'EOF'
safe_id	accession	organism	group	length	uniprot_url	fasta_url
human	P99999	Homo sapiens	mammal/primate	105	https://www.uniprot.org/uniprotkb/P99999/entry	https://rest.uniprot.org/uniprotkb/P99999.fasta
chimpanzee	P99998	Pan troglodytes	mammal/primate	105	https://www.uniprot.org/uniprotkb/P99998/entry	https://rest.uniprot.org/uniprotkb/P99998.fasta
gorilla	Q6WUX8	Gorilla gorilla gorilla	mammal/primate	105	https://www.uniprot.org/uniprotkb/Q6WUX8/entry	https://rest.uniprot.org/uniprotkb/Q6WUX8.fasta
rhesus_macaque	P00002	Macaca mulatta	mammal/primate	105	https://www.uniprot.org/uniprotkb/P00002/entry	https://rest.uniprot.org/uniprotkb/P00002.fasta
horse	P00004	Equus caballus	mammal/laurasiatheria	105	https://www.uniprot.org/uniprotkb/P00004/entry	https://rest.uniprot.org/uniprotkb/P00004.fasta
bovine	P62894	Bos taurus	mammal/laurasiatheria	105	https://www.uniprot.org/uniprotkb/P62894/entry	https://rest.uniprot.org/uniprotkb/P62894.fasta
pig	P62895	Sus scrofa	mammal/laurasiatheria	105	https://www.uniprot.org/uniprotkb/P62895/entry	https://rest.uniprot.org/uniprotkb/P62895.fasta
rabbit	P00008	Oryctolagus cuniculus	mammal/lagomorph	105	https://www.uniprot.org/uniprotkb/P00008/entry	https://rest.uniprot.org/uniprotkb/P00008.fasta
mouse	P62897	Mus musculus	mammal/rodent	105	https://www.uniprot.org/uniprotkb/P62897/entry	https://rest.uniprot.org/uniprotkb/P62897.fasta
rat	P62898	Rattus norvegicus	mammal/rodent	105	https://www.uniprot.org/uniprotkb/P62898/entry	https://rest.uniprot.org/uniprotkb/P62898.fasta
kangaroo	P00014	Macropus giganteus	mammal/marsupial	105	https://www.uniprot.org/uniprotkb/P00014/entry	https://rest.uniprot.org/uniprotkb/P00014.fasta
chicken	P67881	Gallus gallus	bird	105	https://www.uniprot.org/uniprotkb/P67881/entry	https://rest.uniprot.org/uniprotkb/P67881.fasta
mallard	P00020	Anas platyrhynchos	bird	105	https://www.uniprot.org/uniprotkb/P00020/entry	https://rest.uniprot.org/uniprotkb/P00020.fasta
king_penguin	P00017	Aptenodytes patagonicus	bird	105	https://www.uniprot.org/uniprotkb/P00017/entry	https://rest.uniprot.org/uniprotkb/P00017.fasta
alligator	P81280	Alligator mississippiensis	reptile	105	https://www.uniprot.org/uniprotkb/P81280/entry	https://rest.uniprot.org/uniprotkb/P81280.fasta
snapping_turtle	P00022	Chelydra serpentina	reptile	105	https://www.uniprot.org/uniprotkb/P00022/entry	https://rest.uniprot.org/uniprotkb/P00022.fasta
bullfrog	P00024	Aquarana catesbeiana	amphibian	105	https://www.uniprot.org/uniprotkb/P00024/entry	https://rest.uniprot.org/uniprotkb/P00024.fasta
zebrafish	Q6IQM2	Danio rerio	fish	104	https://www.uniprot.org/uniprotkb/Q6IQM2/entry	https://rest.uniprot.org/uniprotkb/Q6IQM2.fasta
common_carp	P00026	Cyprinus carpio	fish	104	https://www.uniprot.org/uniprotkb/P00026/entry	https://rest.uniprot.org/uniprotkb/P00026.fasta
honeybee	P00038	Apis mellifera	invertebrate/insect	108	https://www.uniprot.org/uniprotkb/P00038/entry	https://rest.uniprot.org/uniprotkb/P00038.fasta
c_elegans	P19974	Caenorhabditis elegans	invertebrate/nematode	111	https://www.uniprot.org/uniprotkb/P19974/entry	https://rest.uniprot.org/uniprotkb/P19974.fasta
budding_yeast	P00044	Saccharomyces cerevisiae S288c	fungus	109	https://www.uniprot.org/uniprotkb/P00044/entry	https://rest.uniprot.org/uniprotkb/P00044.fasta
arabidopsis	P29380	Arabidopsis thaliana	plant	112	https://www.uniprot.org/uniprotkb/P29380/entry	https://rest.uniprot.org/uniprotkb/P29380.fasta
rice	Q0DI31	Oryza sativa subsp. japonica	plant	112	https://www.uniprot.org/uniprotkb/Q0DI31/entry	https://rest.uniprot.org/uniprotkb/Q0DI31.fasta
EOF

: > "$sequences"
printf 'safe_id\taccession\torganism\tgroup\texpected_length\tobserved_length\n' > "$metadata"

tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/taf-phylogeny-cytc.XXXXXX")
cleanup() {
    rm -rf "$tmpdir"
}
trap cleanup EXIT INT TERM HUP

tail -n +2 "$accessions" | while IFS='	' read -r safe_id accession organism group length uniprot_url fasta_url
do
    fasta_tmp="$tmpdir/$accession.fasta"
    curl -fsSL "$fasta_url" -o "$fasta_tmp"
    observed_length=$(awk 'BEGIN{n=0} !/^>/ {gsub(/[ \t\r]/, ""); n += length($0)} END{print n}' "$fasta_tmp")
    {
        printf '>%s|%s|%s\n' "$safe_id" "$accession" "$organism"
        awk '!/^>/ {gsub(/[ \t\r]/, ""); print toupper($0)}' "$fasta_tmp"
    } >> "$sequences"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$safe_id" "$accession" "$organism" "$group" "$length" "$observed_length" >> "$metadata"
done

hash_file() {
    path="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$path" | awk '{print $1}'
    else
        shasum -a 256 "$path" | awk '{print $1}'
    fi
}

{
    printf 'metric\tvalue\n'
    printf 'dataset_id\tcytochrome-c-uniprot-reviewed-v1\n'
    printf 'source\tUniProtKB/Swiss-Prot reviewed entries\n'
    printf 'sequence_type\tprotein\n'
    printf 'sequence_count\t24\n'
    printf 'min_length\t104\n'
    printf 'max_length\t112\n'
    printf 'recommended_formal_iqtree_model\tLG\n'
    printf 'recommended_formal_bootstrap\t0\n'
    printf 'recommended_formal_alrt\t0\n'
} > "$expected"

{
    printf 'path\tsha256\n'
    for path in "$accessions" "$sequences" "$metadata" "$expected"; do
        rel=${path#"$project_dir/"}
        printf '%s\t%s\n' "$rel" "$(hash_file "$path")"
    done
} > "$checksums"

printf 'Wrote %s\n' "$sequences"
