/*
    AFTER: Nested CTE pipeline.

    Same rules:
    - filter valid
    - compute scores once
    - rank deterministically
    - select winner per customer
*/

WITH ValidAddresses AS
(
    SELECT *
    FROM dbo.CustomerAddress
    WHERE IsValid = 1
),
ScoredAddresses AS
(
    SELECT *,
        CASE WHEN IsVerified = 1 THEN 100 ELSE 0 END AS VerificationScore,
        LEN(ISNULL(Street,'')) 
      + LEN(ISNULL(City,'')) 
      + LEN(ISNULL(Country,'')) AS CompletenessScore
    FROM ValidAddresses
),
RankedAddresses AS
(
    SELECT *,
        ROW_NUMBER() OVER
        (
            PARTITION BY CustomerId
            ORDER BY
                VerificationScore DESC,
                UpdatedAtUtc DESC,
                CompletenessScore DESC,
                AddressId DESC
        ) AS rn
    FROM ScoredAddresses
)
SELECT
    CustomerId,
    AddressId,
    Street,
    City,
    Country,
    IsVerified,
    IsValid,
    UpdatedAtUtc
FROM RankedAddresses
WHERE rn = 1
ORDER BY CustomerId;
GO
