# EE282 Homework 4

## Summarize partitions of a genome assembly

### Generating summary information

The current release of the all chromosome _Drosophila melanogaster_ genome was downloaded from FlyBase using wget.  Sequences were partitioned and processed using the script `code/scripts/hw4_summarize.sh`. `faFilter` was used to split genomes into sequences larger and smaller than 100kb. `faSize` was used to determine the following information for each.

#### > 100kb partition contains:

- 137547960 total nucleotides

- 490385 total N bases

- 7 total sequences

#### <= 100kb partition contains:

- 6178042 total nucleotides

- 662593 total N bases

- 1863 total sequences

### Generating summary plots

Plots each partition were also generated to represent sequence length distribution, GC content distribution, and cumulative sequence size. Histograms were made in R using script `code/scripts/hw4_summarize_plot.R`, and line graph was created using `plotCDF`.

#### > 100kb partition:

Sequence length disribution:
![Histogram of sequence length.](output/figures/hw4-long-length.png)

Sequence GC content distribution:
![Histogram of GC content.](output/figures/hw4-long-gc.png)

Cumulative sequence length, largest to smallest:
![Cumulative sequence length, largest to smallest.](output/figures/hw4-long-plotCDF.png)

#### <= 100kb partition:

Sequence length disribution:
![Histogram of sequence length.](output/figures/hw4-short-length.png)

Sequence GC content distribution:
![Histogram of GC content.](output/figures/hw4-short-gc.png)

Cumulative sequence length, largest to smallest:
![Cumulative sequence length, largest to smallest.](output/figures/hw4-short-plotCDF.png)

## Genome assembly

Script `code/scripts/hw4_assembly_summary.sh` was run to assemble and analyze the iso-1 _D. melanogaster_ genome from PacBio HiFi reads. After assembly `awk` was used to convert the provided `.gfa` output into `.fasta` format. The assembly was calculated to have an L50 of 4 and an N50 of 21,715,751. These numbers are slightly lower, but in generaly fairly close to, the N50 and L50 of the current RefSeq assembly GCF_000001215.4, which has an L50 of 3 and N50 of 25.3 Mb.

The cumulative length distribution of the generated assembly was also compared to the FlyBase assembly as both scaffolds and contigs.

![Cumulative length distibution plot.](output/figures/assembly_comparison.png)

`compleasm` was also used to calculate BUSCO scores for the FlyBase and homemade assemblies, with the relevant output found in `output/reports/flybase_compleasm/summary.txt` and `output/reports/diy_assembly_compleasm/summary.txt`. The output can be found below, and indicates assemblies are both of very high quality, with the only difference being three genes that are completely aligned twice in the FlyBase assembly but only once in the `hifiasm` assembled genome.

DIY assembly buscos:

```
S:99.45%, 5038
D:0.41%, 21
F:0.14%, 7
I:0.00%, 0
M:0.00%, 0
N:5066
```

Flybase buscos:

```
S:99.39%, 5035
D:0.47%, 24
F:0.14%, 7
I:0.00%, 0
M:0.00%, 0
N:5066
```
