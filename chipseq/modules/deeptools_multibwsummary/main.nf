#!/usr/bin/env nextflow

nextflow.enable.types = true

record BwListRec {
    bws: List<Path>
}

process MULTIBWSUMMARY {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    bigwigs: BwListRec

    output:
    record(npz: file("bw_all.npz"))

    script:
    """
    multiBigwigSummary bins -b ${bigwigs.bws.join(' ')} --labels ${bigwigs.bws.collect{ it.simpleName }.join(' ')} -o bw_all.npz -p $task.cpus
    """

    stub:
    """
    touch bw_all.npz
    """
}
