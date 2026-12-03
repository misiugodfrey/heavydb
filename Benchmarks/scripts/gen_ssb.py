#!/usr/bin/env python3
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
"""Generate a Star Schema Benchmark dataset with ssb-dbgen, converted to Parquet with DuckDB.

  gen_ssb.py <scale-factor> <output-dir> --dbgen <path-to-dbgen> [--expected <dir>]

Needs a built ssb-dbgen (https://github.com/eyalroz/ssb-dbgen):

  cmake -S ssb-dbgen -B ssb-dbgen/build -DEOL_HANDLING=ON && cmake --build ssb-dbgen/build

(EOL_HANDLING=ON drops the trailing '|'; leave YMD_DASH_DATE off so dates are YYYYMMDD integers.)
The build copies dists.dss next to the dbgen binary, where this script looks for it (--dists
overrides).  Writes <output-dir>/<table>/<table>.parquet for lineorder, customer, supplier, part
and dwdate (the date dimension), plus metadata.json.  With --expected it also runs the
benchmark's queries in DuckDB and writes <dir>/qNN.parquet for `run_benchmark.py --expected`.
Scale factor 1 is 6M lineorder rows; the .tbl files are written to a temporary directory
(--tmp-dir) and removed afterwards.  Needs `pip install duckdb`.
"""

import argparse
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import duckdb

BENCH = Path(__file__).resolve().parents[1] / "benchmarks" / "ssb"
# dbgen -T letter, .tbl name, table name
TABLES = [("c", "customer", "customer"), ("p", "part", "part"), ("s", "supplier", "supplier"),
          ("d", "date", "dwdate"), ("l", "lineorder", "lineorder")]
_DUCK = {"BIGINT": "BIGINT", "INTEGER": "INTEGER", "TEXT": "VARCHAR"}


def schema_columns():
    """{table: [(column, duckdb type)]} from schema.sql."""
    tables, cur = {}, None
    for line in (BENCH / "schema.sql").read_text().splitlines():
        m = re.match(r"CREATE TABLE (\w+)", line)
        if m:
            cur = tables.setdefault(m.group(1), [])
            continue
        m = re.match(r"\s+(\w+) (BIGINT|INTEGER|TEXT)\b", line)
        if m and cur is not None:
            cur.append((m.group(1), _DUCK[m.group(2)]))
    return tables


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("scale_factor", type=float)
    p.add_argument("output_dir")
    p.add_argument("--dbgen", required=True, help="path to the built dbgen binary")
    p.add_argument("--dists", help="dists.dss (default: next to the dbgen binary)")
    p.add_argument("--tmp-dir", help="where the .tbl files go (default: a temporary directory)")
    p.add_argument("--expected", metavar="DIR")
    p.add_argument("--memory-limit")
    p.add_argument("--threads", type=int)
    a = p.parse_args()
    out = Path(a.output_dir)
    if out.exists():
        sys.exit("refusing to overwrite existing %s" % out)
    dbgen = Path(a.dbgen).resolve()
    dists = Path(a.dists).resolve() if a.dists else dbgen.parent / "dists.dss"
    if not dbgen.is_file() or not dists.is_file():
        sys.exit("need the dbgen binary (%s) and dists.dss (%s)" % (dbgen, dists))
    sf = int(a.scale_factor) if a.scale_factor == int(a.scale_factor) else a.scale_factor

    con = duckdb.connect()
    if a.memory_limit:
        con.execute("SET memory_limit=?", [a.memory_limit])
    if a.threads:
        con.execute("SET threads=?", [a.threads])
    cols = schema_columns()
    tmp = Path(tempfile.mkdtemp(prefix="ssb-tbl-", dir=a.tmp_dir))
    try:
        for letter, tbl, table in TABLES:
            subprocess.run([str(dbgen), "-q", "-b", str(dists), "-s", str(sf), "-T", letter],
                           cwd=tmp, check=True)
            types = ", ".join("'%s': '%s'" % c for c in cols[table])
            names = "[%s]" % ", ".join("'%s'" % c[0] for c in cols[table])
            (out / table).mkdir(parents=True, exist_ok=True)
            con.execute("""COPY (SELECT * FROM read_csv(?, delim='|', header=false, names=%s,
                           types={%s})) TO '%s' (FORMAT PARQUET)""" % (
                names, types, out / table / (table + ".parquet")), [str(tmp / (tbl + ".tbl"))])
            con.execute("CREATE VIEW %s AS SELECT * FROM '%s'" % (table, out / table / (table + ".parquet")))
            (tmp / (tbl + ".tbl")).unlink()
            print("%-10s %12d rows" % (table, con.execute("SELECT count(*) FROM %s" % table).fetchone()[0]),
                  flush=True)
        (out / "metadata.json").write_text(json.dumps({"scale_factor": sf}))

        if a.expected:
            exp = Path(a.expected)
            exp.mkdir(parents=True, exist_ok=True)
            for f in sorted((BENCH / "queries").glob("q*.sql")):
                try:
                    con.execute("COPY (%s) TO '%s' (FORMAT PARQUET)" % (
                        f.read_text().strip().rstrip(";"), exp / (f.stem + ".parquet")))
                except duckdb.Error as e:
                    print("%s: DuckDB failed: %s" % (f.stem, str(e).splitlines()[0]), file=sys.stderr)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
