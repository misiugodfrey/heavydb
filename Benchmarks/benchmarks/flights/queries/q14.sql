SELECT
  extract(
    month
    from
      flights.arr_timestamp
  ) as key0,
  extract(
    isodow
    from
      flights.arr_timestamp
  ) as key1,
  COUNT(*) AS color
FROM
  flights
WHERE
  (
    (
      flights.dep_timestamp >= TIMESTAMP '2008-01-28 00:00:00'
      AND flights.dep_timestamp < TIMESTAMP '2008-10-18 00:00:00'
    )
  )
GROUP BY
  key0,
  key1
ORDER BY
  key0,
  key1
