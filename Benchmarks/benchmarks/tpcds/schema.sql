-- SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
-- SPDX-License-Identifier: Apache-2.0
-- TPC-DS schema as DuckDB's dsdgen writes it (24 tables).  Text columns are dictionary-encoded
-- so they can be grouped and joined on; INTEGER, DATE and DECIMAL columns keep the Parquet types.

CREATE TABLE call_center (
  cc_call_center_sk INTEGER,
  cc_call_center_id TEXT ENCODING DICT(32),
  cc_rec_start_date DATE,
  cc_rec_end_date DATE,
  cc_closed_date_sk INTEGER,
  cc_open_date_sk INTEGER,
  cc_name TEXT ENCODING DICT(32),
  cc_class TEXT ENCODING DICT(32),
  cc_employees INTEGER,
  cc_sq_ft INTEGER,
  cc_hours TEXT ENCODING DICT(32),
  cc_manager TEXT ENCODING DICT(32),
  cc_mkt_id INTEGER,
  cc_mkt_class TEXT ENCODING DICT(32),
  cc_mkt_desc TEXT ENCODING DICT(32),
  cc_market_manager TEXT ENCODING DICT(32),
  cc_division INTEGER,
  cc_division_name TEXT ENCODING DICT(32),
  cc_company INTEGER,
  cc_company_name TEXT ENCODING DICT(32),
  cc_street_number TEXT ENCODING DICT(32),
  cc_street_name TEXT ENCODING DICT(32),
  cc_street_type TEXT ENCODING DICT(32),
  cc_suite_number TEXT ENCODING DICT(32),
  cc_city TEXT ENCODING DICT(32),
  cc_county TEXT ENCODING DICT(32),
  cc_state TEXT ENCODING DICT(32),
  cc_zip TEXT ENCODING DICT(32),
  cc_country TEXT ENCODING DICT(32),
  cc_gmt_offset DECIMAL(5,2),
  cc_tax_percentage DECIMAL(5,2)
);

CREATE TABLE catalog_page (
  cp_catalog_page_sk INTEGER,
  cp_catalog_page_id TEXT ENCODING DICT(32),
  cp_start_date_sk INTEGER,
  cp_end_date_sk INTEGER,
  cp_department TEXT ENCODING DICT(32),
  cp_catalog_number INTEGER,
  cp_catalog_page_number INTEGER,
  cp_description TEXT ENCODING DICT(32),
  cp_type TEXT ENCODING DICT(32)
);

CREATE TABLE catalog_returns (
  cr_returned_date_sk INTEGER,
  cr_returned_time_sk INTEGER,
  cr_item_sk INTEGER,
  cr_refunded_customer_sk INTEGER,
  cr_refunded_cdemo_sk INTEGER,
  cr_refunded_hdemo_sk INTEGER,
  cr_refunded_addr_sk INTEGER,
  cr_returning_customer_sk INTEGER,
  cr_returning_cdemo_sk INTEGER,
  cr_returning_hdemo_sk INTEGER,
  cr_returning_addr_sk INTEGER,
  cr_call_center_sk INTEGER,
  cr_catalog_page_sk INTEGER,
  cr_ship_mode_sk INTEGER,
  cr_warehouse_sk INTEGER,
  cr_reason_sk INTEGER,
  cr_order_number INTEGER,
  cr_return_quantity INTEGER,
  cr_return_amount DECIMAL(7,2),
  cr_return_tax DECIMAL(7,2),
  cr_return_amt_inc_tax DECIMAL(7,2),
  cr_fee DECIMAL(7,2),
  cr_return_ship_cost DECIMAL(7,2),
  cr_refunded_cash DECIMAL(7,2),
  cr_reversed_charge DECIMAL(7,2),
  cr_store_credit DECIMAL(7,2),
  cr_net_loss DECIMAL(7,2)
);

CREATE TABLE catalog_sales (
  cs_sold_date_sk INTEGER,
  cs_sold_time_sk INTEGER,
  cs_ship_date_sk INTEGER,
  cs_bill_customer_sk INTEGER,
  cs_bill_cdemo_sk INTEGER,
  cs_bill_hdemo_sk INTEGER,
  cs_bill_addr_sk INTEGER,
  cs_ship_customer_sk INTEGER,
  cs_ship_cdemo_sk INTEGER,
  cs_ship_hdemo_sk INTEGER,
  cs_ship_addr_sk INTEGER,
  cs_call_center_sk INTEGER,
  cs_catalog_page_sk INTEGER,
  cs_ship_mode_sk INTEGER,
  cs_warehouse_sk INTEGER,
  cs_item_sk INTEGER,
  cs_promo_sk INTEGER,
  cs_order_number INTEGER,
  cs_quantity INTEGER,
  cs_wholesale_cost DECIMAL(7,2),
  cs_list_price DECIMAL(7,2),
  cs_sales_price DECIMAL(7,2),
  cs_ext_discount_amt DECIMAL(7,2),
  cs_ext_sales_price DECIMAL(7,2),
  cs_ext_wholesale_cost DECIMAL(7,2),
  cs_ext_list_price DECIMAL(7,2),
  cs_ext_tax DECIMAL(7,2),
  cs_coupon_amt DECIMAL(7,2),
  cs_ext_ship_cost DECIMAL(7,2),
  cs_net_paid DECIMAL(7,2),
  cs_net_paid_inc_tax DECIMAL(7,2),
  cs_net_paid_inc_ship DECIMAL(7,2),
  cs_net_paid_inc_ship_tax DECIMAL(7,2),
  cs_net_profit DECIMAL(7,2)
);

CREATE TABLE customer (
  c_customer_sk INTEGER,
  c_customer_id TEXT ENCODING DICT(32),
  c_current_cdemo_sk INTEGER,
  c_current_hdemo_sk INTEGER,
  c_current_addr_sk INTEGER,
  c_first_shipto_date_sk INTEGER,
  c_first_sales_date_sk INTEGER,
  c_salutation TEXT ENCODING DICT(32),
  c_first_name TEXT ENCODING DICT(32),
  c_last_name TEXT ENCODING DICT(32),
  c_preferred_cust_flag TEXT ENCODING DICT(32),
  c_birth_day INTEGER,
  c_birth_month INTEGER,
  c_birth_year INTEGER,
  c_birth_country TEXT ENCODING DICT(32),
  c_login TEXT ENCODING DICT(32),
  c_email_address TEXT ENCODING DICT(32),
  c_last_review_date_sk INTEGER
);

CREATE TABLE customer_address (
  ca_address_sk INTEGER,
  ca_address_id TEXT ENCODING DICT(32),
  ca_street_number TEXT ENCODING DICT(32),
  ca_street_name TEXT ENCODING DICT(32),
  ca_street_type TEXT ENCODING DICT(32),
  ca_suite_number TEXT ENCODING DICT(32),
  ca_city TEXT ENCODING DICT(32),
  ca_county TEXT ENCODING DICT(32),
  ca_state TEXT ENCODING DICT(32),
  ca_zip TEXT ENCODING DICT(32),
  ca_country TEXT ENCODING DICT(32),
  ca_gmt_offset DECIMAL(5,2),
  ca_location_type TEXT ENCODING DICT(32)
);

CREATE TABLE customer_demographics (
  cd_demo_sk INTEGER,
  cd_gender TEXT ENCODING DICT(32),
  cd_marital_status TEXT ENCODING DICT(32),
  cd_education_status TEXT ENCODING DICT(32),
  cd_purchase_estimate INTEGER,
  cd_credit_rating TEXT ENCODING DICT(32),
  cd_dep_count INTEGER,
  cd_dep_employed_count INTEGER,
  cd_dep_college_count INTEGER
);

CREATE TABLE date_dim (
  d_date_sk INTEGER,
  d_date_id TEXT ENCODING DICT(32),
  d_date DATE,
  d_month_seq INTEGER,
  d_week_seq INTEGER,
  d_quarter_seq INTEGER,
  d_year INTEGER,
  d_dow INTEGER,
  d_moy INTEGER,
  d_dom INTEGER,
  d_qoy INTEGER,
  d_fy_year INTEGER,
  d_fy_quarter_seq INTEGER,
  d_fy_week_seq INTEGER,
  d_day_name TEXT ENCODING DICT(32),
  d_quarter_name TEXT ENCODING DICT(32),
  d_holiday TEXT ENCODING DICT(32),
  d_weekend TEXT ENCODING DICT(32),
  d_following_holiday TEXT ENCODING DICT(32),
  d_first_dom INTEGER,
  d_last_dom INTEGER,
  d_same_day_ly INTEGER,
  d_same_day_lq INTEGER,
  d_current_day TEXT ENCODING DICT(32),
  d_current_week TEXT ENCODING DICT(32),
  d_current_month TEXT ENCODING DICT(32),
  d_current_quarter TEXT ENCODING DICT(32),
  d_current_year TEXT ENCODING DICT(32)
);

CREATE TABLE household_demographics (
  hd_demo_sk INTEGER,
  hd_income_band_sk INTEGER,
  hd_buy_potential TEXT ENCODING DICT(32),
  hd_dep_count INTEGER,
  hd_vehicle_count INTEGER
);

CREATE TABLE income_band (
  ib_income_band_sk INTEGER,
  ib_lower_bound INTEGER,
  ib_upper_bound INTEGER
);

CREATE TABLE inventory (
  inv_date_sk INTEGER,
  inv_item_sk INTEGER,
  inv_warehouse_sk INTEGER,
  inv_quantity_on_hand INTEGER
);

CREATE TABLE item (
  i_item_sk INTEGER,
  i_item_id TEXT ENCODING DICT(32),
  i_rec_start_date DATE,
  i_rec_end_date DATE,
  i_item_desc TEXT ENCODING DICT(32),
  i_current_price DECIMAL(7,2),
  i_wholesale_cost DECIMAL(7,2),
  i_brand_id INTEGER,
  i_brand TEXT ENCODING DICT(32),
  i_class_id INTEGER,
  i_class TEXT ENCODING DICT(32),
  i_category_id INTEGER,
  i_category TEXT ENCODING DICT(32),
  i_manufact_id INTEGER,
  i_manufact TEXT ENCODING DICT(32),
  i_size TEXT ENCODING DICT(32),
  i_formulation TEXT ENCODING DICT(32),
  i_color TEXT ENCODING DICT(32),
  i_units TEXT ENCODING DICT(32),
  i_container TEXT ENCODING DICT(32),
  i_manager_id INTEGER,
  i_product_name TEXT ENCODING DICT(32)
);

CREATE TABLE promotion (
  p_promo_sk INTEGER,
  p_promo_id TEXT ENCODING DICT(32),
  p_start_date_sk INTEGER,
  p_end_date_sk INTEGER,
  p_item_sk INTEGER,
  p_cost DECIMAL(15,2),
  p_response_target INTEGER,
  p_promo_name TEXT ENCODING DICT(32),
  p_channel_dmail TEXT ENCODING DICT(32),
  p_channel_email TEXT ENCODING DICT(32),
  p_channel_catalog TEXT ENCODING DICT(32),
  p_channel_tv TEXT ENCODING DICT(32),
  p_channel_radio TEXT ENCODING DICT(32),
  p_channel_press TEXT ENCODING DICT(32),
  p_channel_event TEXT ENCODING DICT(32),
  p_channel_demo TEXT ENCODING DICT(32),
  p_channel_details TEXT ENCODING DICT(32),
  p_purpose TEXT ENCODING DICT(32),
  p_discount_active TEXT ENCODING DICT(32)
);

CREATE TABLE reason (
  r_reason_sk INTEGER,
  r_reason_id TEXT ENCODING DICT(32),
  r_reason_desc TEXT ENCODING DICT(32)
);

CREATE TABLE ship_mode (
  sm_ship_mode_sk INTEGER,
  sm_ship_mode_id TEXT ENCODING DICT(32),
  sm_type TEXT ENCODING DICT(32),
  sm_code TEXT ENCODING DICT(32),
  sm_carrier TEXT ENCODING DICT(32),
  sm_contract TEXT ENCODING DICT(32)
);

CREATE TABLE store (
  s_store_sk INTEGER,
  s_store_id TEXT ENCODING DICT(32),
  s_rec_start_date DATE,
  s_rec_end_date DATE,
  s_closed_date_sk INTEGER,
  s_store_name TEXT ENCODING DICT(32),
  s_number_employees INTEGER,
  s_floor_space INTEGER,
  s_hours TEXT ENCODING DICT(32),
  s_manager TEXT ENCODING DICT(32),
  s_market_id INTEGER,
  s_geography_class TEXT ENCODING DICT(32),
  s_market_desc TEXT ENCODING DICT(32),
  s_market_manager TEXT ENCODING DICT(32),
  s_division_id INTEGER,
  s_division_name TEXT ENCODING DICT(32),
  s_company_id INTEGER,
  s_company_name TEXT ENCODING DICT(32),
  s_street_number TEXT ENCODING DICT(32),
  s_street_name TEXT ENCODING DICT(32),
  s_street_type TEXT ENCODING DICT(32),
  s_suite_number TEXT ENCODING DICT(32),
  s_city TEXT ENCODING DICT(32),
  s_county TEXT ENCODING DICT(32),
  s_state TEXT ENCODING DICT(32),
  s_zip TEXT ENCODING DICT(32),
  s_country TEXT ENCODING DICT(32),
  s_gmt_offset DECIMAL(5,2),
  s_tax_percentage DECIMAL(5,2)
);

CREATE TABLE store_returns (
  sr_returned_date_sk INTEGER,
  sr_return_time_sk INTEGER,
  sr_item_sk INTEGER,
  sr_customer_sk INTEGER,
  sr_cdemo_sk INTEGER,
  sr_hdemo_sk INTEGER,
  sr_addr_sk INTEGER,
  sr_store_sk INTEGER,
  sr_reason_sk INTEGER,
  sr_ticket_number INTEGER,
  sr_return_quantity INTEGER,
  sr_return_amt DECIMAL(7,2),
  sr_return_tax DECIMAL(7,2),
  sr_return_amt_inc_tax DECIMAL(7,2),
  sr_fee DECIMAL(7,2),
  sr_return_ship_cost DECIMAL(7,2),
  sr_refunded_cash DECIMAL(7,2),
  sr_reversed_charge DECIMAL(7,2),
  sr_store_credit DECIMAL(7,2),
  sr_net_loss DECIMAL(7,2)
);

CREATE TABLE store_sales (
  ss_sold_date_sk INTEGER,
  ss_sold_time_sk INTEGER,
  ss_item_sk INTEGER,
  ss_customer_sk INTEGER,
  ss_cdemo_sk INTEGER,
  ss_hdemo_sk INTEGER,
  ss_addr_sk INTEGER,
  ss_store_sk INTEGER,
  ss_promo_sk INTEGER,
  ss_ticket_number INTEGER,
  ss_quantity INTEGER,
  ss_wholesale_cost DECIMAL(7,2),
  ss_list_price DECIMAL(7,2),
  ss_sales_price DECIMAL(7,2),
  ss_ext_discount_amt DECIMAL(7,2),
  ss_ext_sales_price DECIMAL(7,2),
  ss_ext_wholesale_cost DECIMAL(7,2),
  ss_ext_list_price DECIMAL(7,2),
  ss_ext_tax DECIMAL(7,2),
  ss_coupon_amt DECIMAL(7,2),
  ss_net_paid DECIMAL(7,2),
  ss_net_paid_inc_tax DECIMAL(7,2),
  ss_net_profit DECIMAL(7,2)
);

CREATE TABLE time_dim (
  t_time_sk INTEGER,
  t_time_id TEXT ENCODING DICT(32),
  t_time INTEGER,
  t_hour INTEGER,
  t_minute INTEGER,
  t_second INTEGER,
  t_am_pm TEXT ENCODING DICT(32),
  t_shift TEXT ENCODING DICT(32),
  t_sub_shift TEXT ENCODING DICT(32),
  t_meal_time TEXT ENCODING DICT(32)
);

CREATE TABLE warehouse (
  w_warehouse_sk INTEGER,
  w_warehouse_id TEXT ENCODING DICT(32),
  w_warehouse_name TEXT ENCODING DICT(32),
  w_warehouse_sq_ft INTEGER,
  w_street_number TEXT ENCODING DICT(32),
  w_street_name TEXT ENCODING DICT(32),
  w_street_type TEXT ENCODING DICT(32),
  w_suite_number TEXT ENCODING DICT(32),
  w_city TEXT ENCODING DICT(32),
  w_county TEXT ENCODING DICT(32),
  w_state TEXT ENCODING DICT(32),
  w_zip TEXT ENCODING DICT(32),
  w_country TEXT ENCODING DICT(32),
  w_gmt_offset DECIMAL(5,2)
);

CREATE TABLE web_page (
  wp_web_page_sk INTEGER,
  wp_web_page_id TEXT ENCODING DICT(32),
  wp_rec_start_date DATE,
  wp_rec_end_date DATE,
  wp_creation_date_sk INTEGER,
  wp_access_date_sk INTEGER,
  wp_autogen_flag TEXT ENCODING DICT(32),
  wp_customer_sk INTEGER,
  wp_url TEXT ENCODING DICT(32),
  wp_type TEXT ENCODING DICT(32),
  wp_char_count INTEGER,
  wp_link_count INTEGER,
  wp_image_count INTEGER,
  wp_max_ad_count INTEGER
);

CREATE TABLE web_returns (
  wr_returned_date_sk INTEGER,
  wr_returned_time_sk INTEGER,
  wr_item_sk INTEGER,
  wr_refunded_customer_sk INTEGER,
  wr_refunded_cdemo_sk INTEGER,
  wr_refunded_hdemo_sk INTEGER,
  wr_refunded_addr_sk INTEGER,
  wr_returning_customer_sk INTEGER,
  wr_returning_cdemo_sk INTEGER,
  wr_returning_hdemo_sk INTEGER,
  wr_returning_addr_sk INTEGER,
  wr_web_page_sk INTEGER,
  wr_reason_sk INTEGER,
  wr_order_number INTEGER,
  wr_return_quantity INTEGER,
  wr_return_amt DECIMAL(7,2),
  wr_return_tax DECIMAL(7,2),
  wr_return_amt_inc_tax DECIMAL(7,2),
  wr_fee DECIMAL(7,2),
  wr_return_ship_cost DECIMAL(7,2),
  wr_refunded_cash DECIMAL(7,2),
  wr_reversed_charge DECIMAL(7,2),
  wr_account_credit DECIMAL(7,2),
  wr_net_loss DECIMAL(7,2)
);

CREATE TABLE web_sales (
  ws_sold_date_sk INTEGER,
  ws_sold_time_sk INTEGER,
  ws_ship_date_sk INTEGER,
  ws_item_sk INTEGER,
  ws_bill_customer_sk INTEGER,
  ws_bill_cdemo_sk INTEGER,
  ws_bill_hdemo_sk INTEGER,
  ws_bill_addr_sk INTEGER,
  ws_ship_customer_sk INTEGER,
  ws_ship_cdemo_sk INTEGER,
  ws_ship_hdemo_sk INTEGER,
  ws_ship_addr_sk INTEGER,
  ws_web_page_sk INTEGER,
  ws_web_site_sk INTEGER,
  ws_ship_mode_sk INTEGER,
  ws_warehouse_sk INTEGER,
  ws_promo_sk INTEGER,
  ws_order_number INTEGER,
  ws_quantity INTEGER,
  ws_wholesale_cost DECIMAL(7,2),
  ws_list_price DECIMAL(7,2),
  ws_sales_price DECIMAL(7,2),
  ws_ext_discount_amt DECIMAL(7,2),
  ws_ext_sales_price DECIMAL(7,2),
  ws_ext_wholesale_cost DECIMAL(7,2),
  ws_ext_list_price DECIMAL(7,2),
  ws_ext_tax DECIMAL(7,2),
  ws_coupon_amt DECIMAL(7,2),
  ws_ext_ship_cost DECIMAL(7,2),
  ws_net_paid DECIMAL(7,2),
  ws_net_paid_inc_tax DECIMAL(7,2),
  ws_net_paid_inc_ship DECIMAL(7,2),
  ws_net_paid_inc_ship_tax DECIMAL(7,2),
  ws_net_profit DECIMAL(7,2)
);

CREATE TABLE web_site (
  web_site_sk INTEGER,
  web_site_id TEXT ENCODING DICT(32),
  web_rec_start_date DATE,
  web_rec_end_date DATE,
  web_name TEXT ENCODING DICT(32),
  web_open_date_sk INTEGER,
  web_close_date_sk INTEGER,
  web_class TEXT ENCODING DICT(32),
  web_manager TEXT ENCODING DICT(32),
  web_mkt_id INTEGER,
  web_mkt_class TEXT ENCODING DICT(32),
  web_mkt_desc TEXT ENCODING DICT(32),
  web_market_manager TEXT ENCODING DICT(32),
  web_company_id INTEGER,
  web_company_name TEXT ENCODING DICT(32),
  web_street_number TEXT ENCODING DICT(32),
  web_street_name TEXT ENCODING DICT(32),
  web_street_type TEXT ENCODING DICT(32),
  web_suite_number TEXT ENCODING DICT(32),
  web_city TEXT ENCODING DICT(32),
  web_county TEXT ENCODING DICT(32),
  web_state TEXT ENCODING DICT(32),
  web_zip TEXT ENCODING DICT(32),
  web_country TEXT ENCODING DICT(32),
  web_gmt_offset DECIMAL(5,2),
  web_tax_percentage DECIMAL(5,2)
);
