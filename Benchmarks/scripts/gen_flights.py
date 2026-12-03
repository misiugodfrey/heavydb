#!/usr/bin/env python3
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
"""Convert the 2008 flights CSV (flights_2008_7M.csv, ~7M rows) to Parquet, and optionally
produce reference results with DuckDB.

  gen_flights.py <flights_2008_7M.csv> <output-dir> [--expected <dir>]

Writes <output-dir>/flights/flights.parquet with the column names and types of
benchmarks/flights/schema.sql (the CSV header's year/month/... become flight_year/flight_month/...).
'NA' and empty fields become NULL, and so does the registry's 'None' in plane_year and plane_issue_date.  With --expected it runs the benchmark's queries in DuckDB and
writes <dir>/<query>.parquet for `run_benchmark.py --expected`.

The CSV is in the flights_2008_7M.tar.gz archive from the old HeavyDB benchmark data.
Needs `pip install duckdb`.
"""

import argparse
import re
import sys
from pathlib import Path

import duckdb

BENCH = Path(__file__).resolve().parents[1] / "benchmarks" / "flights"
AS_TEXT = ("plane_year", "plane_issue_date")
_DUCK = {"SMALLINT": "SMALLINT", "REAL": "FLOAT", "DATE": "DATE", "TIMESTAMP(0)": "TIMESTAMP"}


def schema_columns():
    """[(name, duckdb type)] from schema.sql, so the two cannot drift apart."""
    cols = []
    for line in (BENCH / "schema.sql").read_text().splitlines():
        m = re.match(r"\s+(\w+) (SMALLINT|REAL|DATE|TIMESTAMP\(0\)|TEXT)(?=[ ,]|$)", line)
        if m:
            cols.append((m.group(1), _DUCK.get(m.group(2), "VARCHAR")))
    return cols


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("csv")
    p.add_argument("output_dir")
    p.add_argument("--expected", metavar="DIR")
    p.add_argument("--memory-limit")
    p.add_argument("--threads", type=int)
    a = p.parse_args()
    out = Path(a.output_dir)
    if out.exists():
        sys.exit("refusing to overwrite existing %s" % out)
    cols = schema_columns()
    con = duckdb.connect()
    if a.memory_limit:
        con.execute("SET memory_limit=?", [a.memory_limit])
    if a.threads:
        con.execute("SET threads=?", [a.threads])
    # 'None' marks missing registry data in these two columns: read them as text, then cast ('None' -> NULL)
    types = ", ".join("'%s': '%s'" % (n, "VARCHAR" if n in AS_TEXT else t) for n, t in cols)
    # the CSV header uses other names; columns are matched by position, so rename via names=
    names = "[%s]" % ", ".join("'%s'" % c[0] for c in cols)
    con.execute("""CREATE TABLE flights AS SELECT * REPLACE (TRY_CAST(plane_year AS SMALLINT) AS plane_year,
                   TRY_STRPTIME(plane_issue_date, '%%m/%%d/%%Y')::DATE AS plane_issue_date) FROM read_csv(?, header=true, skip=0, names=%s,
                   types={%s}, nullstr=['NA',''])""" % (names, types), [a.csv])
    (out / "flights").mkdir(parents=True)
    con.execute("COPY flights TO '%s' (FORMAT PARQUET)" % (out / "flights" / "flights.parquet"))
    print("flights: %d rows" % con.execute("SELECT count(*) FROM flights").fetchone()[0])

    if a.expected:
        exp = Path(a.expected)
        exp.mkdir(parents=True, exist_ok=True)
        for f in sorted((BENCH / "queries").glob("*.sql")):
            try:
                con.execute("COPY (%s) TO '%s' (FORMAT PARQUET)" % (f.read_text().strip().rstrip(";"),
                                                                    exp / (f.stem + ".parquet")))
            except duckdb.Error as e:
                print("%s: DuckDB failed: %s" % (f.stem, str(e).splitlines()[0]), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
