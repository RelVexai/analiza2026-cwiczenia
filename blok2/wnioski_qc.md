## Ćwiczenie 2.5 - raport MultiQC

## 1. Odsetek odczytów przechodzących filtry fastp
Filtry jakościowe i długościowe `fastp` przeszło od 97,67% do 99,11% odczytów we wszystkich próbkach:
- `HBR_1`: 98,74% (234 158 z 237 142 odczytów)
- `HBR_2`: 98,46% (285 184 z 289 652 odczytów)
- `HBR_3`: 99,11% (257 256 z 259 572 odczytów)
- `UHR_1`: 98,26% (446 888 z 454 784 odczytów)
- `UHR_2`: 98,17% (318 800 z 324 746 odczytów)
- `UHR_3`: 97,67% (362 260 z 370 884 odczytów)

Najwięcej odczytów straciła próbka `UHR_3` (odrzucono 2,33%, czyli 8624 odczyty). Główną przyczyną odrzucenia było skrócenie odczytów poniżej progu 50 zasad (`--length_required 50`: 8214 odczytów), co wynika z największego udziału sekwencji zawierających adaptery w tej próbce (2,10% odczytów, czyli 7786 przyciętych odczytów oraz 20 dimerów adapterów) w połączeniu z odcinaniem końców o niskiej jakości (`--cut_tail`).

## 2. Obecność adapterów i zmiana wykresu Adapter Content po przycięciu
W danych występowały sekwencje adapterów w niewielkim odsetku odczytów (od 0,82% w `HBR_3` do 2,10% w `UHR_3`, głównie na końcach 3' krótkich insertów, gdzie odczyty zachodziły na siebie). Przed przycięciem na wykresie `Adapter Content` w FastQC widać było niewielki wzrost krzywej zawartości adapterów pod koniec odczytów (na pozycjach ~85–100 pz). Po przycięciu programem `fastp` wykres `Adapter Content` stał się całkowicie płaski na poziomie ~0% wzdłuż całej długości odczytów we wszystkich 12 plikach.

## 3. Zmiana rozkładu długości odczytów
Przed przycięciem wszystkie surowe odczyty w każdym z 12 plików miały identyczną, stałą długość równą 100 zasad (wynikającą ze stałej liczby 100 cykli sekwencjonowania Illumina). Po uruchomieniu `fastp` rozkład długości rozszerzył się na zakres od 50 do 100 zasad (średnia długość spadła nieznacznie do ~98,9–100,0 pz w zależności od pliku, przy czym w `HBR_1_R1` pojawiły się pojedyncze odczyty o długości 101 pz po korekcji nakładających się par). Przyczyną zmiany jest przycinanie sekwencji adapterów oraz odcinanie ogonów o niskiej jakości (`--cut_tail`) na końcach 3' przy jednoczesnym zachowaniu odczytów o długości co najmniej 50 zasad (`--length_required 50`).

## 4. Porównanie próbek oraz różnice między UHR i HBR
Żadna próbka nie odbiega drastycznie jakością techniczną od pozostałych (wszystkie zachowują ponad 97,6% odczytów i ponad 92,3% zasad o jakości >= Q30 po przycięciu). Widać natomiast wyraźne, systematyczne różnice biologiczne pomiędzy warunkami UHR i HBR:
- Poziom duplikacji jest systematycznie wyższy w próbkach `UHR` (12,48%–14,55% wg `fastp`; 44,5%–52,2% w FastQC, najwyższy w `UHR_3`) niż w próbkach `HBR` (10,55%–11,99% wg `fastp`; 42,3%–44,8% w FastQC).
- Zawartość GC jest nieznacznie wyższa w próbkach z tkanki mózgowej `HBR` (~50,3%–50,7%) niż w mieszaninie linii nowotworowych `UHR` (~48,9%–49,6%).
- Próbki `HBR` cechują się też nieco wyższym odsetkiem zasad o jakości >= Q30 po przycięciu (~95,3%–95,4%) niż próbki `UHR` (~92,3%–92,5%).

## 5. Przydatność danych do mapowania
Dane w pełni nadają się do mapowania na genom referencyjny. Po przycięciu programem `fastp` usunięto śladowe adaptery oraz końcówki o niskiej jakości, zachowując od 97,67% do 99,11% par odczytów o średniej długości ~99–100 zasad i bardzo wysokiej jakości baz (ponad 92–95% zasad >= Q30), przy pełnej zgodności par R1 i R2.
