echo -e "fish\tmapped_pct\tproperly_paired_pct" > mapping_qc.tsv
for f in bam/*.rmd.bam.flagstat
do
fish=$(basename $f .rmd.bam.flagstat)
mapped=$(grep -m1 " mapped (" $f | sed 's/.*(\([0-9.]*\)%.*/\1/')
paired=$(grep -m1 "properly paired (" $f | sed 's/.*(\([0-9.]*\)%.*/\1/')
echo -e "$fish\t$mapped\t$paired" >> mapping_qc.tsv
done
wc -l mapping_qc.tsv
tail -n +2 mapping_qc.tsv | awk '{pop=substr($1,1,4); m[pop]+=$2; p[pop]+=$3; n[pop]++; if(min[pop]=="" || $2<min[pop]) min[pop]=$2} END{for(k in m) printf "%s\tn=%d\tmean mapped %.2f%% (min %.2f%%)\tmean properly paired %.2f%%\n", k, n[k], m[k]/n[k], min[k], p[k]/n[k]}'
