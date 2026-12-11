#!/usr/bin/env bash

# creating symlinks from raw data files on dfs7to data/raw folder in ee282 repository on dfs7


for file in /dfs7/whitesonlab/2026resistant_mutants/SM*.fastq.gz; do
	ln -s $file data/raw/$(basename $file)
done
