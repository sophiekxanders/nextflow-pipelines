#!/usr/bin/env nextflow

nextflow.enable.types = true

record FilteredRec {
    bed: Path
}

process ANNOTATE {
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    peaks: FilteredRec
    genome: Path
    gtf: Path

    output:
    record(annotated: file("annotated_peaks.txt"))

    script:
    """
    annotatePeaks.pl ${peaks.bed} ${genome} -gtf ${gtf} > annotated_peaks.txt
    """

    stub:
    """
    touch annotated_peaks.txt
    """
}
