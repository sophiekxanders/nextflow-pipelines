#!/usr/bin/env python3
import argparse

# here we are initializing the argparse object that we will modify
parser = argparse.ArgumentParser()

# we are asking argparse to require a -i or --input flag on the command line when this
# script is invoked. It will store it in the "filenames" attribute of the object
# we will be passing it via snakemake, a list of all the outputs of verse so we can
# concatenate them into a single matrix using pandas 

parser.add_argument("-i", "--input", help='a GTF file', dest="input", required=True)
parser.add_argument("-o", "--output", help='Output delimited text file', dest="output", required=True)

args = parser.parse_args()

with open(args.input, 'r') as gtf_file:
    gene_id = []
    transcript_id = []

    for line in gtf_file:
        if line.startswith('#'):
            continue

        line = line.strip().split('\t')

        attributes = line[8]

        if 'gene_name' in attributes:
            gene = attributes.split('gene_id')[1].split(";")[0]
            transcript = attributes.split('gene_name')[1].split(";")[0]

            gene_id.append(gene.strip('" '))
            transcript_id.append(transcript.strip('" '))


with open(args.output, 'w') as output_file:
    for i, j in zip(gene_id, transcript_id):
        output_file.write(f"{i}\t{j}\n")


   
