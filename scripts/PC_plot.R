# PC_plot.R
# Plots the PLINK PCA of 45 three-spined sticklebacks (core dataset stick.95b, 72,131 LD-pruned SNPs):
# a scree plot of variance explained, PC1 vs PC2 and PC3 vs PC4, coloured by population
# LIFE4141 coursework_milan_khadka (December 2026)

# clear your global environment
rm(list=ls())

# set the directory you want to work in
# Ensure you have moved the plink output from HPC to working directory.
setwd("~/Documents/life4141_milan_coursework") 

# Load tidyverse package - collection of packages designed for data science
### See https://speciationgenomics.github.io/pca/ for further information
#install.packages("tidyverse")
library(tidyverse)
library(tibble)

# Read in data
# Use a combination of functions
pca <- read_table("results/pca/stick.95b.eigenvec", col_names = FALSE) 
eigenval <- scan("results/pca/stick.95b.eigenval")

# Some cleaning up is needed first
# Remove nuisance column (family ID, a copy of the sample ID because of --double-id)
pca <- pca[,-1]
# set names
names(pca)[1] <- "ind"
names(pca)[2:ncol(pca)] <- paste0("PC", 1:(ncol(pca)-1))
## Edit the species names and populations
head(pca$ind)

# The Individual names include the original path at the moment, get rid of this first
# sample names are already clean as read groups were added during mapping,
pca$ind <- gsub("/gpfs01/home/mbxmk5/life4141_milan_coursework/bam/", "", pca$ind)   # CHANGED: path updated to my bam folder
pca$ind <- gsub("\\.rmd\\.bam$", "", pca$ind)

# Create a vector for species (spp), fill with NA initially
spp <- rep(NA, length(pca$ind))

# Assign species names based on patterns
spp[grep("Cist", pca$ind)] <- "cist"
spp[grep("Obse", pca$ind)] <- "obse"
spp[grep("Obsm", pca$ind)] <- "obsm"
spp[grep("Scad", pca$ind)] <- "scad"

# Create a vector for locations (loc)
loc <- rep(NA, length(pca$ind))
loc[grep("Cist", pca$ind)] <- "lochcist"
loc[grep("Obs", pca$ind)] <- "lochobs"
loc[grep("Scad", pca$ind)] <- "lochscad"
print(loc)

# Combine species and location into one label
spp_loc <- paste0(spp, "_", loc)
print(spp_loc)

# Remake dataframe, using as.tibble for easy summaries
pca <- as_tibble(data.frame(pca, spp, loc, spp_loc))

# checking every fish got a population 
pca %>%
  count(spp)

########################
# Plotting the data

# adding set of colours, matching the FigTree figure
pop_colours <- c("cist" = "darkorange", "obse" = "blue", "obsm" = "darkcyan", "scad" = "darkgreen")

# Convert to percentage variance explained
# NOTE: this is the percentage of the variance captured by the 20 PCs plink calculated, not of all variation  # ADDED
pve <- data.frame(PC = 1:length(eigenval), pve = eigenval/sum(eigenval)*100)   # changed so that it works for any number of PCs

# Make bar plot (scree plot)
a <- ggplot(pve, aes(PC, pve)) +
  geom_bar(stat = "identity")
a <- a + ylab("Percentage variance explained") + theme_light() 
a
ggsave("results/pca/stick.95b_scree.png", a, width = 6, height = 4) #saving the plot

# Calculate the cumulative sum of the percentage variance explained
cumsum(pve$pve) #first three axes explain about 30% (29.7%) of the variance in the 20 PCs

# Plot the PCA
# feel free to edit this code to make the plots your own!
b <- ggplot(pca, aes(PC1, PC2, col = spp, shape = loc)) +
  geom_point(size = 3)
b <- b + scale_colour_manual(values = pop_colours)                         #matching the tree figure
b <- b + coord_equal() + theme_light()
b <- b + xlab(paste0("PC1 (", signif(pve$pve[1], 3), "%)")) + ylab(paste0("PC2 (", signif(pve$pve[2], 3), "%)"))   #saved into b
b
ggsave("results/pca/stick.95b_PC1_PC2.png", b, width = 7, height = 6)      #saving the plot

#creating the same plot with the Cist fish and Obse_4_H8 labelled, to compare each fish with its place in the tree
to_label <- pca %>%
  filter(spp == "cist" | ind == "Obse_4_H8")
c <- b + geom_text(data = to_label, aes(label = ind), size = 2.5, vjust = -1, show.legend = FALSE)
c
ggsave("results/pca/stick.95b_PC1_PC2_labelled.png", c, width = 7, height = 6)

#PC3 vs PC4, because the scree plot shows PCs 1-4 stand out from the rest
d <- ggplot(pca, aes(PC3, PC4, col = spp, shape = loc)) +
  geom_point(size = 3)
d <- d + scale_colour_manual(values = pop_colours)
d <- d + coord_equal() + theme_light()
d <- d + xlab(paste0("PC3 (", signif(pve$pve[3], 3), "%)")) + ylab(paste0("PC4 (", signif(pve$pve[4], 3), "%)"))
d
ggsave("results/pca/stick.95b_PC3_PC4.png", d, width = 7, height = 6)