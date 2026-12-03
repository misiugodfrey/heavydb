#!/usr/bin/env python3
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
"""Convert NYC taxi trip CSV files (h1_2013.txt.gz, ...) to Parquet, and optionally produce
reference results with DuckDB.

  gen_taxis.py <output-dir> <trips.csv[.gz]>... [--rows N] [--expected <dir>]

Writes one <output-dir>/taxis/<input-name>.parquet per input file, with the column names and
types of benchmarks/taxis/schema.sql.  The geometry columns pickup_point/dropoff_point are not
kept.  Empty fields become NULL.  --rows N keeps only the first N rows of each input (for trying
the benchmark on a sample).  With --expected it runs the benchmark's queries over the Parquet
output in DuckDB and writes <dir>/<query>.parquet; queries that are not deterministic
(mq05, mq06: row-id and random sampling) are skipped; the benchmark lists them under
[verify_xfail].

The full 2009-2015 data is about 2 billion rows (14 half-year files, ~200 GB gzipped, several
hundred GB as Parquet): convert as many files as the target machine can hold.
Needs `pip install duckdb`.
"""

import argparse
import re
import sys
from pathlib import Path

import duckdb

BENCH = Path(__file__).resolve().parents[1] / "benchmarks" / "taxis"
NONDETERMINISTIC = {"mq05", "mq06"}
DROP = {"pickup_point", "dropoff_point"}
_DUCK = {"SMALLINT": "SMALLINT", "INTEGER": "INTEGER", "DOUBLE": "DOUBLE", "TIMESTAMP": "TIMESTAMP",
         "DECIMAL(14,2)": "DECIMAL(14,2)", "TEXT": "VARCHAR"}


def csv_columns():
    """[(name, duckdb type)] of the CSV, in file order: schema.sql plus the dropped columns."""
    cols = []
    for line in (BENCH / "schema.sql").read_text().splitlines():
        m = re.match(r"\s+(\w+) (SMALLINT|INTEGER|DOUBLE|TIMESTAMP|DECIMAL\(14,2\)|TEXT)(?=[ ,]|$)", line)
        if m:
            cols.append((m.group(1), _DUCK[m.group(2)]))
    names = [c[0] for c in cols]
    # the two geometry columns sit before pickup_building in the CSV
    i = names.index("pickup_building")
    return cols[:i] + [(n, "VARCHAR") for n in sorted(DROP, key=lambda n: n != "pickup_point")] + cols[i:]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("output_dir")
    p.add_argument("inputs", nargs="+")
    p.add_argument("--rows", type=int, help="keep only the first N rows of each input")
    p.add_argument("--expected", metavar="DIR")
    p.add_argument("--memory-limit")
    p.add_argument("--threads", type=int)
    a = p.parse_args()
    out = Path(a.output_dir)
    if out.exists():
        sys.exit("refusing to overwrite existing %s" % out)
    con = duckdb.connect()
    if a.memory_limit:
        con.execute("SET memory_limit=?", [a.memory_limit])
    if a.threads:
        con.execute("SET threads=?", [a.threads])
    cols = csv_columns()
    names = "[%s]" % ", ".join("'%s'" % c[0] for c in cols)
    types = ", ".join("'%s': '%s'" % c for c in cols)
    keep = ", ".join(c[0] for c in cols if c[0] not in DROP)
    limit = " LIMIT %d" % a.rows if a.rows else ""
    (out / "taxis").mkdir(parents=True)
    total = 0
    for src in a.inputs:
        name = re.sub(r"\.(txt|csv)(\.gz)?$", "", Path(src).name)
        dst = out / "taxis" / (name + ".parquet")
        con.execute("""COPY (SELECT %s FROM read_csv(?, header=true, names=%s, types={%s},
                       nullstr='')%s) TO '%s' (FORMAT PARQUET)""" % (keep, names, types, limit, dst), [src])
        n = con.execute("SELECT count(*) FROM '%s'" % dst).fetchone()[0]
        total += n
        print("%-24s %14d rows" % (dst.name, n), flush=True)
    print("total %d rows" % total)

    if a.expected:
        exp = Path(a.expected)
        exp.mkdir(parents=True, exist_ok=True)
        con.execute("CREATE VIEW taxis AS SELECT * FROM read_parquet('%s/taxis/*.parquet')" % out)
        for f in sorted((BENCH / "queries").glob("*.sql")):
            if f.stem in NONDETERMINISTIC:
                continue
            try:
                con.execute("COPY (%s) TO '%s' (FORMAT PARQUET)" % (f.read_text().strip().rstrip(";"),
                                                                    exp / (f.stem + ".parquet")))
            except duckdb.Error as e:
                print("%s: DuckDB failed: %s" % (f.stem, str(e).splitlines()[0]), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
