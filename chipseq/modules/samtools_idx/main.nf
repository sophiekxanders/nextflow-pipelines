#!/usr/bin/env nextflow

nextflow.enable.types = true

record SortedRec {
    name: String
    bam: Path
}

process SAMTOOLS_IDX {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    sample_id: SortedRec

    output:
    record(name: sample_id.name, bam: file("${sample_id.bam.name}"), bai: file("${sample_id.bam.name}.bai"))

    script:
    """
    samtools index ${sample_id.bam}
    """

    stub:
    """
    touch ${sample_id.bam.name}.bai
    """
}
