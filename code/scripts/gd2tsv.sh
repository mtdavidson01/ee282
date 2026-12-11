#!/usr/bin/env bash

eval "$(mamba shell hook --shell bash)"
mamba activate ee282


for strain in SM{22,50,71}; do
   gdtools ANNOTATE -f TSV -r data/processed/breseq/$strain/breseq-ancestor.gbk \
	-o output/tables/$strain-output.tsv data/processed/breseq/$strain/RM*/output/output.gd
done
