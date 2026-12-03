SELECT
  flights.dest_state as key0,
  AVG(flights.arrdelay) AS val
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
  key0
ORDER BY
  key0
