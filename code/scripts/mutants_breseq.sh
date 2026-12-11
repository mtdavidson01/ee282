#!/usr/bin/env bash
#SBATCH --job-name=breseq-mutant      ## Name of the job.
#SBATCH -A ecoevo282_class    ## partition name
#SBATCH --nodes=1             ## (-N) number of nodes to use
#SBATCH --ntasks=1            ## (-n) number of tasks to launch
#SBATCH --cpus-per-task=4     ## number of cores the job needs
#SBATCH --mem=5G              ## memory for the entire job
#SBATCH --array=1-17          ## array index
#SBATCH --time=03:00:00       ## max time of six hours
#SBATCH --error=data/processed/breseq/slurm/slurm-%x-%a.err  ## error log file
#SBATCH --output=data/processed/breseq/slurm/slurm-%x-%a.out ## output log file

# load environment to access breseq
eval "$(mamba shell hook --shell bash)"
mamba activate ee282


# get correct values for batch job array
input=data/processed/breseq/mutant-array.txt
strain=$(gawk " NR == $SLURM_ARRAY_TASK_ID {print \$1} " $input)
mut=$(gawk " NR == $SLURM_ARRAY_TASK_ID {print \$2} " $input)
echo "strain: $strain mutant: $mutant"

# run breseq for each ancestor on each ancestral genome's annotation
breseq -c data/processed/breseq/$strain/breseq-ancestor.gbk -j 4 \
 -o data/processed/breseq/$strain/$mut \
 -n $strain-$mut -l 150 \
 data/processed/${strain}_${mut}_R{1,2}.clean.fastq.gz
