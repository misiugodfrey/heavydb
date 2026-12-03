#!/usr/bin/env python3
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
"""Generate a TPC-DS dataset (and optionally reference results) with DuckDB's tpcds extension.

  gen_tpcds.py <scale-factor> <output-dir> [--expected <dir>]

Writes <output-dir>/<table>/<table>.parquet for the 24 tables plus metadata.json (the layout
`run_benchmark.py run tpcds --data <output-dir>` expects). With --expected it also runs the
benchmark's queries in DuckDB and writes <dir>/qNN.parquet, for `run_benchmark.py --expected`.

Needs `pip install duckdb` and network access once (to install the tpcds extension).
Large scale factors need a lot of memory: pass --memory-limit and --threads if needed.
"""

import argparse
import json
import re
import sys
from pathlib import Path

import duckdb

QUERIES = Path(__file__).resolve().parents[1] / "benchmarks" / "tpcds" / "queries"


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("scale_factor", type=float)
    p.add_argument("output_dir")
    p.add_argument("--expected", metavar="DIR", help="also write DuckDB's results for the queries here")
    p.add_argument("--memory-limit", help="DuckDB memory limit, e.g. 32GB")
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
    con.execute("INSTALL tpcds; LOAD tpcds;")
    con.execute("CALL dsdgen(sf=%r)" % a.scale_factor)
    tables = [r[0] for r in con.execute(
        "SELECT table_name FROM information_schema.tables WHERE table_schema='main' ORDER BY 1"
    ).fetchall()]
    for t in tables:
        (out / t).mkdir(parents=True)
        con.execute("COPY %s TO '%s' (FORMAT PARQUET)" % (t, out / t / (t + ".parquet")))
        print("%-24s %12d rows" % (t, con.execute("SELECT count(*) FROM %s" % t).fetchone()[0]))
    sf = int(a.scale_factor) if a.scale_factor == int(a.scale_factor) else a.scale_factor
    (out / "metadata.json").write_text(json.dumps({"scale_factor": sf}))

    if a.expected:
        exp = Path(a.expected)
        exp.mkdir(parents=True, exist_ok=True)
        for f in sorted(QUERIES.glob("q*.sql")):
            name = re.sub(r"\.sql$", "", f.name)
            try:
                con.execute("COPY (%s) TO '%s' (FORMAT PARQUET)" % (f.read_text().strip().rstrip(";"),
                                                                    exp / (name + ".parquet")))
            except duckdb.Error as e:
                print("%s: DuckDB failed: %s" % (name, str(e).splitlines()[0]), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
