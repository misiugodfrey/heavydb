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
      flights.dep_timestamp >= TIMESTAMP '2008-01-26 16:30:06'
      AND flights.dep_timestamp < TIMESTAMP '2008-10-16 16:30:06'
    )
  )
GROUP BY
  key0
ORDER BY
  size DESC
LIMIT
  50
