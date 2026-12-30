# Objective

The pipeline takes paired-end short reads and long reads and generates a polished genome assembly.
It filters and assembles the long reads with Filtlong and Flye, aligns quality-controlled short reads
to the assembly with Bowtie2, sorts them with Samtools, and polishes the assembly with Pilon.
BUSCO, PROKKA, and QUAST assess and annotate the final assembly.

# Inputs

Samplesheet (CSV: name, long_reads, short1, short2)

NCBI dataset download

# Outputs

Per set of reads for each species (short and long):
- QC reports for short reads
- Filtered long reads
- Draft genome assembly
- Polished genome assembly
- BUSCO outputs
- QUAST outputs for the unpolished and polished assembly
- Genome annotation output from Prokka

# Pipeline Steps

| Step | Input type | Depends on |
|---|---|---|
| FASTQC | FASTQ reads from `params.reads` | Samplesheet |
| FILTLONGER | FASTQ reads | Samplesheet |
| FLYE | Filtered FASTQ reads | FILTLONGER |
| BOWTIE2_INDEX | Short-read FASTQ files | Samplesheet |
| BOWTIE2_ALIGN | Short-read FASTQ files, assembly index | BOWTIE2_INDEX |
| SAMTOOLS_SORT | Bowtie2 BAM file | BOWTIE2_ALIGN |
| PILON | Flye assembly and BAM file | FLYE, SAMTOOLS_SORT |
| PROKKA | FASTA assembly | PILON |
| BUSCO | FASTA assembly | PILON |
| QUAST | Polished/unpolished assembly, reference genome | PILON, NCBI_DATASETS, FLYE |

# Environment and Reproducibility

Conda environments are defined per tool in the `envs/` directory.

| Tool | Env file | Version pinned |
|---|---|---|
| FASTQC | `envs/fastqc_env.yml` | fastqc=0.12.1 |
| Filtlong | `envs/filtlong_env.yml` | filtlong=0.3.0 |
| Flye | `envs/flye_env.yml` | flye=2.9.6 |
| Bowtie2 | `envs/bowtie2_env.yml` | bowtie2=2.5.4 |
| Samtools | `envs/samtools_env.yml` | samtools=1.22.1 |
| Pilon | `envs/pilon_env.yml` | pilon=1.24 |
| Prokka | `envs/prokka_env.yml` | prokka=1.14.6 |

# Resource Requirements

Every process has a label in `nextflow.config`. Bowtie2 index creation and alignment,
Flye assembly, and Pilon polishing use the highest-resource profiles.

# Success Criteria

The stub run produces named placeholder outputs for each row in the original CSV.

# Validation Table

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Long-read QC/filtering | Default | Medium | Filtered read count and N50 are higher than in the original reads. |
| Draft assembly (Flye) | Default except `--nano-hq` for Nanopore reads | Medium | The assembly produced a limited number of well-connected contigs. |
| Short-read QC | Default | High | The QC reports show no obvious sample-quality warnings. |
| Short-read alignment (Bowtie2) | Default | Medium | The alignments show high uniqueness and low repeated alignment. |
| Assembly polishing (Pilon) | Default | Medium | Polishing should improve alignment and QUAST scores. |
| Completeness (BUSCO) | Default | High | The completeness score is above 90%. |
| Assembly comparison (QUAST) | Default | High | High similarity scores indicate close agreement with the reference. |
| Annotation (Prokka) | Default | High | The polished assembly is successfully annotated. |
