

# Provided Diagram

```mermaid
flowchart TD
    samplesheet[/"Samplesheet (CSV)<br/>paired-end FASTQ reads"/]
    genome[/"Reference genome FASTA"/]
    gtf[/"GTF annotation"/]

    samplesheet --> fastqc["FASTQC"]
    genome --> index["STAR genomeGenerate"]
    gtf --> index
    samplesheet --> align["STAR align"]
    index --> align
    align -->|BAM| verse["VERSE"]
    gtf --> verse
    verse --> concat["Concatenate VERSE counts"]
    gtf --> parse["Parse GTF<br/>(gene IDs → gene names)"]

    fastqc --> multiqc["MultiQC"]
    align -->|logs| multiqc

    multiqc --> multiqc_out[("MultiQC report")]
    concat --> counts_out[("Counts matrix")]
    parse --> map_out[("Gene ID / name mapping")]
```

# Inputs

> There are 6 samples, all under the name column. They are named control_rep1, control_rep2, control_rep3, exp_rep1, exp_rep2, exp_rep3. 

# Outputs

Per Sample:
- gene counts
- fastqc

Per pipeline run: 
- indexed reference genome
-STAR align with samples aligned to reference genome
- concatenated count matrix with each sample as a column
- multiqc with STAR and fastqc
- gene ID annotation file



Per R analysis:

- DESeq2 differential expression (exp v. control) 
- PCA plot for counts/ sample distance matrix
- up-regulated and down-regulated gene lists
- fgsea
- volcano plot 


# Pipeline Steps

## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| fastqc  | raw reads | fastq reads |
| STAR align | raw reads | fastq reads, STAR genomeGenerate|
| STAR genomeGenerate  | reference fasta, GTF annotation | downloads |
| parse GTF | GTF annotation | reference gtf |
| MultiQC | log file, fastqc file | STAR align, fastqc|
| VERSE | BAM file | BAM conversion  |
| concat counts | VERSE counts matrices | VERSE |


# Development Workflow


# Environment and Reproducibility

 [Pipeline Containers](https://github.com/bu-cds-bf528/pipeline_containers)


| Tool | Env file | Version |
|---|---|---|
| fastqc |  | 0.12.1 |
| STAR |  | 2.7.11b |
| MultiQC  |  | 1.33 |
| VERSE |  | 0.1.5 |
| pandas |  | 3.0.1 |
|  |  |  |


# Resource Requirements

| CPUs | RAM | Label | Process |
|---|---|---|---|
| 1 | 5 | single  | fastqc |
| 1 | 0 | single  | parse_gtf |
| 16 | 40 | high | index |
| 16 | 30 | high | align |
| 1 | 0 | single |  verse |
| 1 | 10 | single | multiqc  |
| 1  |5  | single | concat_cts |

# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.


# Validation Table



| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Sequencing quality control | default | high | fastqc had no obvious warning or signs that there were issues with the sample quality. |
| Genome indexing | default, with   | high | correct indexing files were present and a bam file was generated|
| Alignment | default with --outSAMtype BAM SortedByCoordinate used to output a BAM file type for downstream analysis | high | the alignment results were high above 95% and a bam file was output with necessary information. |
| Quantification | default | medium | counts were generated for each samples and each file had correct naming from the VERSE output |
| Counts concatenation | default | high | matrix had all samples concatenated together with values for the correct gene from the specified row. |
| GTF parsing | default  | medium  | Output gave correct columns as needed for downstream analysis.|
| QC aggregation & reporting | default | high | The multiqc gave correct file output with all reads listed  |
| Differential Expression | default (condition) | medium| The condition was used in the design which gave a PCA with distinct clusters. However, additional covariates were not known and could improve design.|

