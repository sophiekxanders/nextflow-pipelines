#!/usr/bin/env nextflow

nextflow.enable.types = true

record FingerRec {
    bams: List<Path>
    bais: List<Path>
}

process PLOTFINGERPRINT {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    samples: FingerRec

    output:
    record(png: file("fingerprint_plot.png"))

    script:
    """
    plotFingerprint -b ${samples.bams.join(' ')} --labels ${samples.bams.collect{ it.simpleName }.join(' ')} -o fingerprint_plot.png -p $task.cpus
    """

    stub:
    """
    touch fingerprint_plot.png
    """
}
