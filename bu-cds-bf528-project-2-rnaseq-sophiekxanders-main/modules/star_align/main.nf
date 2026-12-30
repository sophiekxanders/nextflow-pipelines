#!/usr/bin/env nextflow

nextflow.enable.types = true


record Reads_record {
    name: String
    r1: Path
    r2:Path

}
record Index_record{
    name1: String
    index: Path
}

process STAR_ALIGN {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    sample: Reads_record
    index: Index_record

    output:
    record(name: sample.name, bam: file("*.bam"), log: file("*.Log.final.out"))

    script:
    """
    STAR --runThreadN $task.cpus --genomeDir ${index.index} --readFilesIn ${sample.r1} ${sample.r2} --readFilesCommand zcat --outFileNamePrefix ${sample.name}. --outSAMtype BAM SortedByCoordinate
    """

    stub:
    """
    touch ${sample.name}.Log.final.out 
    touch ${sample.name}.bam
    """
}