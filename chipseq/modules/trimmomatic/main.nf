#!/usr/bin/env nextflow

nextflow.enable.types = true

record Trim {
    name: String
    read: Path
}


process TRIM {
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/trimmomatic:latest'

    input:
    sample_id: Trim
    adapters: Path
    

    output:
    record(name: sample_id.name, log: file("${sample_id.name}_trim.log"), trim: file("${sample_id.name}_trimmed.fastq.gz"))

    script:
    """
    trimmomatic SE -threads $task.cpus ${sample_id.read} ${sample_id.name}_trimmed.fastq.gz ILLUMINACLIP:${adapters}:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 2> ${sample_id.name}_trim.log
    """

    stub:
    """
    touch ${sample_id.name}_trimmed.fastq.gz
    touch ${sample_id.name}_trim.log
    """
}
