#!/usr/bin/env bash
#SBATCH --job-name=bakta      ## Name of the job.
#SBATCH -A ecoevo282_class    ## partition name
#SBATCH --nodes=1             ## (-N) number of nodes to use
#SBATCH --ntasks=1            ## (-n) number of tasks to launch
#SBATCH --cpus-per-task=8     ## number of cores the job needs
#SBATCH --mem=8G              ## memory for the entire job
#SBATCH --time=02:00:00       ## max time of six hours
#SBATCH --error=data/processed/annotations/slurm-%x.err  ## error log file
#SBATCH --output=data/processed/annotations/slurm-%x.out ## output log file


# load environment to access shovill
eval "$(mamba shell hook --shell bash)"
mamba activate bakta

# print bakta version
bakta --version

# to do:
# add bakta database location (or export to environment variable)

# run bakta on each ancestral genome assembly
for dir in data/processed/assemblies/SM*; do
	strain=$(basename $dir)
	bakta --db /dfs7/whitesonlab/mtdavids/db/bakta/ --genus Stenotrophomonas \
	--species maltophilia --strain $strain --gram \
	--output data/processed/annotations/$strain --threads 8

$dir/contigs.gfa \
done
