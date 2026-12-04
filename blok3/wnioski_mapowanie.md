## Ćwiczenie 3.5 – wyniki mapowania HISAT2 dla wszystkich próbek
- HBR_1: overall alignment rate 99,92%, properly paired 99,86%
- HBR_2: overall alignment rate 99,92%, properly paired 99,87%
- HBR_3: overall alignment rate 99,92%, properly paired 99,87%
- UHR_1: overall alignment rate 99,89%, properly paired 99,64%
- UHR_2: overall alignment rate 99,90%, properly paired 99,70%
- UHR_3: overall alignment rate 99,90%, properly paired 99,68%

Żadna próbka nie odstaje — wszystkie sześć bibliotek osiągnęło wysoki i wyrównany poziom mapowania powyżej 99,89% oraz odsetek par zmapowanych zgodnie powyżej 99,64%. Próbki HBR mają minimalnie wyższy odsetek par properly paired (~99,86%–99,87%) niż próbki UHR (~99,64%–99,70%), ale różnica jest marginalna.

## Ćwiczenie 3.6 – analiza odczytu przecinającego intron (bez IGV)
- Odczyt: HWI-ST718_146963544:7:2306:13698:25729 (chr22:15784998)
- Gen: DUXAP8 (ENSG00000206195.10)
- CIGAR: 60M2114N40M (60 pz dopasowanych w eksonie 1, przerwa intronowa 2114 pz, 40 pz dopasowanych w kolejnym eksonie)

## Ćwiczenie 3.8 – porównanie mapowania HISAT2 i STAR
Zestawienie wyników dla wszystkich próbek (HISAT2 vs STAR: zmapowane ogółem [unikalnie + wielokrotnie] / properly paired w flagstat):
- HBR_1: HISAT2 99,92% (99,86% properly paired) vs STAR 99,95% [99,42% unikalnie + 0,53% wielokrotnie] (100,00% properly paired)
- HBR_2: HISAT2 99,92% (99,87% properly paired) vs STAR 99,95% [99,40% unikalnie + 0,55% wielokrotnie] (100,00% properly paired)
- HBR_3: HISAT2 99,92% (99,87% properly paired) vs STAR 99,96% [99,42% unikalnie + 0,54% wielokrotnie] (100,00% properly paired)
- UHR_1: HISAT2 99,89% (99,64% properly paired) vs STAR 99,96% [97,91% unikalnie + 2,05% wielokrotnie] (100,00% properly paired)
- UHR_2: HISAT2 99,90% (99,70% properly paired) vs STAR 99,96% [97,92% unikalnie + 2,04% wielokrotnie] (100,00% properly paired)
- UHR_3: HISAT2 99,90% (99,68% properly paired) vs STAR 99,95% [97,94% unikalnie + 2,01% wielokrotnie] (100,00% properly paired)

Wnioski o jakości bibliotek w pełni się zgadzają między obydwoma narzędziami — wszystkie sześć próbek mapuje się niemal w 100%, a żadna biblioteka nie odstaje jakościowo. Różnica w wartości `properly paired` z `flagstat` (100,00% w STAR vs 99,64%–99,87% w HISAT2) wynika z faktu, że STAR domyślnie nie zapisuje do pliku BAM odczytów niezmapowanych (unmapped), podczas gdy HISAT2 umieszcza je w pliku wyjściowym. W obu programach widać również spójną właściwość biologiczną: w bibliotekach UHR około 2% odczytów mapuje się w wielu miejscach (w HBR ok. 0,5–0,6%).
