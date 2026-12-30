#!/usr/bin/env nextflow

nextflow.enable.types = true




process PARSE_GTF{
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/biopython:latest'

    input:
    sample: Path

    output:
    record(name: sample.simpleName, output_file: file("output_file.txt"))
    
    script:
    """
    parse_gtf.py -i ${sample} -o "output_file.txt"
    """

    stub:
    """
    touch "output_file.txt"
    """
}