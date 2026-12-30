#!/usr/bin/env nextflow

nextflow.enable.types = true


record Multi_Records {
    fastqs: List<Path>

}

process MULTIQC {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/multiqc:latest'

    input:
    reads: Multi_Records

    output:
    record(filing:file("multiqc_report.html"))

    script:
    """
    multiqc .
    """

    stub:
    """
    touch multiqc_report.html
   
    """
}