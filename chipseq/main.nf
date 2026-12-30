// Include your modules here
include { BEDTOOLS_INTERSECT } from './modules/bedtools_intersect'
include { BEDTOOLS_REMOVE } from './modules/bedtools_remove'
include { BOWTIE2_ALIGN } from './modules/bowtie2_align'
include { BOWTIE2_BUILD } from './modules/bowtie2_build'
include { BAMCOVERAGE } from './modules/deeptools_bamcoverage'
include { COMPUTEMATRIX } from './modules/deeptools_computematrix'
include { MULTIBWSUMMARY } from './modules/deeptools_multibwsummary'
include { PLOTCORRELATION } from './modules/deeptools_plotcorrelation'
include { PLOTFINGERPRINT } from './modules/deeptools_plotfingerprint'
include { PLOTPROFILE } from './modules/deeptools_plotprofile'
include { FASTQC } from './modules/fastqc'
include { ANNOTATE } from './modules/homer_annotatepeaks'
include { FIND_MOTIFS_GENOME } from './modules/homer_findmotifsgenome'
include { FINDPEAKS } from './modules/homer_findpeaks'
include { TAGDIR } from './modules/homer_maketagdir'
include { POS2BED } from './modules/homer_pos2bed'
include { MULTIQC } from './modules/multiqc'
include { SAMTOOLS_FLAGSTAT } from './modules/samtools_flagstat'
include { SAMTOOLS_IDX } from './modules/samtools_idx'
include { SAMTOOLS_SORT } from './modules/samtools_sort'
include { TRIM } from './modules/trimmomatic'

nextflow.enable.types = true



workflow {
    main:
    reads_ch= channel.fromPath(params.samplesheet).splitCsv(header:true).map{row -> record(name:row.name, read: file(row.path))}
    fastqc_ch= FASTQC(reads_ch)
    trim_ch= TRIM(reads_ch, file(params.adapter_fa))

    index_ch= BOWTIE2_BUILD(file(params.genome))
    align_ch= BOWTIE2_ALIGN(trim_ch, index_ch)
    sort_ch= SAMTOOLS_SORT(align_ch)
    idx_ch= SAMTOOLS_IDX(sort_ch)
    sam_flag_ch = SAMTOOLS_FLAGSTAT(sort_ch)

    fastqc_zip= fastqc_ch.map{it.zip}
    trim_logs= trim_ch.map{it.log}
    flag_txt= sam_flag_ch.map{it.flagstat}
    all_logs_ch= fastqc_zip.mix(trim_logs).mix(flag_txt).collect().map{r -> record(files: r)}
    multiqc_ch= MULTIQC(all_logs_ch)

    bw_ch= BAMCOVERAGE(idx_ch)
    bw_summary_ch= MULTIBWSUMMARY(bw_ch.map{it.bw}.collect().map{r -> record(bws: r)})
    corr_plt_ch= PLOTCORRELATION(bw_summary_ch, params.corrtype)
    fingerprint_ch= PLOTFINGERPRINT(idx_ch.collect().map{r -> record(bams: r.collect{it.bam}, bais: r.collect{it.bai})})

    ip_bw_ch= bw_ch.filter{it.name.startsWith('IP')}
    matrix_ch= COMPUTEMATRIX(ip_bw_ch, file(params.ucsc_genes), params.window)
    profile_ch= PLOTPROFILE(matrix_ch)

    tag_ch= TAGDIR(sort_ch)
    ip_tags= tag_ch.filter{it.name.startsWith('IP')}.map{r -> record(rep: r.name.split('_')[1], ip: r.tagdir)}
    input_tags= tag_ch.filter{it.name.startsWith('INPUT')}.map{r -> record(rep: r.name.split('_')[1], control: r.tagdir)}
    pairs_ch= ip_tags.join(input_tags, by: 'rep')
    peaks_ch= FINDPEAKS(pairs_ch)
    bed_ch= POS2BED(peaks_ch)

    repr_ch= BEDTOOLS_INTERSECT(bed_ch.map{it.bed}.collect().map{r -> record(beds: r.sort{it.name})})
    filtered_ch= BEDTOOLS_REMOVE(repr_ch, file(params.blacklist))
    annotated_ch= ANNOTATE(filtered_ch, file(params.genome), file(params.gtf))
    motifs_ch= FIND_MOTIFS_GENOME(filtered_ch, file(params.genome))


    publish: 
    fastqc= fastqc_ch
    multiqc= multiqc_ch
    corr_plt= corr_plt_ch
    bigwigs= bw_ch
    fingerprints= fingerprint_ch
    profiles= profile_ch
    peaks= peaks_ch
    beds= bed_ch
    repr_peaks= repr_ch
    filtered_peaks= filtered_ch
    annotated= annotated_ch
    motifs= motifs_ch

}

output {

    fastqc{}
    multiqc{}
    corr_plt{}
    bigwigs{}
    fingerprints{}
    profiles{}
    peaks{}
    beds{}
    repr_peaks{}
    filtered_peaks{}
    annotated{}
    motifs{}

}
