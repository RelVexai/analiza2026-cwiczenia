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
