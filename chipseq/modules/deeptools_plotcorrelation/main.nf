#!/usr/bin/env nextflow

nextflow.enable.types = true

record NpzRec {
    npz: Path
}

process PLOTCORRELATION {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    summary: NpzRec
    corrtype: String

    output:
    record(png: file("correlation_plot.png"))

    script:
    """
    plotCorrelation -in ${summary.npz} -c ${corrtype} -p heatmap --plotNumbers --colorMap RdYlBu_r -o correlation_plot.png
    """

    stub:
    """
    touch correlation_plot.png
    """
}
