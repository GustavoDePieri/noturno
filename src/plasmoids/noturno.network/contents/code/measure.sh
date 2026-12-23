#!/bin/sh
# Measures two public DNS servers at the same time. One line each: loss(%) average(ms) jitter(ms); average -1 = no answer
export LC_ALL=C
measure() {
    ping -n -q -c 6 -i 0.2 -W 1 -w 4 "$1" 2>/dev/null | awk '
        /packet loss/ { for (i = 1; i <= NF; i++) if ($i ~ /%$/) { p = $i; sub("%", "", p) } }
        /^rtt/ { split($4, t, "/"); m = t[2]; j = t[4] }
        END { if (p == "") p = 100; if (m == "") { m = -1; j = 0 } print p, m, j }'
}
measure 1.1.1.1 &
measure 8.8.8.8 &
wait
