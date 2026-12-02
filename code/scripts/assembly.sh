#!/usr/bin/env bash
#SBATCH --job-name=shovill    ## Name of the job.
#SBATCH -p free               ## partition name
#SBATCH --nodes=1             ## (-N) number of nodes to use
#SBATCH --ntasks=1            ## (-n) number of tasks to launch
#SBATCH --cpus-per-task=8     ## number of cores the job needs
#SBATCH --mem=16G             ## memory for the entire job
#SBATCH --time=06:00:00       ## max time of six hours
#SBATCH --error=data/processed/assemblies/slurm-%x.err  ## error log file
#SBATCH --output=data/processed/assemblies/slurm-%x.out ## output log file


# load environment to access shovill
eval "$(mamba shell hook --shell bash)"
mamba activate shovill

# default shovill uses 8 cpus, 16 gb RAM

for bac in SM{22,50,71}; do
	shovill --R1 data/processed/${bac}_Anc_R1.clean.fastq.gz --R2 data/processed/${bac}_Anc_R2.clean.fastq.gz \
	--depth 100 --gsize 5M --outdir data/processed/assemblies/$bac
done
