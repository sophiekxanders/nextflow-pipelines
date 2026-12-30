#!/usr/bin/env nextflow

nextflow.enable.types = true

record TagBamRec {
    name: String
    bam: Path
}

process TAGDIR {
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    sample_id: TagBamRec

    output:
    record(name: sample_id.name, tagdir: file("${sample_id.name}_tags"))

    script:
    """
    makeTagDirectory ${sample_id.name}_tags ${sample_id.bam}
    """

    stub:
    """
    mkdir ${sample_id.name}_tags
    """
}
