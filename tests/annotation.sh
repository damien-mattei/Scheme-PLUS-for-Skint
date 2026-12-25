#!/bin/bash
# annotation.sh : the program annotation/prog+.scm (ANNOTATION-ON) and its library , converted , then run by Skint ,
# must print expected.txt
D=$(cd "$(dirname "$0")" && pwd); R=$(dirname "$D")
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; cd "$T" || exit 1; mkdir -p my
"$R/curly-infix2prefix4skint" "$D/annotation/lib+.sld" > my/lib.sld && "$R/curly-infix2prefix4skint" -I "$PWD" "$D/annotation/prog+.scm" > prog.scm || exit 1
timeout 100 "$R/skint+" prog.scm < /dev/null > out 2>&1
if diff "$D/annotation/expected.txt" out > d; then echo "annotation : ok"; else echo "annotation : FAILED"; head -12 d; exit 1; fi
