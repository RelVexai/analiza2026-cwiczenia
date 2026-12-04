#!/bin/bash
# Mapowanie przyciętych odczytów UHR/HBR własnym programem STAR

set -euo pipefail

TRIM=~/analiza2026/wyniki/blok2/fastp
REFS=~/analiza2026/wyniki/blok3/refs
IDX=~/analiza2026/wyniki/blok3/star_index
BAM=~/analiza2026/wyniki/blok3/bam_star
LOG=~/analiza2026/wyniki/blok3/logs_star
WATKI=4

mkdir -p "$IDX" "$BAM" "$LOG"

if [ ! -f "$IDX/SA" ]; then
  echo ">>> Budowanie indeksu STAR"
  STAR \
    --runThreadN "$WATKI" \
    --runMode genomeGenerate \
    --genomeDir "$IDX" \
    --genomeFastaFiles "$REFS/genome.fa" \
    --sjdbGTFfile "$REFS/genes.gtf" \
    --sjdbOverhang 99 \
    --genomeSAindexNbases 11
fi

for r1 in "$TRIM"/*_R1.trim.fq.gz; do
  s=$(basename "$r1" _R1.trim.fq.gz)
  echo ">>> STAR: $s"
  rm -rf "/tmp/star_${s}"
  STAR \
    --runThreadN "$WATKI" \
    --genomeDir "$IDX" \
    --readFilesIn "$TRIM/${s}_R1.trim.fq.gz" "$TRIM/${s}_R2.trim.fq.gz" \
    --readFilesCommand zcat \
    --outTmpDir "/tmp/star_${s}" \
    --outFileNamePrefix "$BAM/${s}_" \
    --outSAMtype BAM SortedByCoordinate

  mv "$BAM/${s}_Aligned.sortedByCoord.out.bam" "$BAM/${s}.bam"
  mv "$BAM/${s}_Log.final.out" "$LOG/${s}.star.log"
  mv "$BAM/${s}_Log.out" "$BAM/${s}_Log.progress.out" "$BAM/${s}_SJ.out.tab" "$LOG/"

  samtools index "$BAM/${s}.bam"
  samtools flagstat "$BAM/${s}.bam" > "$LOG/${s}.flagstat.txt"
  samtools stats "$BAM/${s}.bam" > "$LOG/${s}.stats.txt"
done

echo "Gotowe. BAM STAR: $BAM"
