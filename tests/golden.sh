#!/bin/sh
# Compares encode/decode with the recorded outputs in golden.tsv.
#   sh tests/golden.sh            check
#   sh tests/golden.sh --record   overwrite golden.tsv (only for intended changes)
cd "$(dirname "$0")" || exit 1
haskell() { printf '%s\n' "$3" | decode "$1" | encode "$2"; }
perl_() { FROM=$1 TO=$2 TEXT=$3 perl -MEncode::Arabic -e \
    'print encode($ENV{TO}, decode $ENV{FROM}, $ENV{TEXT}), "\n"' 2>/dev/null; }
line() {
    for to in utf-8 buckwalter habash parkinson; do
        hto=$to; [ $to = utf-8 ] && hto=utf8
        printf 'haskell\tarabtex\t%s\t%s\t%s\n' $to "$1" "$(haskell arabtex $hto "$1")"
        printf 'perl\tarabtex\t%s\t%s\t%s\n'    $to "$1" "$(perl_ arabtex $to "$1")"
    done
    printf 'haskell\tzdmg\tutf-8\t%s\t%s\n' "$1" "$(haskell zdmg utf8 "$1")"
    printf 'perl\tzdmg\tutf-8\t%s\t%s\n' "$1" "$(perl_ arabtex-zdmg utf-8 "$1")"
}
hex() { od -An -v -tx1 | tr -d ' \n'; }
names="arabtex lagally tex zdmg arabtex_zdmg arabtex-zdmg buckwalter tim parkinson dil habash soudi hsb
    winarabic cp1256 windows_1256 windows-1256 isoarabic iso_8859_6 iso-8859-6 macarabic macfarsi
    dosarabic cp864 dosfarsi cp1006 asmo449 isiri3342 utf-8"
every() {   # each name known to the executables, in both directions, bytes as hexadecimal
    text='اِقرَأ الدَّرسَ ١٢٣ پ'
    for name in $names; do
        printf 'haskell\tutf-8\t%s\t%s\t%s\n' $name "$text" "$(printf %s "$text" | encode $name 2>/dev/null | hex)"
        printf 'haskell\t%s\tutf-8\t%s\t%s\n' $name 'kitAbuN \\307\\341' "$(printf 'kitAbuN \307\341' | decode $name 2>/dev/null | hex)"
    done
}
run() {     # one background job per input line, joined in the original order
    dir=$(mktemp -d); n=100
    while IFS= read -r text; do n=$((n + 1)); line "$text" > "$dir/$n" & done < input.txt
    every > "$dir/200" &
    wait; cat "$dir"/*; rm -r "$dir"
}
if [ "$1" = --record ]; then run > golden.tsv; exit; fi
out=$(mktemp); run > "$out"
diff golden.tsv "$out" && echo "golden: $(wc -l < golden.tsv) outputs unchanged"
