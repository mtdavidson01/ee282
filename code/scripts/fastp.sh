#!/usr/bin/env bash

# load fastp version 0.23.2
module load fastp/0.23.2

# download parallel.py parallel processing script from the fastp github
# wget -O code/scripts/parallel.py https://raw.githubusercontent.com/OpenGene/fastp/refs/heads/master/parallel.py

# couldn't get parallel jobs to work, I think it used too much memory so instead I'm going to write a for loop
# set up to run in a job with 4 CPUs specified
for file in data/raw/*_R1.fastq.gz; do
	base=$(basename $file)
	fastp -i $file -I ${file%1.fastq.gz}2.fastq.gz -o data/processed/${base%fastq.gz}clean.fastq.gz \
	-O data/processed/${base%1.fastq.gz}2.clean.fastq.gz -w 4 --html output/reports/fastp/${base%_R1.fastq.gz}.html
done




# run parallel.py to have fastp batch process read trimming
# using default fastp parameters - trimming polyg tail of 10 or longer, Q>= 15
# python code/scripts/parallel.py -i data/raw/ -o data/processed/ -r output/reports/fastp/ -a '--thread 4'
