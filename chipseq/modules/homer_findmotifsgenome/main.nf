#!/usr/bin/env nextflow

nextflow.enable.types = true

record MotifBedRec {
    bed: Path
}

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    peaks: MotifBedRec
    genome: Path

    output:
    record(motifs: file("motifs"))

    script:
    """
    findMotifsGenome.pl ${peaks.bed} ${genome} motifs -size 200 -p $task.cpus
    """

    stub:
    """
    mkdir motifs
    """
}
