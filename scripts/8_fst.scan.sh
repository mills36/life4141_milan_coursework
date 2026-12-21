#!/bin/bash

# script to run and FST scan using your vcf file

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --job-name=fst_scan
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=01:00:00
# CHANGED: my email
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load initial software
# bcftools, to read the sample names from the VCF
module load bcftools-uoneasy/1.18-GCC-13.2.0
module load vcftools-uoneasy/0.1.16-GCC-12.3.0

# set the output directory for your fst scan
# NOTE: you will need to replace XXX with the path to wherever you want to write the output directory to
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/fst_scan

# make the output directory and any necessary parent directories
mkdir -p $OUTDIR

# set the path to and name of your VCF file
# NOTE: you will need to replace XXX with the path to wherever you wrote your VCF file to in step 5
# my core dataset: SNPs genotyped in at least 95% of fish)
VCF=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

#defining name outputs after the input file (stick.95b)
PREFIX=$(basename ${VCF%.vcf.gz})

# set the path to and name of your bam_list.txt file
# NOTE: you will need to replace XXX with the path to wherever you wrote your bam_list.txt file to in step 2

# make lists of all individuals in each population for input to vcftools
# (Fst is calcualted between populations)
# we do this by making a list of populations and looping over them
# (the populations are obse, obsm, scad and cist and these form part of the individual names in /share/BioinfMSc/life4141/names.txt)
populations=(obse obsm scad cist)
for population in ${populations[@]}
do
# CHANGED: names taken from the VCF (bcftools query -l) instead of bam_list.txt.
# vcftools needs the sample names exactly as they appear in the VCF (e.g. Cist_16001); bam_list.txt holds file paths,
# which only matched the course VCF because it had no read groups. My BAMs have read groups, so my VCF uses plain names.
bcftools query -l $VCF | grep -i "$population" > $OUTDIR/$population.txt
#checking the number of fish in each list (expect obse 11, obsm 12, scad 10, cist 12)
echo "$population: $(wc -l < $OUTDIR/$population.txt) fish"
done

# Set up a for loop to calculate pairwise Fst for each unique pair in our list of populations
for ((i = 0; i < ${#populations[@]}; i++)); do
  for ((j = i + 1; j < ${#populations[@]}; j++)); do
    p1=${populations[i]}
    p2=${populations[j]}

# Estimate Fst in windows across the genome
# Best practice to keep only sites with less than 20% of the data missing
# MAF as before - both MAF and missing should have no impact because already filtered on this basis
# 5000 is a suggested window size; you may experiment to see if you can reduce this to the point that adjacent outlier (top 1%) windows start to get similar values.
# --fst-window-step should be the same as --fst-window-size so that windows will not overlap. Change this in concert with window size.
# --out now starts with the dataset name ($PREFIX)
# adding 2> saves vcftools' screen messages (which include the genome-wide mean and weighted Fst) to a log file per pair
    vcftools \
      --gzvcf $VCF \
      --max-missing 0.8 \
      --maf 0.05 \
      --weir-fst-pop $OUTDIR/$p1.txt \
      --weir-fst-pop $OUTDIR/$p2.txt \
      --fst-window-size 5000 \
      --fst-window-step 5000 \
      --out $OUTDIR/${PREFIX}_${p1}_${p2} \
      2> $OUTDIR/${PREFIX}_${p1}_${p2}.log
  done
done

# collecting the genome-wide Fst estimates for all pairs into one summary file
grep -H "Fst estimate:" $OUTDIR/${PREFIX}_*.log > $OUTDIR/${PREFIX}_genomewide_fst.txt
