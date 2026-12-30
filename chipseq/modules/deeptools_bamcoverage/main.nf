#!/usr/bin/env nextflow

nextflow.enable.types = true

record IndexedRec {
    name: String
    bam: Path
    bai: Path
}

process BAMCOVERAGE {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    sample_id: IndexedRec

    output:
    record(name: sample_id.name, bw: file("${sample_id.name}.bw"))

    script:
    """
    bamCoverage -b ${sample_id.bam} -o ${sample_id.name}.bw -p $task.cpus
    """

    stub:
    """
    touch ${sample_id.name}.bw
    """
}
