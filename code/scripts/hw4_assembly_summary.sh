#!/usr/bin/env bash

# load environment
eval "$(mamba shell hook --shell bash)"
mamba activate hifiasm

# genome assembly
hifiasm -o data/processed/ISO.asm -t16 -l0 /share/fscratch/class-ecoevo282/ISO_HiFi_Shukla2025.fasta.gz 2> data/processed/ISO.asm.log
