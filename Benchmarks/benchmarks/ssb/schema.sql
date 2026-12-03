-- SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0
-- Star Schema Benchmark (O'Neil et al., revision 3) as written by ssb-dbgen.  The date dimension is
-- called dwdate because DATE is a reserved word.  Keys and dates are integers (YYYYMMDD).

CREATE TABLE lineorder (
  lo_orderkey BIGINT,
  lo_linenumber INTEGER,
  lo_custkey INTEGER,
  lo_partkey INTEGER,
  lo_suppkey INTEGER,
  lo_orderdate INTEGER,
  lo_orderpriority TEXT ENCODING DICT(32),
  lo_shippriority INTEGER,
  lo_quantity INTEGER,
  lo_extendedprice INTEGER,
  lo_ordtotalprice INTEGER,
  lo_discount INTEGER,
  lo_revenue INTEGER,
  lo_supplycost INTEGER,
  lo_tax INTEGER,
  lo_commitdate INTEGER,
  lo_shipmode TEXT ENCODING DICT(32)
);

CREATE TABLE customer (
  c_custkey INTEGER,
  c_name TEXT ENCODING DICT(32),
  c_address TEXT ENCODING DICT(32),
  c_city TEXT ENCODING DICT(32),
  c_nation TEXT ENCODING DICT(32),
  c_region TEXT ENCODING DICT(32),
  c_phone TEXT ENCODING DICT(32),
  c_mktsegment TEXT ENCODING DICT(32)
);

CREATE TABLE supplier (
  s_suppkey INTEGER,
  s_name TEXT ENCODING DICT(32),
  s_address TEXT ENCODING DICT(32),
  s_city TEXT ENCODING DICT(32),
  s_nation TEXT ENCODING DICT(32),
  s_region TEXT ENCODING DICT(32),
  s_phone TEXT ENCODING DICT(32)
);

CREATE TABLE part (
  p_partkey INTEGER,
  p_name TEXT ENCODING DICT(32),
  p_mfgr TEXT ENCODING DICT(32),
  p_category TEXT ENCODING DICT(32),
  p_brand1 TEXT ENCODING DICT(32),
  p_color TEXT ENCODING DICT(32),
  p_type TEXT ENCODING DICT(32),
  p_size INTEGER,
  p_container TEXT ENCODING DICT(32)
);

CREATE TABLE dwdate (
  d_datekey INTEGER,
  d_date TEXT ENCODING DICT(32),
  d_dayofweek TEXT ENCODING DICT(32),
  d_month TEXT ENCODING DICT(32),
  d_year INTEGER,
  d_yearmonthnum INTEGER,
  d_yearmonth TEXT ENCODING DICT(32),
  d_daynuminweek INTEGER,
  d_daynuminmonth INTEGER,
  d_daynuminyear INTEGER,
  d_monthnuminyear INTEGER,
  d_weeknuminyear INTEGER,
  d_sellingseason TEXT ENCODING DICT(32),
  d_lastdayinweekfl INTEGER,
  d_lastdayinmonthfl INTEGER,
  d_holidayfl INTEGER,
  d_weekdayfl INTEGER
);
