#!/usr/bin/env nextflow

nextflow.enable.types = true

record FlagRec {
    name: String
    bam: Path
}

process SAMTOOLS_FLAGSTAT {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    sample_id: FlagRec

    output:
    record(name: sample_id.name, flagstat: file("${sample_id.name}_flagstat.txt"))

    script:
    """
    samtools flagstat ${sample_id.bam} > ${sample_id.name}_flagstat.txt
    """

    stub:
    """
    touch ${sample_id.name}_flagstat.txt
    """
}
