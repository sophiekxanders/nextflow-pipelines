#!/usr/bin/env nextflow

nextflow.enable.types = true

record MatrixRec {
    name: String
    matrix: Path
}

process PLOTPROFILE {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    sample_id: MatrixRec

    output:
    record(name: sample_id.name, png: file("${sample_id.name}_signal_coverage.png"))

    script:
    """
    plotProfile -m ${sample_id.matrix} -o ${sample_id.name}_signal_coverage.png
    """

    stub:
    """
    touch ${sample_id.name}_signal_coverage.png
    """
}
