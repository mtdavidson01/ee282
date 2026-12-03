#!/usr/bin/env bash
#SBATCH --job-name=breseq-ancestor      ## Name of the job.
#SBATCH -p free               ## partition name
#SBATCH --nodes=1             ## (-N) number of nodes to use
#SBATCH --ntasks=1            ## (-n) number of tasks to launch
#SBATCH --cpus-per-task=4     ## number of cores the job needs
#SBATCH --mem=16G             ## memory for the entire job 8->16G after oom
#SBATCH --array=22,50,71      ## array index
#SBATCH --time=02:00:00       ## max time of six hours
#SBATCH --error=data/processed/breseq/slurm-%x-SM%a.err  ## error log file
#SBATCH --output=data/processed/breseq/slurm-%x-SM%a.out ## output log file

# change to be about variant calling with ancestors and not just this
# make parameters fit with breseq call

# load environment to access breseq
eval "$(mamba shell hook --shell bash)"
mamba activate ee282

# run breseq for each ancestor on each ancestral genome's annotation
breseq -c data/processed/annotations/SM$SLURM_ARRAY_TASK_ID/contigs.gff3 -j 4 \
 -o data/processed/breseq/SM$SLURM_ARRAY_TASK_ID/ancestor \
 -n ancestor-SM$SLURM_ARRAY_TASK_ID -l 150 \
 data/processed/SM${SLURM_ARRAY_TASK_ID}_Anc_R{1,2}.clean.fastq.gz
