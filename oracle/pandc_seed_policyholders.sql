rem
rem  pandc_seed_policyholders.sql
rem
rem  Seed DIM_POLICYHOLDER with conformed party data from CSV.
rem  7,875 policyholders (of the 10,500 conformed set) appear in the Oracle
rem  Premium Analytics division.
rem  PARTY_KEY is the conformed key linking to all other divisions.
rem
rem  At scale (10k+), uses Oracle external table to load from party_seed.csv
rem  and division_distribution.csv to filter the Oracle subset.
rem

SET FEEDBACK 1
SET ECHO OFF

Prompt ******  Creating external table for party CSV loading ....

CREATE OR REPLACE DIRECTORY pandc_seed_dir AS '&SEED_DATA_DIR';

rem  External table over party_seed.csv
CREATE TABLE ext_party_seed
(
   party_key          NUMBER,
   party_ref          VARCHAR2(20),
   ni_number          VARCHAR2(12),
   title              VARCHAR2(10),
   first_name         VARCHAR2(40),
   last_name          VARCHAR2(40),
   date_of_birth      VARCHAR2(10),
   gender             CHAR(1),
   email              VARCHAR2(100),
   phone              VARCHAR2(25),
   address_line_1     VARCHAR2(100),
   address_line_2     VARCHAR2(100),
   city               VARCHAR2(40),
   county             VARCHAR2(40),
   postcode           VARCHAR2(10),
   country            CHAR(2)
)
ORGANIZATION EXTERNAL
(
   TYPE ORACLE_LOADER
   DEFAULT DIRECTORY pandc_seed_dir
   ACCESS PARAMETERS
   (
      RECORDS DELIMITED BY NEWLINE
      SKIP 1
      FIELDS TERMINATED BY ','
      OPTIONALLY ENCLOSED BY '"'
      MISSING FIELD VALUES ARE NULL
   )
   LOCATION ('party_seed.csv')
)
REJECT LIMIT UNLIMITED;

rem  External table over division_distribution.csv
CREATE TABLE ext_division_dist
(
   party_key   NUMBER,
   teradata    CHAR(1),
   oracle      CHAR(1),
   sqlserver   CHAR(1),
   tpcds       CHAR(1)
)
ORGANIZATION EXTERNAL
(
   TYPE ORACLE_LOADER
   DEFAULT DIRECTORY pandc_seed_dir
   ACCESS PARAMETERS
   (
      RECORDS DELIMITED BY NEWLINE
      SKIP 1
      FIELDS TERMINATED BY ','
      MISSING FIELD VALUES ARE NULL
   )
   LOCATION ('division_distribution.csv')
)
REJECT LIMIT UNLIMITED;

Prompt ******  Loading DIM_POLICYHOLDER from CSV (Oracle subset: ~7,875 policyholders) ....

TRUNCATE TABLE dim_policyholder;

INSERT INTO dim_policyholder
(
   policyholder_key,
   party_key,
   party_ref,
   ni_number,
   title,
   first_name,
   last_name,
   date_of_birth,
   gender,
   email,
   phone,
   address_line_1,
   address_line_2,
   city,
   county,
   postcode,
   country,
   geography_key,
   eff_from,
   current_flag
)
SELECT
   ROWNUM,
   p.party_key,
   p.party_ref,
   p.ni_number,
   p.title,
   p.first_name,
   p.last_name,
   TO_DATE(p.date_of_birth, 'YYYY-MM-DD'),
   p.gender,
   p.email,
   p.phone,
   p.address_line_1,
   p.address_line_2,
   p.city,
   p.county,
   p.postcode,
   p.country,
   MOD(ROWNUM - 1, 12) + 1,
   DATE '2020-01-01',
   'Y'
FROM
   ext_party_seed p
   INNER JOIN ext_division_dist d ON p.party_key = d.party_key
WHERE
   d.oracle = 'Y'
ORDER BY
   p.party_key;

COMMIT;

Prompt ******  DIM_POLICYHOLDER seeded from CSV.

rem  Verify count
SELECT 'DIM_POLICYHOLDER row count: ' || COUNT(*) AS load_result
FROM   dim_policyholder;

rem  Clean up external tables
DROP TABLE ext_party_seed;
DROP TABLE ext_division_dist;
