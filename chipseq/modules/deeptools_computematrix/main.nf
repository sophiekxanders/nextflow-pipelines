#!/usr/bin/env nextflow

nextflow.enable.types = true

record BwRec {
    name: String
    bw: Path
}

process COMPUTEMATRIX {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    sample_id: BwRec
    genes: Path
    window: Integer

    output:
    record(name: sample_id.name, matrix: file("${sample_id.name}_matrix.gz"))

    script:
    """
    computeMatrix scale-regions -S ${sample_id.bw} -R ${genes} -b ${window} -a ${window} -o ${sample_id.name}_matrix.gz -p $task.cpus
    """

    stub:
    """
    touch ${sample_id.name}_matrix.gz
    """
}
