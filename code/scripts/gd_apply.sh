#!/usr/bin/env bash

# load environment
eval "$(mamba shell hook --shell bash)"
mamba activate ee282

for strain in SM{22,50,71}; do 
    gdtools APPLY -o data/processed/breseq/$strain/breseq-ancestor.gbk \
    -f GENBANK -r data/processed/annotations/$strain/contigs.gbff \
    data/processed/breseq/gbk/$strain/ancestor/output/output.gd
done
