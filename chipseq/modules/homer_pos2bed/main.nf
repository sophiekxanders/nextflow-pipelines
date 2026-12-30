#!/usr/bin/env nextflow

nextflow.enable.types = true

record PeaksRec {
    rep: String
    peaks: Path
}

process POS2BED {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    peaks: PeaksRec

    output:
    record(rep: peaks.rep, bed: file("${peaks.rep}_peaks.bed"))

    script:
    """
    pos2bed.pl ${peaks.peaks} > ${peaks.rep}_peaks.bed
    """

    stub:
    """
    touch ${peaks.rep}_peaks.bed
    """
}
