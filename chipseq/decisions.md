# Decisions

Record of implementation choices made while completing the modules and `main.nf`.

## Structure / style

- All modules follow the existing typed-record style (`nextflow.enable.types = true`, a `record` type
  declared per module, `record(...)` outputs), matching `modules/fastqc` and `modules/trimmomatic`.
- Each module declares its own uniquely named record type (e.g. `BamRec`, `SortedRec`, `FlagRec`) to avoid
  name clashes when all modules are included in `main.nf`.
- Per-sample outputs carry `name` (from the samplesheet) through every step so downstream files are named by sample.
- Per-replicate steps (FINDPEAKS, POS2BED) carry `rep` (`rep1`/`rep2`) instead of `name`, per EXPECTED_OUTPUTS.md.
- Placeholder template `input: sample_id: String / infile: Path` and `output: files("${sample_id}*")` were replaced
  with the actual record inputs/outputs each step needs.
- Labels and containers already present in the templates were kept as-is, with one exception (see below).

## Changes to pieces that were already set up

| File | Change | Why |
|---|---|---|

| `modules/trimmomatic/main.nf` | added `name: sample_id.name` to the output record | Alignment and everything downstream needs the sample name. |
| `modules/trimmomatic/main.nf` | removed `-trimlog`, log is now stderr (`2> ${name}_trim.log`) | `-trimlog` writes one line per read (very large) and MultiQC can't parse it. MultiQC reads the summary Trimmomatic prints to stderr. |
| `main.nf` | `MULTIQC` takes one collected record of FastQC zips + trim logs + flagstat files | Same pattern as project 2; MultiQC should run once over all reports. |
| `nextflow.config` | uncommented `corrtype = 'spearman'` | PLOTCORRELATION reads `params.corrtype`. |

## Tool parameter choices

| Step | Choice | Rationale |
|---|---|---|
| BOWTIE2_BUILD | index written to `bowtie2_index/genome` | Fixed prefix makes it easy to reference as `-x ${index}/genome`. |
| BOWTIE2_ALIGN | `bowtie2 ... \| samtools view -bS -` (default bowtie2 settings, `-U` single-end) | Avoids writing a large SAM. The bowtie2 container has samtools (`/opt/conda/bin/samtools`, checked). |
| SAMTOOLS_IDX | outputs the sorted BAM along with the `.bai` | Downstream deepTools steps need the BAM and its index together. |
| BAMCOVERAGE | default parameters (no normalization, bin size 50) | Matches project defaults. CPM normalization could be added if library sizes differ a lot. |
| MULTIBWSUMMARY | `bins` mode over all 4 bigWigs, labels = sample names | Genome-wide comparison of all samples. |
| PLOTCORRELATION | Spearman, heatmap, `--plotNumbers` | Rank-based, so it is robust to the few very high-signal bins typical of ChIP-seq. Pearson remains available in config. |
| PLOTFINGERPRINT | one plot (`fingerprint_plot.png`) containing all 4 BAMs, labeled by sample | Project page: "generate a fingerprint plot for all of your samples" and publish "plotFingerprint plot" (singular). This overrides the per-sample row in EXPECTED_OUTPUTS.md. |
| COMPUTEMATRIX | `scale-regions`, `-b/-a params.window` (2000 bp), IP bigWigs only, `params.ucsc_genes` | Signal across gene bodies ± 2 kb, per the diagram. |
| TAGDIR | `makeTagDirectory` on the sorted BAM | Diagram: SORT → TAGDIR. |
| FINDPEAKS | `-style factor`, `-i` INPUT tag dir from the same replicate | Transcription-factor-style ChIP with matched input control. |
| Peak pairing (main.nf) | sample name split on `_` → `IP`/`INPUT` and `rep1`/`rep2`, then `join(by: 'rep')` | Works for both `full_samplesheet.csv` (`IP_rep1`) and the subsampled sheet (`IP_rep1_subset`). Typed mode requires `by:` for `join`. |
| BEDTOOLS_INTERSECT | `-a rep1 -b rep2 -f 0.50 -r -u` | Keep rep1 peaks that overlap a rep2 peak by ≥50% reciprocally, each reported once (`-u`). BEDs are sorted by filename so rep1 is always `-a`. |
| BEDTOOLS_REMOVE | `bedtools intersect -v` against `params.blacklist` | Drops any peak that overlaps an ENCODE blacklist region. |
| ANNOTATE | `annotatePeaks.pl <bed> <genome.fa> -gtf <gtf>` | Uses the custom FASTA + GENCODE GTF rather than a preinstalled HOMER genome. |
| FIND_MOTIFS_GENOME | `-size 200`, output dir `motifs/` | HOMER's recommended size for TF peaks. |


## Testing

- `nextflow run main.nf -stub-run -profile local` with `params.subsampled_samplesheet`: 49 tasks completed, 0 failed
  (52 before the fingerprint became a single plot). Each step ran the expected number of times.
- Real run on subsampled data (`-profile singularity,cluster`): all tasks succeeded. HOMER called 0 peaks per replicate
  (≈8.4k tags each), so the reproducible/filtered/annotated peak files are empty. Expected with 10k-read subsamples;
  the full data is needed for real peaks.
- Checked that FINDPEAKS rep1 staged `IP_rep1_subset_tags` + `INPUT_rep1_subset_tags` (and the same for rep2), and
  that BEDTOOLS_INTERSECT received `rep1_peaks.bed` + `rep2_peaks.bed`.

