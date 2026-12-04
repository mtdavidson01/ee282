#!/usr/bin/env bash

# set up environment
eval "$(mamba shell hook --shell bash)"
mamba activate ee282

# download genomes necessary from flybase - gzipped fasta file for all chromosomes
# can probably just take this straight up from hw3



# generate fasta file with sequences <=100kb
faFilter -maxSize=100000 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-short.txt) \
 | faSize -detailed /dev/stdin \
 | sort -k2,2rn \
 | cut -f2,2 \
 | plotCDF /dev/stdin output/figures/hw4-short-plotCDF.png \
 > /dev/null


# make fifos
mkfifo /tmp/{long,short}_fifo

# generate fasta file with sequences > 100kb
# note - add fifos here?
faFilter -minSize=100001 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-long.txt) \
 | bioawk -c fastx ' { print length($seq) "\t" gc($seq) } ' \
 | tee >(cut -f1,1 \
         | sort -k2,2rn \
         | plotCDF /dev/stdin output/figures/hw4-long-plotCDF.png \
         > /dev/null) \
 | > /tmp/long_fifo &

# adding short fifo
faFilter -maxSize=100000 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-short.txt) \
 | bioawk -c fastx ' { print length($seq) "\t" gc($seq) } ' \
 | tee >(cut -f1,1 \
         | sort -k2,2rn \
         | plotCDF /dev/stdin output/figures/hw4-short-plotCDF.png \
         > /dev/null) \
 | > /tmp/short_fifo &

# use fifos w/ brace expansion to call R script that graphs everything
# planning to use Rstudio to test, need to write outputs to files in order to test
# then transfer relevant pieces of code here
hw4_summary_plots.R /tmp/{long,short}_fifo








faFilter -minSize=100001 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-long.txt) \
 | bioawk -c fastx ' { print length($seq) "\t" gc($seq) } ' \
 | tee >(cut -f1,1 \
         | sort -k2,2rn \
         | plotCDF /dev/stdin output/figures/hw4-long-plotCDF.png \
         > /dev/null) \
 | less



# above still gives null device one output for some reason?

# below is version that works, above is the same that I'm messing with
faFilter -minSize=99999 data/raw/dmel-all-chromosome-r6.69.fasta.gz /dev/stdout \
 | tee >(faSize /dev/stdin > output/reports/hw4-faSize-long.txt) \
 | faSize -detailed /dev/stdin \
 | sort -k2,2rn \
 | cut -f2,2 \
 | plotCDF /dev/stdin output/figures/hw4-long-plotCDF.png \
 > /dev/null


# faSize - run for each sequence


# integrate all of the above (after downloading) into a single pipeline/fifo


#plotting

# sequence length distrobution as histogram, gc% distrobution as histogram, cumulative sequence from largest to smallest
# part from in class 11/17/26 - calculating n50 and l50
bioawk -c fastx ' { len=length($seq); print len; tot=tot+len; } END { print tot } ' dmel-all-chromosome-r6.69.fasta.gz \
 | sort -k1,1rn \
 | gawk ' NR == 1 { tot = $1 }
          NR > 1 { cs = cs+$1; print $1 "\t" if (cs/tot >= 0.5) {print NR-1 "\t" $1; exit } } ' \
 | head


# clean up fifos
