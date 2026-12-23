# depth_vs_pca.R
# Tests whether PCA axes reflect sequencing depth (a technical effect) rather than biology,
# by comparing each fish's number of reads (from fastp) with its PC scores (from PLINK)
# Author: Milan Khadka
# Date: 20 December 2026

# clear environment
rm(list = ls())

# package management
#install.packages("tidyverse")
library(tidyverse)

# set working directory and file paths
setwd("~/Documents/life4141_milan_coursework")
qc_path  <- "results/fastp_qc_per_fish.csv"
pca_path <- "results/pca/stick.95b.eigenvec"

########################
# 1. Read in the QC table (reads per fish)
qc <- read.csv(qc_path)
names(qc)         # check the column names
head(qc)          # check the first column holds the fish names (e.g. Cist_16001)

# rename the first column (fish names) to "ind" so it matches the PCA table
names(qc)[1] <- "ind"

########################
# 2. Read in the PCA (same steps as PC_plot.R)
pca <- read_table(pca_path, col_names = FALSE)
pca <- pca[,-1]
names(pca)[1] <- "ind"
names(pca)[2:ncol(pca)] <- paste0("PC", 1:(ncol(pca)-1))

# add population from the fish names
pca$spp <- NA
pca$spp[grep("Cist", pca$ind)] <- "cist"
pca$spp[grep("Obse", pca$ind)] <- "obse"
pca$spp[grep("Obsm", pca$ind)] <- "obsm"
pca$spp[grep("Scad", pca$ind)] <- "scad"

########################
# 3. Join the two tables by fish name.
both <- merge(pca, qc, by = "ind")
nrow(both)        # should be 45; if smaller, some names did not match

# reads in millions, for easier reading
both$reads_M <- both$reads_after / 1e6

# rough depth: reads x 150 bp / 472 Mb genome (assumes 150 bp reads; check in a fastp report)
both$depth_x <- both$reads_after * 150 / 472186657

########################
# 4. Plot reads against PC3, coloured by population
pop_colours <- c("cist" = "darkorange", "obse" = "blue", "obsm" = "darkcyan", "scad" = "darkgreen")

e <- ggplot(both, aes(x = reads_M, y = PC3, col = spp)) +
  geom_point(size = 3) +
  geom_text(data = filter(both, ind == "Obse_4_H8"), aes(label = ind), vjust = -1, size = 3, show.legend = FALSE) +
  scale_colour_manual(values = pop_colours) +
  labs(x = "Reads after trimming (millions)", y = "PC3", col = "Population") +
  theme_light()
e
ggsave("results/pca/stick.95b_reads_vs_PC3.png", e, width = 7, height = 5)

########################
# 5. Correlation between reads and PC3
# Spearman (rank) correlation, because reads fall into two groups (low Cist, high pure) rather than a straight line
# (cor.test is beyond the lecture notes: it gives a correlation coefficient rho and a p-value)

# (a) all 45 fish - but depth and population are confounded (all Cist fish are low-depth)
cor.test(both$reads_M, both$PC3, method = "spearman")

# (b) pure populations only (no Cist) - population cannot explain a correlation here
pure <- filter(both, spp != "cist")
cor.test(pure$reads_M, pure$PC3, method = "spearman")

# (c) where does Obse_4_H8 sit compared with the other Obse fish?
both %>%
  filter(spp == "obse") %>%
  select(ind, reads_M, depth_x, PC1, PC2, PC3) %>%
  arrange(reads_M)

########################
# 6. The same check for PC1 and PC2 (should be biology, not depth, among the pure fish)
cor.test(pure$reads_M, pure$PC1, method = "spearman")
cor.test(pure$reads_M, pure$PC2, method = "spearman")