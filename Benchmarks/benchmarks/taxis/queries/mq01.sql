SELECT
  cab_type_id,
  count(*)
FROM
  taxis
GROUP BY
  cab_type_id
