#!/usr/bin/env nextflow

nextflow.enable.types = true

record MultiRec {
    files: List<Path>
}

process MULTIQC {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/multiqc:latest'

    input:
    reports: MultiRec

    output:
    record(html: file("multiqc_report.html"))

    script:
    """
    multiqc . -f
    """

    stub:
    """
    touch multiqc_report.html
    """
}
