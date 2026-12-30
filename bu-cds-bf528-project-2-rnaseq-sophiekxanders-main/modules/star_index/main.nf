#!/usr/bin/env nextflow

nextflow.enable.types = true



process STAR_INDEX{

    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    genome: Path
    gtf: Path

    output:
    record(name: genome.simpleName, index:file( "star_index"))

    script:
    """
    mkdir star_index
    STAR --runThreadN $task.cpus --runMode genomeGenerate --genomeDir star_index --genomeFastaFiles ${genome} --sjdbGTFfile ${gtf} --sjdbOverhang 100
    """

    stub:
    """
    touch star_index
    """
}