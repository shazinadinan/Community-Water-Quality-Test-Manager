#!/usr/bin/env bash
# Automated tests for CA1, CA2 and CA3.  Run from the repository root:
#   bash tests/run_tests.sh            run all checks and compare with tests/expected/
#   bash tests/run_tests.sh --update   regenerate tests/expected/ (only after you REVIEWED the output)
# rand() values depend on the C library (expected files were made with g++ on Linux/glibc).
cd "$(dirname "$0")/.." || exit 1
UPDATE=0; [ "$1" = "--update" ] && UPDATE=1
mkdir -p build tests/tmp tests/actual; rm -rf tests/tmp/*
PASS=0; FAIL=0
ok(){ echo "PASS  $1"; PASS=$((PASS+1)); }
bad(){ echo "FAIL  $1"; FAIL=$((FAIL+1)); }
check(){ if grep -q -- "$3" "tests/actual/$2"; then ok "$1"; else bad "$1   (not found: $3)"; fi; }
build(){ if g++ -std=c++17 -Wall -Wextra -pedantic -o "build/$1" "src/$1/main.cpp" 2>"tests/actual/$1.build.txt" && [ ! -s "tests/actual/$1.build.txt" ]; then ok "BUILD-$1 compiles with no warnings"; else bad "BUILD-$1 (see tests/actual/$1.build.txt)"; fi; }
run(){ name=$1; bin=$2; input=$3; shift 3; "build/$bin" "$@" < "tests/inputs/$input" > "tests/actual/$name.out" 2>&1; echo "rc=$?" >> "tests/actual/$name.out"; }
build ca1; build ca2; build ca3
# ---- CA1 ----
run ca1 ca1 ca1.txt --seed 3
check "CA1-01 menu starts and exits cleanly"               ca1.out "Goodbye"
check "CA1-02 duplicate source ID rejected"                ca1.out "Duplicate source ID"
check "CA1-03 duplicate sample ID rejected"                ca1.out "Duplicate sample ID"
check "CA1-04 invalid calendar date rejected"              ca1.out "Invalid date"
check "CA1-05 out-of-range pH asked again"                 ca1.out "Enter a number from 0.0 to 14.0"
check "CA1-06 unknown source rejected"                     ca1.out "Source not found"
check "CA1-07 unknown sample reported"                     ca1.out "Sample not found"
check "CA1-08 reading above limit flagged"                 ca1.out "REQUIRES ATTENTION"
check "CA1-09 simulated data is labelled"                  ca1.out "SIMULATED DATA"
check "CA1-10 static counter reported"                     ca1.out "static counter): 3"
check "CA1-11 recursion shows location path"               ca1.out "Community > North Ward > Lake Area"
# ---- CA2 (two runs: the second run must see the data of the first) ----
run ca2_s1 ca2 ca2_s1.txt --seed 5 --data tests/tmp/ca2
run ca2_s2 ca2 ca2_s2.txt --seed 5 --data tests/tmp/ca2
check "CA2-01 first run starts with no data"               ca2_s1.out "Loaded 0 source(s) and 0 sample(s)"
[ "$(stat -c %s tests/tmp/ca2/samples.dat)" = "112" ] && ok "CA2-02 samples.dat = 2 records x 56 bytes" || bad "CA2-02 samples.dat size"
[ "$(stat -c %s tests/tmp/ca2/sources.dat)" = "44" ] && ok "CA2-03 sources.dat = 1 record x 44 bytes" || bad "CA2-03 sources.dat size"
check "CA2-04 seekp update overwrites record #0"           ca2_s1.out "Record #0 overwritten"
check "CA2-05 seekg search finds record #0"                ca2_s1.out "Found at record #0"
check "CA2-06 missing record reported"                     ca2_s1.out "Not found in file"
check "CA2-07 save-all message"                            ca2_s1.out "Saved 2 sample(s)"
[ -s tests/tmp/ca2/report.txt ] && ok "CA2-08 text report file created" || bad "CA2-08 report.txt missing"
grep -q "sample 1001 updated" tests/tmp/ca2/log.txt && ok "CA2-09 log.txt appended (ios::app)" || bad "CA2-09 log.txt"
check "CA2-10 exit message"                                ca2_s1.out "Thank you for using the system"
check "CA2-11 data survives restart (2 samples)"           ca2_s2.out "Loaded 1 source(s) and 2 sample(s)"
check "CA2-12 updated values persisted after restart"      ca2_s2.out "pH  6.0 | Turb   8.0 | Hard    350"
check "CA2-13 update can be cancelled"                     ca2_s2.out "Update cancelled"
check "CA2-14 summary shows live-object counter"           ca2_s2.out "objects alive"
# ---- CA2 invalid-input session (bad menu input, IDs, names, types, dates, readings, duplicates, missing records) ----
run ca2_s3 ca2 ca2_s3.txt --seed 5 --data tests/tmp/s3
check "CA2-15 bad menu input (abc, 99, 0) asked again"       ca2_s3.out "Invalid. Enter a whole number from 1 to 14."
check "CA2-16 new sample before any source is refused"       ca2_s3.out "Register a source first."
check "CA2-17 source ID 0, 1000 and letters rejected"        ca2_s3.out "Invalid. Enter a whole number from 1 to 999."
check "CA2-18 empty source name rejected"                    ca2_s3.out "Text cannot be empty."
check "CA2-19 source type 9 rejected"                        ca2_s3.out "Invalid. Enter a whole number from 1 to 5."
check "CA2-20 location number 9 rejected"                    ca2_s3.out "Invalid. Enter a whole number from 0 to 5."
check "CA2-21 duplicate source ID rejected"                  ca2_s3.out "Duplicate source ID. Not saved."
check "CA2-22 sample ID 0 and 100000 rejected"               ca2_s3.out "Invalid. Enter a whole number from 1 to 99999."
check "CA2-23 unknown source ID rejected"                    ca2_s3.out "Source not found."
[ "$(grep -c 'Invalid date' tests/actual/ca2_s3.out)" = "4" ] && ok "CA2-24 four bad dates rejected (02-30, month 13, letters, wrong format)" || bad "CA2-24 bad dates"
check "CA2-25 pH -1, 15 and letters rejected"                ca2_s3.out "Invalid. Enter a number from 0"
check "CA2-26 turbidity -5 and 1001 rejected"                ca2_s3.out "Invalid. Enter a number from 0 to 1000"
check "CA2-27 hardness 2001 rejected"                        ca2_s3.out "Invalid. Enter a number from 0 to 2000"
check "CA2-28 duplicate sample ID rejected"                  ca2_s3.out "Duplicate sample ID. Not saved."
check "CA2-29 search in file: bad ID and missing record"     ca2_s3.out "Not found in file."
check "CA2-30 update of an unknown sample refused"           ca2_s3.out "Sample not found."
check "CA2-31 update cancelled when answer is n"             ca2_s3.out "Update cancelled."
[ "$(stat -c %s tests/tmp/s3/samples.dat)" = "56" ] && ok "CA2-32 after all bad input only 1 valid sample is stored (56 bytes)" || bad "CA2-32 samples.dat size"
# ---- CA2 boundary session ----
run ca2_s4 ca2 ca2_s4.txt --seed 5 --data tests/tmp/s4
check "CA2-33 source limit: 11th source refused"             ca2_s4.out "Source limit reached."
[ "$(stat -c %s tests/tmp/s4/sources.dat)" = "440" ] && ok "CA2-34 exactly 10 sources stored (440 bytes)" || bad "CA2-34 sources.dat size"
check "CA2-35 lower bounds accepted (pH 0, turbidity 0, hardness 0)" ca2_s4.out "pH        0.00"
check "CA2-36 upper bounds accepted (pH 14, turbidity 1000, hardness 2000)" ca2_s4.out "Turbidity 1000.00"
check "CA2-37 sample ID 100000 rejected, 99998 accepted"     ca2_s4.out "Sample 99998 collected"
check "CA2-38 dates 1999-12-31 and 2101-01-01 rejected, 2024-02-29 accepted" ca2_s4.out "Sample 99998 collected 2024-02-29"
check "CA2-39 pH 14.1 rejected, 13.99 accepted"              ca2_s4.out "pH        13.99"
check "CA2-40 readings exactly on the limits are not flagged" ca2_s4.out "pH        6.50  (example range 6.50-8.50) -> within example limit"
check "CA2-41 readings just over the limits are flagged"     ca2_s4.out "pH        8.51  (example range 6.50-8.50) -> REQUIRES ATTENTION"
[ "$(stat -c %s tests/tmp/s4/samples.dat)" = "280" ] && ok "CA2-42 5 boundary samples stored (280 bytes)" || bad "CA2-42 samples.dat size"
# ================= CA3 =================
# ---- sessions 1 and 2: normal use, polymorphism, operators, queue, update, delete, restart ----
run ca3_s1 ca3 ca3_s1.txt --seed 5 --data tests/tmp/ca3
run ca3_s2 ca3 ca3_s2.txt --seed 5 --data tests/tmp/ca3
check "CA3-01 source registered and saved"                    ca3_s1.out "Source registered and saved."
check "CA3-02 two samples collected into the pending queue"   ca3_s1.out "Queued. Pending samples: 2"
check "CA3-03 duplicate ID inside the queue rejected"         ca3_s1.out "Duplicate sample ID. Not queued."
check "CA3-04 queue is first in, first out (1002 first)"      ca3_s1.out "Testing sample 1002."
check "CA3-05 then sample 1003 is processed"                  ca3_s1.out "Testing sample 1003."
check "CA3-06 polymorphic tests: one parameter flagged"       ca3_s1.out "Parameter results: 1 of 3 flagged."
check "CA3-07 overall indicator is not a certificate"         ca3_s1.out "NOT a safety certificate"
check "CA3-08 operator == (compare two samples)"              ca3_s1.out "Same sample? no"
check "CA3-09 class-to-double conversion gives the scores"    ca3_s1.out "Scores (example indicator): 100.0 and 69.5"
check "CA3-10 unary operator ! flags a sample"                ca3_s1.out "Second sample is flagged (unary operator !)."
[ "$(grep -c 'Invalid. Enter exactly three numbers' tests/actual/ca3_s1.out)" = "3" ] && ok "CA3-11 update: 3 bad reading lines rejected by operator >>" || bad "CA3-11 bad reading lines"
check "CA3-12 update overwrites record #0 with seekp"         ca3_s1.out "Record #0 overwritten in file."
check "CA3-13 delete cancelled when the word is not YES"      ca3_s1.out "Delete cancelled."
check "CA3-14 delete confirmed with YES"                      ca3_s1.out "Deleted and file rewritten."
[ "$(stat -c %s tests/tmp/ca3/samples.dat)" = "112" ] && ok "CA3-15 samples.dat holds the 2 remaining samples (112 bytes)" || bad "CA3-15 samples.dat size"
check "CA3-16 static counter counts the 3 samples created"    ca3_s1.out "static counter): 3"
check "CA3-17 exit message"                                   ca3_s1.out "Thank you for using the system"
check "CA3-18 data survives restart"                          ca3_s2.out "Loaded 1 source(s) and 2 sample(s)"
check "CA3-19 updated readings persisted"                     ca3_s2.out "pH  7.1 | Turb   2.5 | Hard    150"
check "CA3-20 deleted sample is gone from the file"           ca3_s2.out "Not found in file."
check "CA3-21 pending queue is not saved (empty after restart)" ca3_s2.out "No pending samples."
# ---- session 3: invalid input ----
run ca3_s3 ca3 ca3_s3.txt --seed 5 --data tests/tmp/ca3_s3
check "CA3-22 bad menu choices (abc, 99, 0)"                  ca3_s3.out "Invalid. Enter a whole number from 1 to 18."
check "CA3-23 collect sample before any source"               ca3_s3.out "Register a source first."
check "CA3-24 process an empty queue"                         ca3_s3.out "No pending samples."
check "CA3-25 delete an unknown sample"                       ca3_s3.out "Sample not found."
check "CA3-26 compare with an unknown sample"                 ca3_s3.out "One of the samples was not found."
check "CA3-27 queue ID 0 and 100000 rejected"                 ca3_s3.out "Invalid. Enter a whole number from 1 to 99999."
check "CA3-28 queue with unknown source"                      ca3_s3.out "Source not found."
check "CA3-29 bad date in the queue"                          ca3_s3.out "Invalid date"
[ "$(grep -c 'Duplicate sample ID. Not queued.' tests/actual/ca3_s3.out)" = "2" ] && ok "CA3-30 duplicate in queue and duplicate of stored sample rejected" || bad "CA3-30 duplicates"
check "CA3-31 bad process mode 3"                             ca3_s3.out "Invalid. Enter a whole number from 1 to 2."
check "CA3-32 bad readings while processing a pending sample" ca3_s3.out "Invalid. Enter a number from 0 to 1000"
check "CA3-33 update of an unknown sample"                    ca3_s3.out "Sample not found."
check "CA3-34 update cancelled with n"                        ca3_s3.out "Update cancelled."
[ "$(grep -c 'Invalid. Enter exactly three numbers' tests/actual/ca3_s3.out)" = "5" ] && ok "CA3-35 five bad reading lines rejected (letters, range, 2 numbers, 4 numbers, negative)" || bad "CA3-35 reading lines"
check "CA3-36 compare a sample with itself"                   ca3_s3.out "Same sample? yes"
[ "$(grep -c 'Delete cancelled.' tests/actual/ca3_s3.out)" = "3" ] && ok "CA3-37 delete only works with exactly YES (no, yes, 'YES ' refused)" || bad "CA3-37 delete confirmation"
[ "$(stat -c %s tests/tmp/ca3_s3/samples.dat)" = "0" ] && ok "CA3-38 samples.dat empty after the only sample was deleted" || bad "CA3-38 samples.dat"
# ---- session 4: boundary values ----
run ca3_s4 ca3 ca3_s4.txt --seed 5 --data tests/tmp/ca3_s4
check "CA3-39 pH 6.5 (lower limit) is not flagged"            ca3_s4.out "pH            6.50  (example range 6.5-8.5) -> within example limit"
check "CA3-40 pH 6.49 is flagged"                             ca3_s4.out "pH            6.49  (example range 6.5-8.5) -> REQUIRES ATTENTION"
check "CA3-41 pH 8.5 (upper limit) is not flagged"            ca3_s4.out "pH            8.50  (example range 6.5-8.5) -> within example limit"
check "CA3-42 pH 8.51 is flagged"                             ca3_s4.out "pH            8.51  (example range 6.5-8.5) -> REQUIRES ATTENTION"
check "CA3-43 turbidity 5.01 is flagged (5.0 is not)"         ca3_s4.out "Turbidity     5.01  (example max 5.0 NTU) -> REQUIRES ATTENTION"
check "CA3-44 hardness 300.01 is flagged (300 is not)"        ca3_s4.out "Hardness    300.01  (example max 300 mg/L) -> REQUIRES ATTENTION"
check "CA3-45 highest values accepted (turbidity 1000, hardness 2000)" ca3_s4.out "Hardness   2000.00"
check "CA3-46 lowest values accepted (pH 0)"                  ca3_s4.out "pH            0.00"
[ "$(grep -c 'Invalid. Enter exactly three numbers' tests/actual/ca3_s4.out)" = "4" ] && ok "CA3-47 just-out-of-range lines rejected (14.01, -0.01, 1000.01, 2000.01)" || bad "CA3-47 range lines"
check "CA3-48 pending queue limit is 20"                      ca3_s4.out "Pending queue is full."
check "CA3-49 queue order: first sample 101, third 103"       ca3_s4.out "Testing sample 103."
[ "$(grep -c 'Deleted and file rewritten.' tests/actual/ca3_s4.out)" = "4" ] && ok "CA3-50 delete first, last, middle and only sample all work" || bad "CA3-50 deletes"
check "CA3-51 list is empty after the last delete"            ca3_s4.out "None yet."
[ "$(stat -c %s tests/tmp/ca3_s4/samples.dat)" = "0" ] && ok "CA3-52 samples.dat is 0 bytes at the end" || bad "CA3-52 samples.dat"
for f in ca1 ca2_s1 ca2_s2 ca2_s3 ca2_s4 ca3_s1 ca3_s2 ca3_s3 ca3_s4; do
  if [ $UPDATE = 1 ]; then cp "tests/actual/$f.out" "tests/expected/$f.out"; continue; fi
  if diff -q "tests/actual/$f.out" "tests/expected/$f.out" >/dev/null 2>&1; then ok "EXPECTED-$f identical to saved output"; else bad "EXPECTED-$f differs from tests/expected/$f.out"; fi
done
echo; echo "Result: $PASS passed, $FAIL failed"; [ $FAIL = 0 ]
