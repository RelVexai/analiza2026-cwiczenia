# Blok 1

## Ćwiczenie 1.1 – struktura katalogów i skrypt Bash
Utworzyłam jednym poleceniem `mkdir -p` z rozwinięciem nawiasów klamrowych strukturę katalogów projektu (`dane/raw`, `wyniki`, `skrypty`, `logi`). Następnie napisałam skrypt `lista_katalogow.sh` z nagłówkiem `#!/bin/bash`, komentarzem opisującym działanie oraz trybem ścisłym `set -euo pipefail`, który w pętli `for` wypisuje ścieżki katalogów. Standardowe wyjście przekierowałam do pliku `lista.txt`, a błędy do `lista.log`.

Użyte polecenia:
- `mkdir -p ~/analiza2026/cwiczenia01/projekt_demo/{dane/raw,wyniki,skrypty,logi}`
- `chmod +x projekt_demo/skrypty/lista_katalogow.sh`
- `./projekt_demo/skrypty/lista_katalogow.sh > projekt_demo/wyniki/lista.txt 2> projekt_demo/logi/lista.log`

## Ćwiczenie 1.2 – przetwarzanie tabeli TSV i pętla `for`
Na pliku `geny.tsv` wykonałam filtrowanie, sortowanie i podsumowania z użyciem potoków oraz programów `grep`, `cut`, `sort`, `uniq` i `awk`:

- Nazwy genów typu `lncRNA`:
  `grep -w 'lncRNA' geny.tsv | cut -f 1`
- Liczba genów z każdego chromosomu:
  `tail -n +2 geny.tsv | cut -f 2 | sort | uniq -c`
- Gen o najmniejszej niezerowej liczbie zliczeń:
  `awk -F'\t' 'NR > 1 && $4 > 0' geny.tsv | sort -t$'\t' -k4,4n | head -n 1`
- Suma zliczeń genów `protein_coding`:
  `awk -F'\t' 'NR > 1 && $3 == "protein_coding" { s += $4 } END { print s }' geny.tsv`

Następnie utworzyłam trzy puste pliki FASTQ (`HBR_{1,2,3}_R1.fq.gz`) w `projekt_demo/dane/raw` i napisałam pętlę `for` wykorzystującą `basename` do wyciągnięcia samych nazw próbek i dopisania ich do pliku `projekt_demo/wyniki/probki.txt`:

- `touch projekt_demo/dane/raw/HBR_{1,2,3}_R1.fq.gz`
- `for f in projekt_demo/dane/raw/*_R1.fq.gz; do basename "$f" _R1.fq.gz >> projekt_demo/wyniki/probki.txt; done`

**Wniosek (`>` vs `>>`):** Operator `>>` dopisuje nowe linie na końcu pliku, dlatego po dwukrotnym uruchomieniu pętli w `probki.txt` znalazło się 6 wpisów (lista próbek zapisana dwa razy). Gdyby w pętli użyć pojedynczego znaku `>`, plik byłby nadpisywany (czyszczony) w każdej iteracji i po zakończeniu zawierałby wyłącznie nazwę ostatniej próbki (`HBR_3`).

## Ćwiczenie 1.3 – środowiska conda i mamba
Utworzyłam środowisko `qc` na podstawie pliku `qc-env.yml` i sprawdziłam wersje zainstalowanych narzędzi:
- `FastQC v0.13.0`
- `fastp 1.4.0`
- `multiqc, version 1.35`

Wyeksportowałam środowisko z flagą `--from-history` do pliku `qc-from-history.yml`. Porównanie wykazało, że w pliku `qc-env.yml` jawnie zdefiniowałam **3 pakiety**, natomiast pełny eksport środowiska (`mamba env export -n qc | wc -l`) ma **152 linie**, co pokazuje, ile dodatkowych zależności (m.in. Python, Java i biblioteki systemowe) `mamba` dobrała automatycznie.

Następnie utworzyłam plik `seqkit-env.yml` z pakietem `seqkit=2`, zbudowałam środowisko `seqkit` (`seqkit v2.14.0`), sprawdziłam statystyki pliku `mini.fq` za pomocą `seqkit stats` (3 sekwencje DNA, łącznie 87 pz, długość każdej 29 pz), a na koniec usunęłam środowisko poleceniem `mamba env remove -n seqkit`.
## Dostęp SSH do BEM2 (Ćwiczenie 1.5)
Skonfigurowałam wpis `Host bem2` (użytkownik `wikkow3886`, host `ui.wcss.pl`) w pliku `~/.ssh/config` z użyciem klucza `~/.ssh/id_ed25519`. Dostęp SSH działa poprawnie, utworzyłam katalog `~/analiza2026` na klastrze.


# Blok 2

## Ćwiczenie 2.1 – pobranie danych i sprawdzenie integralności
Pobrałam archiwum `sample_data.zip`, rozpakowałam je do katalogu `~/analiza2026/dane/uhr_hbr` i zweryfikowałam jego integralność na podstawie sumy kontrolnej MD5 (`e7b37e5bb577dfa668be43f44a3419e3`). Następnie utworzyłam katalog wyników `~/analiza2026/wyniki/blok2` oraz strukturę `blok2/{skrypty,raporty}` w repozytorium. Rozmiary rozpakowanych katalogów sprawdziłam poleceniem `du -sh`:
- `reads/`: 114 MB (średnio ~9,5 MB na jeden z 12 plików FASTQ)
- `refs/`: 76 MB

## Ćwiczenie 2.2 – wstępne sprawdzenie danych FASTQ i referencyjnych
Z użyciem potoków Bash (`zcat`, `awk`, `paste`, `sort`, `uniq`, `grep`, `cut`) sprawdziłam podstawowe statystyki odczytów oraz plików referencyjnych:

- Liczba odczytów w plikach FASTQ (`for f in *.fq.gz; do n=$(zcat "$f" | wc -l); echo -e "$f\t$(( n / 4 ))"; done`):
  Wszystkie pary R1 i R2 w obrębie każdej próbki mają identyczną liczbę odczytów — dla `HBR_1` po 118 571, dla `HBR_2` po 144 826, dla `HBR_3` po 129 786, dla `UHR_1` po 227 392, dla `UHR_2` po 162 373, a dla `UHR_3` po 185 442 odczytów.
- Długość odczytów (`zcat *.fq.gz | awk 'NR % 4 == 2 { print length($0) }' | sort -n | uniq -c`):
  Wszystkie 1 936 780 odczytów w zbiorze mają jednakową długość 100 zasad.
- Zgodność identyfikatorów par dla próbki `UHR_1` (`paste <(nazwy UHR_1_R1.fq.gz) <(nazwy UHR_1_R2.fq.gz) | awk '$1 != $2' | head`):
  Brak wyników na wyjściu potwierdził, że identyfikatory oraz kolejność odczytów w plikach `R1` i `R2` są w 100% zgodne.
- Charakterystyka sekwencji referencyjnych (`22.fa` i `ERCC92.fa`):
  Za pomocą `awk` i `tr -cd 'Nn' | wc -c` ustaliłam, że chromosom 22 ma całkowitą długość 50 818 468 pz, z czego 11 658 691 (22,94%) stanowią nieokreślone zasady (`N`). Z kolei długość 92 syntetycznych transkryptów w `ERCC92.fa` mieści się w zakresie od 273 pz (`ERCC-00077`) do 2022 pz (`ERCC-00104`).
- Anotacje genów w `22.gtf` i `ERCC92.gtf`:
  Plik `22.gtf` opisuje 1371 unikalnych genów, wśród których najliczniejsze typy (`gene_type`) to `protein_coding` (438), `lincRNA` (167) oraz `processed_pseudogene` (155). Porównanie kolumny cech (`cut -f 3 ... | sort | uniq -c`) wykazało, że `ERCC92.gtf` zawiera wyłącznie 92 rekordy typu `exon` (po jednym na każdy transkrypt spike-in), podczas gdy `22.gtf` ma rozbudowaną hierarchię (`gene`, `transcript`, `exon`, `CDS`, `UTR`, `start_codon`, `stop_codon`, `Selenocysteine`). W pliku `ERCC92.gtf` wystarcza pojedynczy typ cechy (`exon`), ponieważ syntetyczne transkrypty kontrolne ERCC to gotowe, pojedyncze cząsteczki RNA pozbawione intronów, wariantów alternatywnego splicingu oraz regionów kodujących wymagających podziału na CDS i UTR.

## Ćwiczenie 2.3 – jakość w zapisie Phred+33
Przeanalizowałam kodowanie jakości Phred+33 oraz jej rozkład w pliku `HBR_1_R1.fq.gz`:
- Wartości jakości zakodowane przez poszczególne znaki: `F` (ASCII 70) odpowiada Q = 37, `:` (ASCII 58) to Q = 25, natomiast `,` (ASCII 44) oznacza Q = 11.
- Zmodyfikowanym skryptem `awk` (zliczającym odczyty spełniające warunek `s / length($0) < 30`) sprawdziłam pierwsze 1000 odczytów `HBR_1_R1.fq.gz` i wykryłam 33 odczyty ze średnią jakością poniżej Q30.
- Rozkład pojedynczych znaków jakości wyznaczyłam potokiem `zcat HBR_1_R1.fq.gz | head -n 4000 | awk 'NR % 4 == 0' | fold -w 1 | sort | uniq -c | sort -k1,1nr` — najczęstszym znakiem okazało się `J` (25 804 wystąpień), odpowiadające jakości Q = 41 (ASCII 74).

## Ćwiczenie 2.4 – ocena raportów FastQC (`HBR_1_R1` i `HBR_1_R2`)
Sprawdziłam raporty kontroli jakości FastQC dla pary `HBR_1_R1` i `HBR_1_R2`. Oba pliki uzyskały identyczny zestaw czterech flag ostrzegawczych lub nieprawidłowości:
- `Per base sequence content`: FAIL
- `Per sequence GC content`: WARN
- `Sequence Duplication Levels`: WARN
- `Overrepresented sequences`: WARN

Wszystkie cztery flagi są oczekiwaną cechą danych RNA-seq, a nie błędem sekwencjonowania — zaburzenie składu zasad na początku odczytu (FAIL) wynika z nielosowej hybrydyzacji starterów random hexamers podczas odwrotnej transkrypcji, natomiast odchylenia rozkładu GC, podwyższona duplikacja oraz nadreprezentowane sekwencje (WARN) są naturalnym skutkiem wysokiej ekspresji dominujących transkryptów specyficznych dla badanej tkanki mózgowej.

W parze `HBR_1` oba odczyty mają wysoką ogólną jakość (PASS w *Per base sequence quality*), jednak odczyt R2 (*reverse*) charakteryzuje się większym rozrzutem wartości jakości oraz minimalnie wyższym poziomem duplikacji (56,4% unikalnych odczytów w R2 wobec 57,3% w R1). Zwykle niższą jakość ma odczyt R2, ponieważ jest sekwencjonowany jako drugi — po wielu cyklach chemicznych odczytu R1 i etapie odwracania nici (*paired-end turnaround*), co nasila rozfazowanie klastrów (*phasing*/*pre-phasing*), spadek wydajności polimerazy oraz stopniową degradację odczynników.

## Ćwiczenie 2.6 – podsumowanie przebiegu Bloku 2
W ramach Bloku 2 pracowałam na referencyjnym zestawie danych RNA-seq z projektu MAQC/SEQC porównującym preparaty `UHR` (mieszanina RNA z dziesięciu linii komórek nowotworowych, z dodatkiem ERCC Mix 1) oraz `HBR` (RNA z tkanki mózgu od wielu dawców, z dodatkiem ERCC Mix 2) w 3 powtórzeniach na warunek (paired-end, 100 zasad, chromosom 22 i transkrypty ERCC). Archiwum `sample_data.zip` rozpakowałam do `~/analiza2026/dane/uhr_hbr` i zweryfikowałam sumą MD5.

Przed uruchomieniem narzędzi sprawdziłam poleceniami powłoki liczbę i długość odczytów w plikach FASTQ, zgodność identyfikatorów par R1 i R2, długość oraz udział zasad `N` w `22.fa`, zakres długości transkryptów w `ERCC92.fa`, strukturę anotacji w `22.gtf` i `ERCC92.gtf` oraz kodowanie jakości Phred+33.

Cały proces kontroli jakości i przycinania zautomatyzowałam w skrypcie `blok2/skrypty/qc.sh`. W programie `fastp` zastosowałam automatyczne wykrywanie adapterów dla par (`--detect_adapter_for_pe`), przycinanie końców 3' poniżej średniej jakości Q20 (`--cut_tail --cut_mean_quality 20`), próg jakości pojedynczej zasady Q20 (`--qualified_quality_phred 20`) oraz odrzucanie odczytów krótszych niż 50 zasad (`--length_required 50`).
# Blok 3

## Ćwiczenie 3.1 - środowisko 'align'
Aktywowałam środowisko conda `align` (`mamba activate align`), sprawdziłam wersje zainstalowanych narzędzi oraz utworzyłam katalogi `blok3/skrypty` i `blok3/raporty` w repozytorium:
- `hisat2`: 2.2.3
- `samtools`: 1.25
## Ćwiczenie 3.2 - połączenie referencji i indeksy HISAT2
Połączyłam sekwencje referencyjne `22.fa` i `ERCC92.fa` do pliku `genome.fa` (93 sekwencje: chromosom 22 oraz 92 transkrypty ERCC) oraz pliki anotacji `22.gtf` i `ERCC92.gtf` do `genes.gtf`. Z anotacji wyekstrahowałam znane miejsca splicingu i eksony, a następnie zbudowałam indeks HISAT2 (`~/analiza2026/wyniki/blok3/refs/genome`):
- Liczba linii w `genes.ss`: 7605
- Liczba linii w `genes.exon`: 6603
- Rozmiar katalogu `wyniki/blok3/refs/`: 156 MB

## Ćwiczenie 3.3 – mapowanie próbki `HBR_1`
Zmapowałam przycięte odczyty próbki `HBR_1` programem HISAT2 (`--dta`) i posortowałam wynik za pomocą `samtools sort`:
- Liczba par odczytów na wejściu: 117 079 par (234 158 odczytów pierwotnych)
- Odsetek zmapowanych odczytów: 99,92% (w logu HISAT2: 99.92% overall alignment rate; w `flagstat`: 233 972 z 234 158 odczytów pierwotnych, czyli 99,92%, oraz 236 247 z 236 433 wszystkich rekordów, tj. 99,92%)
- Odsetek properly paired: 99,86% (233 824 odczyty / 116 912 par w `flagstat`, co odpowiada sumie par zmapowanych zgodnie w logu HISAT2: 116 188 unikalnie + 724 wielokrotnie = 116 912 par, czyli 99,86%)

Liczby z logu HISAT2 i z `samtools flagstat` w pełni do siebie pasują: HISAT2 podaje statystyki dla par wejściowych (117 079), natomiast `flagstat` zlicza pojedyncze odczyty (2 × 117 079 = 234 158 odczytów pierwotnych plus 2275 dopasowań wtórnych/secondary dla odczytów wielokrotnie mapujących się, co daje 236 433 rekordy w pliku BAM).

## Ćwiczenie 3.4 – odczyty z intronami w pliku `HBR_1.bam`
1. Trzy przykładowe odczyty zawierające przerwę intronową (`N` w polu CIGAR):
  - `chr22:15784998`, CIGAR: `60M2114N40M`
  - `chr22:15785022`, CIGAR: `36M3527N64M`
  - `chr22:15788613`, CIGAR: `87M120N13M`
2. Całkowita liczba rekordów w `HBR_1.bam` z `N` w polu CIGAR: 23 444.
3. Zakres długości przerw `N` w pierwszej setce takich odczytów: od 82 pz (najkrótsza) do 19 720 pz (najdłuższa).

## Ćwiczenie 3.5 – mapowanie wszystkich próbek (`mapuj.sh`) i MultiQC
Napisałam i uruchomiłam skrypt `blok3/skrypty/mapuj.sh` mapujący wszystkie sześć przyciętych bibliotek programem HISAT2 oraz generujący statystyki `samtools flagstat` i `samtools stats`. Na podstawie logów wygenerowałam zbiorczy raport `multiqc_mapowanie.html` i zapisałam go w `blok3/raporty/`. Szczegółowe zestawienie wyników umieściłam w pliku `blok3/wnioski_mapowanie.md`.

## Ćwiczenie 3.6 – weryfikacja odczytu przecinającego intron
W pliku `HBR_1.bam` zidentyfikowałam odczyt `HWI-ST718_146963544:7:2306:13698:25729` (chr22:15784998, CIGAR `60M2114N40M`) mapujący się na granicy ekson–intron w obrębie genu `DUXAP8`. Opis umieściłam w `blok3/wnioski_mapowanie.md`.

## Ćwiczenie 3.7 – weryfikacja odtwarzalności i podsumowanie Bloku 3
Usunęłam katalog `~/analiza2026/wyniki/blok3/bam` z zachowaniem wcześniej wygenerowanego indeksu i ponownie uruchomiłam skrypt `blok3/skrypty/mapuj.sh` — wszystkie sześć plików BAM oraz ich indeksy `.bai` zostały poprawnie odtworzone (łącznie 136 MB).

Podsumowanie etapu mapowania:
- Wejście: przycięte parowane odczyty FASTQ z Bloku 2 (`*_R1.trim.fq.gz` i `*_R2.trim.fq.gz` dla próbek HBR_1–3 i UHR_1–3), sekwencje referencyjne chromosomu 22 oraz 92 kontrolnych transkryptów ERCC (`22.fa`, `ERCC92.fa`) i odpowiadające im pliki anotacji (`22.gtf`, `ERCC92.gtf`).
- Budowa indeksu: połączyłam pliki FASTA w `genome.fa` (93 sekwencje) oraz pliki GTF w `genes.gtf`, wyekstrahowałam znane miejsca splicingu (`genes.ss`) i eksony (`genes.exon`), a następnie zbudowałam indeks HISAT2 (`genome.*.ht2`) z wykorzystaniem tych anotacji.
- Ocena jakości mapowania: sprawdziłam metryki w logach HISAT2 (`overall alignment rate` powyżej 99,89% dla wszystkich próbek), raportach `samtools flagstat` (`properly paired` od 99,64% do 99,87%) i `samtools stats`, wygenerowałam zbiorczy raport `multiqc_mapowanie.html` oraz zweryfikowałam obecność poprawnie zamapowanych odczytów przecinających introny (operacja `N` w polu CIGAR).

## Ćwiczenie 3.8 – samodzielne mapowanie programem STAR
Utworzyłam plik konfiguracyjny `blok3/star-env.yml`, zbudowałam i aktywowałam środowisko conda `star` oraz sprawdziłam wersje narzędzi:
- Nazwa środowiska: `star`
- `STAR`: 2.7.10b
- `samtools`: 1.25

Parametry indeksu STAR (`~/analiza2026/wyniki/blok3/star_index`):
- Referencja: połączone `genome.fa` i `genes.gtf` (chr22 + ERCC92), aby zachować spójność i pełną porównywalność z wynikami HISAT2 oraz uwzględnić transkrypty kontrolne ERCC.
- `--sjdbOverhang 99`: po przycięciu programem `fastp` długości odczytów mieszczą się w przedziale 50–100 pz, więc dla maksymalnej długości 100 pz przyjęłam $100 - 1 = 99$.
- `--genomeSAindexNbases 11`: długość połączonej referencji wynosi $L = 50\,901\,224\text{ pz}$, co daje $\min(14, \log_2(L)/2 - 1) = 11,8006$, czyli 11 po odrzuceniu części ułamkowej.

### Wyniki mapowania STAR (Ćwiczenie 3.8)
Zbudowałam indeks STAR w katalogu `~/analiza2026/wyniki/blok3/star_index` i zmapowałam wszystkie sześć próbek przyciętych odczytów skryptem `blok3/skrypty/mapuj_star.sh` (z wykorzystaniem `--outTmpDir /tmp/star_${s}` ze względu na brak obsługi plików FIFO we współdzielonym katalogu Vagranta). Całkowity odsetek zmapowanych par odczytów wyniósł 99,95%–99,96% dla wszystkich bibliotek. Szczegółowe porównanie wyników HISAT2 i STAR umieściłam w pliku `blok3/wnioski_mapowanie.md`.
