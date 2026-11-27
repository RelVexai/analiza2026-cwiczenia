#!/bin/bash
# Skrypt wypisuje w pętli for ścieżki głównych katalogów w projekt_demo

set -euo pipefail

for kat in projekt_demo/dane/raw projekt_demo/wyniki projekt_demo/skrypty projekt_demo/logi; do
    echo "$kat"
done
