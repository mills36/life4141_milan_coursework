# script for fst plot
#part of LIFE4141 coursework (milan khadka, Dec 2026)

# clear your global environment
rm(list=ls())

# set your working directory (replace XXX with the directory you want to work in)
# Ensure you have copied the vcftools fst output from the HPC to your working directory on your laptop
setwd("~/Documents/life4141_milan_coursework")

# set the name of your Fst output file (replace with your own file name) To plot another pair, change this line and run again, e.g.
# "results/fst/stick.95b_obse_scad.windowed.weir.fst" or "results/fst/stick.95b_obsm_scad.windowed.weir.fst"
FST_FILE <- "results/fst/stick.95b_obsm_scad.windowed.weir.fst"

# Load libraries
library(ggplot2)
library(dplyr)

# Import the data (assuming tab-delimited file with header)
fst_data <- read.table(FST_FILE, header = TRUE)

#removing windows with fewer than 10 SNPs, whose Fst values are unreliable
nrow(fst_data)
fst_data <- fst_data %>% filter(N_VARIANTS >= 10)
nrow(fst_data)

# Filter for chromosome chrI
# Just plot chrI
chrI_data <- fst_data %>% filter(CHROM == "chrI")

# Basic plot: position vs mean Fst
# feel free to extend this plotting code as you like and try different chromosomes etc
ggplot(chrI_data, aes(x = BIN_START, y = MEAN_FST)) +
  geom_point(alpha = 0.6, color = "steelblue") +
  labs(title = "Fst across chrI",
       x = "Position",
       y = "Mean Fst") +
  theme_minimal()

########################
#genome-wide scan (all 20 chromosomes)

#a short name for the pair
pair_name <- sub(".windowed.weir.fst", "", basename(FST_FILE))

#putting chromosomes in numeric order (chrXIX, the sex chromosome, was excluded from the analysis)
# (factor levels are beyond the lecture notes: they set the order ggplot uses for panels)
chrom_order <- c("chrI", "chrII", "chrIII", "chrIV", "chrV", "chrVI", "chrVII", "chrVIII", "chrIX", "chrX",
                 "chrXI", "chrXII", "chrXIII", "chrXIV", "chrXV", "chrXVI", "chrXVII", "chrXVIII", "chrXX", "chrXXI")
fst_data$CHROM <- factor(fst_data$CHROM, levels = chrom_order)

# top 1% threshold - windows above this are the 'empirical outliers' (candidate selective sweep regions)
threshold <- quantile(fst_data$MEAN_FST, 0.99)
threshold

#genome-wide plot, one panel per chromosome, with the top 1% threshold as a dashed red line
genome_plot <- ggplot(fst_data, aes(x = BIN_START / 1e6, y = MEAN_FST)) +
  geom_point(alpha = 0.4, size = 0.5, color = "steelblue") +
  geom_hline(yintercept = threshold, linetype = "dashed", color = "red") +
  facet_wrap(~CHROM, nrow = 1, scales = "free_x") +
  labs(title = paste("Fst in 5 kb windows:", pair_name),
       x = "Position (Mb)",
       y = "Mean Fst") +
  theme_minimal() +
  theme(axis.text.x = element_blank(),
        strip.text = element_text(size = 6))
genome_plot
ggsave(paste0("results/fst/", pair_name, "_genome_scan.png"), genome_plot, width = 14, height = 4)

#the top 1% windows, and how many fall on each chromosome (are chrI, chrIV and chrIX enriched, as in the paper?)
outliers <- fst_data %>%
  filter(MEAN_FST >= threshold) %>%
  arrange(desc(MEAN_FST))
head(outliers, 10)
outliers %>%
  count(CHROM) %>%
  arrange(desc(n))
write.csv(outliers, paste0("results/fst/", pair_name, "_top1pct_windows.csv"), row.names = FALSE)

