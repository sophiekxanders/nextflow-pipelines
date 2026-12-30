#!/usr/bin/env nextflow

nextflow.enable.types = true

record FastqRec {
    name: String
    read: Path

}


process FASTQC {
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/fastqc:latest'

    input:
    sample_id: FastqRec
    

    output:
    record(zip: file("*.zip"), html: file("*.html"))

    script:
    """
    fastqc -t $task.cpus $sample_id.read
    """

    stub:
    """
        touch ${sample_id.name}_fastqc.zip
        touch ${sample_id.name}_fastqc.html
    """
}
