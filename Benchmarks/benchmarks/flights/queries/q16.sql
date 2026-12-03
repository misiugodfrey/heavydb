SELECT
  flights.carrier_name as key0,
  AVG(flights.depdelay) AS x,
  AVG(flights.arrdelay) AS y,
  COUNT(*) AS size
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
  size DESC
LIMIT
  50
