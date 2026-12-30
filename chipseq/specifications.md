
> **Note:** Sections marked **Instructions:** are scaffolding to guide you. Delete every
> instruction block (and the Example Table) once you've filled in the section, so the final
> document contains only your specifications.

# Provided Diagram

```mermaid
flowchart TD
    samples[/"samplesheet.csv<br>IP & INPUT, rep1 & rep2"/]
    genome[/"params.genome<br>hg38 FASTA"/]
    gtf[/"params.gtf"/]
    blacklist[/"params.blacklist<br>ENCODE blacklist BED"/]
    genebed[/"UCSC hg38 gene BED"/]

    FASTQC["FASTQC"]
    TRIM["TRIMMOMATIC"]
    BUILD["BOWTIE2_BUILD"]
    ALIGN["BOWTIE2_ALIGN"]
    SORT["SAMTOOLS_SORT"]
    INDEX["SAMTOOLS_INDEX"]
    FLAGSTAT["SAMTOOLS_FLAGSTAT"]
    MULTIQC["MULTIQC"]
    BAMCOV["BAMCOVERAGE"]
    MBWS["MULTIBWSUMMARY"]
    PLOTCOR["PLOTCORRELATION"]
    CMATRIX["COMPUTEMATRIX"]
    PROFILE["PLOTPROFILE"]
    TAGDIR["MAKETAGDIR"]
    PEAKS["FINDPEAKS"]
    POS2BED["POS2BED"]
    INTERSECT["BEDTOOLS_INTERSECT"]
    FILTER["BEDTOOLS_REMOVE_BLACKLIST"]
    ANNOTATE["ANNOTATEPEAKS"]
    MOTIFS["FINDMOTIFSGENOME"]

    samples --> FASTQC
    samples --> TRIM
    genome --> BUILD
    TRIM -- trimmed reads --> ALIGN
    BUILD -- index --> ALIGN
    ALIGN -- BAM --> SORT
    SORT --> INDEX
    SORT --> FLAGSTAT
    FASTQC -- zip --> MULTIQC
    TRIM -- log --> MULTIQC
    FLAGSTAT --> MULTIQC
    INDEX -- sorted BAM + BAI --> BAMCOV
    BAMCOV -- all bigWigs --> MBWS
    MBWS --> PLOTCOR
    BAMCOV -- IP bigWigs only --> CMATRIX
    genebed --> CMATRIX
    CMATRIX --> PROFILE
    SORT --> TAGDIR
    TAGDIR -- IP + INPUT per replicate --> PEAKS
    PEAKS --> POS2BED
    POS2BED -- rep1 + rep2 BEDs --> INTERSECT
    INTERSECT --> FILTER
    blacklist --> FILTER
    FILTER --> ANNOTATE
    FILTER --> MOTIFS
    genome --> ANNOTATE
    gtf --> ANNOTATE
    genome --> MOTIFS
```


# Objective

> **Instructions:** Based on the diagram above, write a short paragraph describing the
> workflow. You can use the template from the first project as inspiration.
>
> *The read data will be indexed with the reference genome and then aligned to the reference genome. Then after processing steps as going from SAM to BAM files then to BigWig files with the coverage tracks that can be used to calculate read coverage. Findpeaks and Pos2Bed can be used to annotate the peaks and find the motifs.   *

# Inputs

> **Instructions:** Describe the starting data, including:
>
> 1. How many samples?
> 2. Where and how are the samples recorded? (i.e. a samplesheet with columns named X, Y, Z, etc.)
>
> *There are two samples, with each sample having the INPUT and IP. The sample are recording in a spreadsheet `full_samplesheet.csv` with the prefix being `INPUT ` or `IP` then `rep1` or `rep2`*

# Outputs

Per Sample:
- bigwig files
- reproducible/filtered BED file
- annotated peaks
- peak calling results 



Per pipeline run:

- multiqc html
- correlation plot
- signal intensity plot
- motif enrichment results 


# Pipeline Steps

> **Instructions:** Fill in one row per process in the pipeline. Derive the step list from the
> Objective and Outputs sections above. "Depends on" should name the upstream step(s) whose output
> this step consumes (used for wiring channels). Try to list only the minimum set of files needed
> for the next step. 


## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| QC | sample reads | params |
| Trimming | sample reads | params |
| Index genome | params.genome| |
| Alignment | trimmed reads, indexed genome | indexed genome | 
| Sort and index bam | aligned reads | alignment | 
| alignment stats | aligned reads | flagstat
| Aggregate QC | .log, _fastqc.zip, _flagstat.txt | fastqc, alignment, samtools flag |
| Coverage tracks | sorted .bam, .bai | samtools_index|
| Summarize bigWigs | all  bigwigs | bam coverage |
| Correlation plot | multibw summary | big wig summary | 
| Fingerprint plot | .bam, .bai   | samtools_sort| 
| Tag directories | sorted .bam files | samtools_sort | 
| Peak calling | IP+ input per replicate | tag directories| 
| Peaks to BED | peak txt | find peaks  | 
| Reproducible peaks | rep1 and rep2 .bed | pos2bed|
| Blacklist filtering | peaks .bed, params.blacklist, encode blacklist .bed | reproducible peaks |
| Motif finding | filtered .bed, params.genome | blacklist filtering |
| Annotate peaks | params.genome, blacklist filtered, params.gtf | blacklist filtered |
| Signal matrix | IP bigwigs, UCSC BED file| sam coverage, samtools |
| Signal profile | .matrix file |computeMatrix |
# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. All of
the stub runs should use the name from the CSV to identify outputs by their name.

# Environment and Reproducibility
For this project, we are switching over to using Docker containers through Singularity.

| Tool | Env file | Version |
|---|---|---|
| fastqc  | ghcr.io/bu-cds-bf528/fastqc:latest | 0.12.1 |
| multiqc | ghcr.io/bu-cds-bf528/multiqc:latest | 1.33 |
| bowtie2 | ghcr.io/bu-cds-bf528/bowtie2:latest | 2.5.5 |
| deepTools | ghcr.io/bu-cds-bf528/deeptools:latest | 3.5.6 |
| trimmomatic | ghcr.io/bu-cds-bf528/trimmomatic:latest | 0.40 |
| samtools | ghcr.io/bu-cds-bf528/samtools:latest | 1.23 |
| bedtools | ghcr.io/bu-cds-bf528/bedtools:latest | 2.31.1 |
| Homer | ghcr.io/bu-cds-bf528/homer_samtools:latest | 5.1 |

# Resource Requirements

| CPUs | RAM | Label | Rationale |
|---|---|---|---|
| 1 | N/A | single | Single-threaded or lightweight steps |
| 4 | N/A | low | Moderate steps that load whole genome |
| 8 | N/A | medium | Multithreaded steps on per sample files |
| 16 | N/A | high | The heaviest genome size steps- need the whole genome or index in memory. |



# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

# Out of Scope


# Validation Table

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Adapter & quality trimming| ILLUMINACLIP:TruSeq3-SE.fa:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 recommended single-end settings. Removes TruSeq adapters, trims low-quality ends (Q<3) and 4-base windows averaging Q<15, and drops reads shorter than 36 bp | high  | trimming matching expected and results are checked in fastqc/multiqc |
| Alignment | default  | High | Check the mapped % in samtools flagstat / MultiQC for each sample. Expect >80% mapped for human ChIP-seq, with similar rates across samples. |
| Alignment QC | default | High | look at flagstat outputs in order to make sure matches expected |
| Coverage tracks  | default | High | Confirm a bigWig is made for every sample, then load the tracks in IGV and look for clear IP peaks over flat INPUT signal. The plotProfile for the IPs should show signal enriched at the TSS. |
| Sample correlation | -c spearman, spearman is rank-based, so a few very high-signal don't skew the correlation | Medium | Look at the correlation heatmap. Replicates of the same type should correlate most strongly and cluster together (IP with IP, INPUT with INPUT). |
| Peak calling |-style factor since we are looking a transcription factors | Medium | Check the number of peaks per replicate in the HOMER output (expect thousands, similar between replicates). Spot-check top peaks in IGV against the INPUT track. |
| Reproducible peaks  | -f .50 -r -u  so that only looked at 50% similarity that is reciprocal | medium | Count peaks before and after the intersect. The reproducible set should be a reasonable fraction of the smaller replicate, not near zero or nearly all of it. |
| Blacklist filtering  | -v only reporting entries in reads that don't overlap with blacklist | high | Compare peak counts before and after filtering (expect only a small loss), and check that no remaining peak overlaps the blacklist (`bedtools intersect -u` returns nothing). |
| Peak annotation  | default | High | Check that every filtered peak is annotated and look at the distribution of genomic features. A TF like RUNX1 should be enriched at promoter-TSS regions compared with the genome background. |
| Motif finding  | `-size 200` HOMER's recommended region size for transcription factor peaks  | medium | Check knownResults.txt / homerResults.html. The RUNX/RUNX1 motif should be at or near the top with a highly significant p-value. |

