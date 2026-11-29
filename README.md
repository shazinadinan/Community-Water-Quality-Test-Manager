# Community Water Quality Test Manager

**Course:** Object Oriented Programming using C++ (CAP455) — Minor Project
**Student:** Shazin Adinan K P (Reg. No. 12625822, Roll No. 55)
**Faculty:** Mr. Adarsh Kumar Singh
**Repository:** https://github.com/shazinadinan/Community-Water-Quality-Test-Manager.git

## Problem Statement

Community water sources (wells, borewells, lakes, rivers, tanks) are usually tested and recorded on paper. This leads to repeated sample numbers, inconsistent dates, mistyped readings (e.g. pH 78 instead of 7.8) and no quick way to compare readings with reference limits.

This project is a menu-driven C++ console application that registers water sources and samples, validates every input, compares pH, turbidity and hardness with configurable example limits, flags readings that need attention and prints a summary report. From CA-2 the records are saved in files, so they survive a restart. From CA-3 the checks are reusable test classes (inheritance and polymorphism).

> **Disclaimer:** This is an educational simulation. The limits are example values and are **not** official standards. The program never issues a drinking-water certificate.

## Progress

| Increment | Folder | Units | Status |
|---|---|---|---|
| CA-1 | `src/ca1` | I–II | done |
| CA-2 | `src/ca2` | III | done |
| CA-3 | `src/ca3` | IV–V | **done (current)** |
| CA-4 | `src/ca4` | VI | planned |

## Current Status — CA-3 (Increment 3): inheritance, polymorphism and safe delete

Implemented in `src/ca3/main.cpp` (everything from CA-1 and CA-2 is kept):

- **Inheritance and polymorphism:** abstract base class `WaterTest` (pure virtual `evaluate()`, virtual destructor) with `ChemicalTest` / `PhysicalTest` and the concrete tests `PHTest`, `HardnessTest`, `TurbidityTest`. `WaterSample::evaluate()` runs the tests through `WaterTest*` pointers (late binding); each parameter result is shown separately from the overall indicator, which is **not** a safety certificate
- **Operator overloading and conversion** for `WaterSample`: `==`, `<`, `!`, `<<`, `>>` and `operator double()` (compare samples in menu 17; `>>` reads and checks new readings in menu 12)
- **Dynamic memory:** `new` / `delete` for the test objects and a linked **pending queue** (`SampleNode`, `PendingQueue`, `new (nothrow)`, destructor frees all nodes) — menu 14 collects a sample, menu 15 tests the oldest waiting sample
- **Safe delete** (menu 16): only the exact word `YES` deletes; the file is rewritten
- **Safer update** (menu 12): works on a copy (copy constructor), writes the record with `seekp` first and changes memory afterwards
- Data survives a restart (CA-2 files); the pending queue is kept in memory only

### C++ concepts covered
CA-1 (Units I and II): classes and objects, enumerations, structures, static members, inline / non-inline functions, friend function and friend class, function overloading, references, pointers, `this`, call by value / address / reference, recursion, arrays, multidimensional arrays, arrays of objects, strings, `switch-case`, `rand()`.
CA-3 (Units IV and V): base and derived classes (single, multilevel, hierarchical, public inheritance), overriding, abstract classes, pure virtual and virtual functions, virtual destructor, run-time polymorphism and late binding, operator overloading (unary and binary, `<<`, `>>`), class-to-basic type conversion, `new` / `delete`, `new (nothrow)`, self-referential class, pointers as class members, deleted copy constructor.
CA-2 (Unit III): default / parameterized / copy constructors, constructors with default arguments, initializer lists, destructor, `ifstream` / `ofstream` / `fstream`, file modes (`ios::app`, `ios::trunc`, `ios::in | ios::out`, `ios::binary`), `read` / `write` / `seekg` / `seekp` / `tellg` / `flush`, sequential and random access, binary and text files, structures and classes with files.

CA-4 will add exceptions, templates and the STL (vector, list, algorithms), search/filter, backup, CSV export and undo.

## Project Structure

```
CPP_PROJECT/
├── README.md
├── .gitignore
├── src/
│   ├── ca1/main.cpp            # CA-1 source (in-memory)
│   ├── ca2/main.cpp            # CA-2 source (constructors + files)
│   └── ca3/main.cpp            # CA-3 source (inheritance, polymorphism, queue, delete)
├── tests/
│   ├── run_tests.sh            # original runner: CA-1 and CA-2 (30 checks)
│   ├── run_tests_ca3.sh        # CA-1, CA-2 and CA-3 (117 checks)
│   ├── inputs/                 # scripted inputs: ca1.txt, ca2_s1/s2 (persistence), ca2_s3 / ca3_s3 (invalid input), ca2_s4 / ca3_s4 (boundary values), ca3_s1/s2 (CA-3 persistence and features)
│   └── expected/               # saved outputs of those runs
├── data/                       # starter data files; ca2/ and ca3/ hold the files created by the CA-2 and CA-3 test session 1
│   ├── ca2/                    # samples.dat, sources.dat, log.txt, report.txt (CA-2 evidence)
│   └── ca3/                    # samples.dat, sources.dat, log.txt, report.txt (CA-3 evidence)
└── docs/
    ├── diagrams/               # CA-1, CA-2 and CA-3 UML diagrams and flowcharts (+ source/ .dot files)
    └── docx/                   # CA-1 report; 55_CAP455_CA2_* and 55_CAP455_CA3_* (project report docx + pdf, viva notes pdf)
```

## Requirements

- **C++17 is required** (the code uses `<filesystem>`): g++ 9 or newer, or another compiler with C++17 support. Always compile with `-std=c++17`.
- Tested with g++ 13.3, no warnings with `-Wall -Wextra -pedantic`
- Runs on Windows, Linux and macOS (console application)

## Build and Run

```bash
g++ -std=c++17 -Wall -Wextra -pedantic -o ca3 src/ca3/main.cpp
./ca3 --data data            # keeps the files in the folder "data"
./ca3 --data data --seed 1   # repeatable rand() values
```

Options: `--data FOLDER` (default `data`, created if missing) and `--seed N`. Run CA-1 or CA-2 the same way with `src/ca1/main.cpp` or `src/ca2/main.cpp` (CA-1 keeps nothing on disk).

### CA-3 menu

| # | Option | # | Option |
|---|--------|---|--------|
| 1 | Register water source | 10 | Save all samples |
| 2 | List sources | 11 | Search in file (seekg) |
| 3 | New sample (manual) | 12 | Update sample (seekp, `>>`) |
| 4 | New sample (simulated) | 13 | Export text report |
| 5 | View all samples | 14 | Collect sample → pending queue |
| 6 | View one sample (findings) | 15 | Process pending sample |
| 7 | Summary report | 16 | Delete sample (type YES) |
| 8 | Edit example limits | 17 | Compare two samples |
| 9 | Location tree (recursion) | 18 | Exit |

### Files written (CA-2 and CA-3)

| File | Type | Content |
|---|---|---|
| `samples.dat` | binary | one 56-byte record per sample |
| `sources.dat` | binary | one 44-byte record per source |
| `log.txt` | text | one line per event (append mode) |
| `report.txt` | text | sample ID, source ID, status |

The program creates all four files itself. The folders `data/ca2/` and `data/ca3/` hold a copy of them as evidence: they were produced by `./ca2 --seed 5 --data data/ca2 < tests/inputs/ca2_s1.txt` and `./ca3 --seed 5 --data data/ca3 < tests/inputs/ca3_s1.txt` (2 samples, 1 source each), and the hex dumps in the CA-2 and CA-3 reports are exactly these `samples.dat` / `sources.dat` files.

### Default example limits

| Parameter | Limit |
|-----------|-------|
| pH | 6.5 – 8.5 |
| Turbidity | ≤ 5 NTU |
| Hardness | ≤ 300 mg/L |

## Testing

```bash
bash tests/run_tests_ca3.sh            # builds ca1, ca2 and ca3, runs 117 checks, compares with tests/expected/
bash tests/run_tests_ca3.sh --update   # regenerate the expected files (only after reviewing the output)
bash tests/run_tests.sh                # original CA-1 + CA-2 runner (30 checks), unchanged
```

The CA-2 tests use four scripted sessions (`ca2_s1`–`ca2_s4`) and the CA-3 tests use four more (`ca3_s1`–`ca3_s4`, same idea plus the queue, operators, polymorphic findings and safe delete): sessions 1 and 2 run the program twice on the same data folder (proves that data survives a restart, `seekg` search, `seekp` update), session 3 sends **invalid input** (bad menu choices, IDs, names, types, dates, readings, duplicates, missing records, cancelled update) and session 4 tests **boundary values** (lowest/highest IDs, dates, pH, turbidity, hardness, readings exactly on and just over the limits, the 10-source limit, leap day). The full test tables are in section 7 of the CA-2 and CA-3 reports. The expected files were recorded with `--seed 3` (CA-1) and `--seed 5` (CA-2 and CA-3) on g++/Linux; `rand()` gives different numbers on other systems, so simulated values may differ there (manual samples, findings and messages are identical).

## Use of AI tools (declaration)

An AI assistant (Claude, by Anthropic) was used while working on this project: it helped to plan the phases and produced the starting versions of the C++ code for CA-1, CA-2 and CA-3, the test script and test inputs, the UML diagrams and flowcharts, and the first drafts of the reports and viva notes. The student read, built, ran and changed the programs (for example the CA-1 menu), checked the results, kept the project in this Git repository, and is responsible for the submission. The same declaration is in the CA-2 report (section 12) and the CA-3 report (section 11).

## Author

Shazin Adinan K P — CA-1, CA-2 and CA-3, CAP455.
