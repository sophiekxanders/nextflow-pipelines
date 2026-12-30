#!/usr/bin/env nextflow

nextflow.enable.types = true

record BedListRec {
    beds: List<Path>
}

process BEDTOOLS_INTERSECT {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/bedtools:latest'

    input:
    replicates: BedListRec

    output:
    record(bed: file("repr_peaks.bed"))

    script:
    """
    bedtools intersect -a ${replicates.beds[0]} -b ${replicates.beds[1]} -f 0.50 -r -u > repr_peaks.bed
    """

    stub:
    """
    touch repr_peaks.bed
    """
}
