#!/usr/bin/env bash

# load environment
eval "$(mamba shell hook --shell bash)"
mamba activate hifiasm

# genome assembly
hifiasm -o data/processed/ISO.asm -t16 -l0 /share/fscratch/class-ecoevo282/ISO_HiFi_Shukla2025.fasta.gz 2> data/processed/ISO.asm.log

# change environment
mamba deactivate
mamba activate ee282

# convert gfa to fasta
awk '/^S/{print ">"$2;print $3}' data/processed/ISO.asm.bp.p_ctg.gfa > data/processed/assembly.fa

# calculate N50

# part from in class 11/17/26 - calculating n50 and l50
bioawk -c fastx ' { len=length($seq); print len; tot=tot+len; } END { print tot } ' data/processed/assembly.fa \
 | sort -k1,1rn \
 | gawk ' NR == 1 { tot = $1 }
          NR > 1 { cs = cs+$1; print $1 "\t"; if (cs/tot >= 0.5) {print NR-1 "\t" $1; exit } } ' \
 | head



wget -O - -q https://s3ftp.flybase.org/genomes/Drosophila_melanogaster/dmel_r6.69_FB2026_03/fasta/dmel-all-chromosome-r6.69.fasta.gz \
| tee > data/raw/dmel-all-chromosome-r6.69.fasta.gz \
| tee >( \
  bioawk -c fastx ' { print length($seq) } ' \
  | sort -rn \
  | awk ' BEGIN { print "Assembly\tLength\nFB_Scaff\t0" } { print "FB_Scaff\t" $1 } ' \
  > flybasescaff.tmp) \
| faSplitByN /dev/stdin /dev/stdout 10 \
| bioawk -c fastx ' { print length($seq) } ' \
| sort -rn \
| awk ' BEGIN { print "Assembly\tLength\nFB_Ctg\t0" } { print "FB_Ctg\t" $1 } ' \
> flybasecontig.tmp

bioawk -c fastx ' { print length($seq) } ' data/processed/assembly.fa \
 | sort -rn \
 | awk ' BEGIN { print "Assembly\tLength\nDIY_Assembly\t0" } { print "DIY_Assembly\t" $1 } ' \
 > assembly.tmp





plotCDF2 {flybasescaff,flybasecontig,assembly}.tmp output/figures/assembly_comparison.png

# clean up temporary files
rm {flybasescaff,flybasecontig,assembly}.tmp

# change environments, run compleasm
mamba deactivate
mamba activate compleasm

# run for diy assembly
python /data/homezvol1/mtdavids/.conda/pkgs/compleasm-0.2.10-pyhdfd78af_1/site-packages/compleasm.py run -a data/processed/assembly.fa -o output/reports/diy_assembly_compleasm -l diptera -t 16

# run for FlyBase assembly
python /data/homezvol1/mtdavids/.conda/pkgs/compleasm-0.2.10-pyhdfd78af_1/site-packages/compleasm.py run -a data/raw/dmel-all-chromosome-r6.69.fasta.gz -o output/reports/flybase_compleasm -l diptera -t 16
