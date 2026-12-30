#!/usr/bin/env python3
import argparse
import pandas as pd
import os

parser = argparse.ArgumentParser(description="concatenate .txt files.")

parser.add_argument("-i","--input", metavar="FILE", type=str, nargs="+", help="txt files to concatenate")
parser.add_argument("-o", "--output", metavar="FILE", type=str, help="output count matrix file")

args = parser.parse_args()


files = args.input
files = " ".join(args.input).strip("[]").split(",")


with open(args.output, 'w') as outfile:
    for i, fname in enumerate(files):
        fname = fname.strip()
        df_new = pd.read_csv(fname, sep="\t", index_col=0)

        sample_name = os.path.basename(fname).replace(".exon.txt", "")
        df_new.columns = [sample_name]

        if i == 0:
            df = df_new
        else:
            df = pd.concat([df, df_new], axis=1)

    df.index.name = "exon_id"
    df.to_csv(args.output, sep="\t")
