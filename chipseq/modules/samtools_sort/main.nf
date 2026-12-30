#!/usr/bin/env nextflow

nextflow.enable.types = true

record BamRec {
    name: String
    bam: Path
}

process SAMTOOLS_SORT {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    sample_id: BamRec

    output:
    record(name: sample_id.name, bam: file("${sample_id.name}.sorted.bam"))

    script:
    """
    samtools sort -@ $task.cpus -o ${sample_id.name}.sorted.bam ${sample_id.bam}
    """

    stub:
    """
    touch ${sample_id.name}.sorted.bam
    """
}
