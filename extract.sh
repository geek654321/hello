#!/bin/sh
set -u
IN="${1:-/tmp/probe.log}"
OUT="${2:-/tmp/probe_sections.txt}"
if [ ! -f "$IN" ]; then
  echo "usage: sh extract_probe.sh <raw log> [out]"
  exit 2
fi
awk '
  /^== \[/ { inseg=1; print; next }
  inseg && /^  / { print; next }
  /^Num +Type/ { print; next }
  /^[0-9]+ +breakpoint/ { print; next }
  /^Breakpoint [0-9]+ at/ { print; next }
  /Error in sourced command file/ { print "[GDB-ERROR] " $0; next }
  /^Cannot access memory/ { print "[GDB-ERROR] " $0; next }
  /^Unknown address space/ { print "[GDB-ERROR] " $0; next }
  { inseg=0 }
' "$IN" > "$OUT"
n=$(wc -l < "$OUT")
echo "sections: $OUT  ($n lines)"
grep -o "^== \[[0-9]\+\]" "$OUT" | tr -d '=[] ' | sort -n | tr '\n' ' '
echo
grep -c "GDB-ERROR" "$OUT" 2>/dev/null | sed 's/^/gdb errors: /'
