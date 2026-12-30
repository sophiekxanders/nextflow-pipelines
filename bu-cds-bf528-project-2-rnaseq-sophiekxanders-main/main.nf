#!/usr/bin/env nextflow

nextflow.enable.types = true


// use include to make your module processes available here

include {FASTQC} from './modules/fastqc'
include {STAR_INDEX} from './modules/star_index'
include {STAR_ALIGN} from './modules/star_align'
include {PARSE_GTF} from './modules/parse_gtf'
include {VERSE} from './modules/verse'
include {CONCAT_CTS} from './modules/concat_cts'
include {MULTIQC} from './modules/multiqc'


workflow {
    main:

    reads_ch= channel.fromPath(params.full_reads).splitCsv(header:true).map{row -> record(name:row.name, r1: file(row.r1), r2: file(row.r2))}
    flat_reads_ch= reads_ch.flatMap{ r ->[record(name: r.name, fastq: r.r1), record(name:r.name, fastq: r.r2)]}
    fastqc_ch=FASTQC(flat_reads_ch)
    index_ch=STAR_INDEX(file(params.genome), file(params.gtf))
    aligned_ch=STAR_ALIGN(reads_ch, index_ch)

    fastqc_zip= fastqc_ch.map{it.zip}
    star_logs= aligned_ch.map{it.log}
    all_logs_ch=fastqc_zip.mix(star_logs).collect().map{r -> record(fastqs: r)}
    multi_ch=MULTIQC(all_logs_ch)

    genes_ch=PARSE_GTF(file(params.gtf))

    single_count_ch=VERSE(aligned_ch, file(params.gtf))
    feature_ch=CONCAT_CTS(single_count_ch.map{it.exon}.collect().map{ r -> record(list:r)})
    
    
    publish:

    multiqc_report = multi_ch
    counts_matrix = feature_ch
    parsed = genes_ch
    
}

output {

    multiqc_report{}
    counts_matrix{}
    parsed{}

}