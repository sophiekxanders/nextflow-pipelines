#!/usr/bin/env nextflow

nextflow.enable.types = true


record Align_record {
    name: String
    bam: Path
    log: Path

}



process VERSE{
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/verse:latest'

    input:
    sample: Align_record
    gtf: Path

    output:
    record(name: sample.name, exon: file("${sample.name}.exon.txt"))

    script:
    """
    verse -a ${gtf} -o ${sample.name} -S ${sample.bam} 
    """

    stub:
    """
    touch ${sample.name}.exon.txt
    """
}