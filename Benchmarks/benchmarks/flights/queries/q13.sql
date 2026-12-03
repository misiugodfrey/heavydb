SELECT
  COUNT(*) as val
FROM
  flights
WHERE
  (
    (
      flights.dep_timestamp >= TIMESTAMP '2008-01-28 00:00:00'
      AND flights.dep_timestamp < TIMESTAMP '2008-10-18 00:00:00'
    )
  )
