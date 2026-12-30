#!/usr/bin/env nextflow

nextflow.enable.types = true

record ReprRec {
    bed: Path
}

process BEDTOOLS_REMOVE {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/bedtools:latest'

    input:
    peaks: ReprRec
    blacklist: Path

    output:
    record(bed: file("repr_peaks_filtered.bed"))

    script:
    """
    bedtools intersect -a ${peaks.bed} -b ${blacklist} -v > repr_peaks_filtered.bed
    """

    stub:
    """
    touch repr_peaks_filtered.bed
    """
}
