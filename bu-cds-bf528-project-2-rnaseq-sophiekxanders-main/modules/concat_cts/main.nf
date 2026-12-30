#!/usr/bin/env nextflow

nextflow.enable.types = true

record Verse_record {
    list: List<Path>

}

process CONCAT_CTS{

    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    sample: Verse_record
   

    output:
    record(counts:file("counts_matrix.tsv"))

    script:
    """
    concats_cts.py -i ${sample.list} -o counts_matrix.tsv
    """

    stub:
    """
    touch counts_matrix.tsv
    """
}