# pca_filter_comparison.R
# script to check if the PCA (PC1 vs PC2) look the same at each SNP filter (70b, 90b, 95b, 100b)
# part of LIFE4141 coursework (milan khadka, Dec 2026)

# clearing global environment
rm(list=ls())

# setting working directory
setwd("~/Documents/life4141_milan_coursework")

# Load libraries
library(ggplot2)
library(dplyr)

# the four filtered datasets
datasets <- c("stick.70b", "stick.90b", "stick.95b", "stick.100b")

# giving colours
pop_colours <- c("cist" = "darkorange", "obse" = "blue", "obsm" = "darkcyan", "scad" = "darkgreen")

# empty data frame to collect the PC scores from all four datasets
all_pca <- data.frame()

for (d in datasets) {
  # PC scores (column 1 = copy of the fish name from --double-id, column 2 = fish name, then PC1, PC2, ...)
  pca <- read.table(paste0("results/pca/", d, ".eigenvec"), header = FALSE)
  
  # variance explained by each PC, as a % of the 20 PCs plink calculated
  eigenval <- scan(paste0("results/pca/", d, ".eigenval"))
  pve <- eigenval / sum(eigenval) * 100
  
  # keep the fish name, PC1 and PC2
  one <- data.frame(ind = pca$V2,
                    PC1 = pca$V3,
                    PC2 = pca$V4)
  
  # population = first 4 letters of the fish name, in lower case (e.g. "Cist_16001" -> "cist")
  one$spp <- tolower(substr(one$ind, 1, 4))
  
  # panel label: dataset name plus the % variance of PC1 and PC2
  one$dataset <- paste0(d, "  (PC1 ", round(pve[1], 1), "%, PC2 ", round(pve[2], 1), "%)")
  
  # add to the collection
  all_pca <- rbind(all_pca, one)
}

# check: every dataset should have 45 fish
all_pca %>% count(dataset)

# keep the panels in filter order (70b, 90b, 95b, 100b)
all_pca$dataset <- factor(all_pca$dataset, levels = unique(all_pca$dataset))

# one panel per dataset
pca_compare <- ggplot(all_pca, aes(x = PC1, y = PC2, colour = spp)) +
  geom_point(size = 2) +
  scale_colour_manual(values = pop_colours) +
  facet_wrap(~dataset, nrow = 2, scales = "free") +
  theme_light()
pca_compare
ggsave("results/pca/phase4_pca_by_filter.png", pca_compare, width = 10, height = 8)