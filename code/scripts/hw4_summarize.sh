#!/usr/bin/env bash

# set up environment
eval "$(mamba shell hook --shell bash)"
mamba activate ee282

# download genomes from flybase
wget -O data/raw/dmel-all-chromosome-r6.69.fasta.gz "https://s3ftp.flybase.org/genomes/dmel/dmel_r6.69_FB2026_03/fasta/dmel-all-chromosome-r6.69.fasta.gz"


# generate fasta files and cumulative distribution plots split by genome size:

## <= 100kb
faFilter -maxSize=100000 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(bioawk -c fastx ' { print length($seq) "\t" gc($seq) } ' \
    | code/scripts/hw4_summarize_plot.R short) \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-short.txt) \
 | faSize -detailed /dev/stdin \
 | sort -k2,2rn \
 | cut -f2,2 \
 | plotCDF /dev/stdin output/figures/hw4-short-plotCDF.png \
 > /dev/null

## > 100kb
faFilter -minSize=100001 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(bioawk -c fastx ' { print length($seq) "\t" gc($seq) } ' \
    | code/scripts/hw4_summarize_plot.R long) \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-long.txt) \
 | faSize -detailed /dev/stdin \
 | sort -k2,2rn \
 | cut -f2,2 \
 | plotCDF /dev/stdin output/figures/hw4-long-plotCDF.png \
 > /dev/null

