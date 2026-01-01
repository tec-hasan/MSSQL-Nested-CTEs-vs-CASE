/*
    BEFORE: A single dense query encoding the rules inside CASE + NOT EXISTS.

    Rules:
    - Ignore invalid addresses
    - Prefer verified
    - Prefer most recent
    - Prefer most complete (Street+City+Country length)
*/

SELECT
    a.CustomerId,
    a.AddressId,
    a.Street,
    a.City,
    a.Country,
    a.IsVerified,
    a.IsValid,
    a.UpdatedAtUtc
FROM dbo.CustomerAddress a
WHERE a.IsValid = 1
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.CustomerAddress b
    WHERE b.CustomerId = a.CustomerId
      AND b.IsValid = 1
      AND
      (
          CASE
              WHEN b.IsVerified > a.IsVerified THEN 1
              WHEN b.IsVerified = a.IsVerified
                   AND b.UpdatedAtUtc > a.UpdatedAtUtc THEN 1
              WHEN b.IsVerified = a.IsVerified
                   AND b.UpdatedAtUtc = a.UpdatedAtUtc
                   AND
                   (
                       LEN(ISNULL(b.Street,'')) +
                       LEN(ISNULL(b.City,'')) +
                       LEN(ISNULL(b.Country,''))
                   )
                   >
                   (
                       LEN(ISNULL(a.Street,'')) +
                       LEN(ISNULL(a.City,'')) +
                       LEN(ISNULL(a.Country,''))
                   )
              THEN 1
              ELSE 0
          END = 1
      )
)
ORDER BY a.CustomerId;
GO
