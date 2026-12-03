#!/usr/bin/env bash
# Checks the stuck queue detector against real shaped `list-jobs` output.
set -eu
cd "$(dirname "$0")"
UNIT_GUARD_LIB=1 source ./unit-guard

check() { got=$(printf '%s\n' "$2" | count_stuck); [ "$got" = "$1" ] || { echo "FAIL: want $1 got $got"; exit 1; }; }

check 0 ""
# waiting, but for another job: healthy
check 0 "12 backup.service start waiting
└─      waiting for job 11 (network-online.target/start)
11 network-online.target start running"
# waiting for nothing: stuck
check 1 "42 report.timer start waiting"
check 2 "42 report.timer start waiting
43 sync.service start waiting
44 mail.service start running"
# last job in the list is the stuck one
check 1 "50 a.service start running
51 b.service start waiting"
echo ok
