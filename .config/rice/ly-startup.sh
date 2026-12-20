#!/bin/sh
# Palette de la console pour ly, installée dans /etc/ly par scripts/setup.sh.
# La console n'a que 16 couleurs : on les redéfinit (ordre : noir, rouge, vert,
# jaune, bleu, rose, cyan, blanc, puis les versions claires).
[ "$TERM" = linux ] || exit 0

i=0
for c in 0a0a0a e8628c a3bd9a dcc99a 94a6c9 d895b1 7a7a7a f5f5f5 \
         1c1c1c ff7aa8 bdd4b5 ede0bd b3c2e0 ebb3ca b5d6d6 ffffff; do
    printf '\033]P%x%s' "$i" "$c"
    i=$((i + 1))
done
printf '\033[2J\033[H' # repeint le fond avec la nouvelle palette
