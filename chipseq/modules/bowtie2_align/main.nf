#!/usr/bin/env nextflow

nextflow.enable.types = true

record TrimmedRec {
    name: String
    trim: Path
}

record IndexRec {
    index: Path
}

process BOWTIE2_ALIGN {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/bowtie2:latest'

    input:
    sample_id: TrimmedRec
    index: IndexRec

    output:
    record(name: sample_id.name, bam: file("${sample_id.name}.bam"))

    script:
    """
    bowtie2 -p $task.cpus -x ${index.index}/genome -U ${sample_id.trim} | samtools view -bS - > ${sample_id.name}.bam
    """

    stub:
    """
    touch ${sample_id.name}.bam
    """
}
