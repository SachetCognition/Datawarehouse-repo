#!/usr/bin/ksh
#/***********************************************************************************/
# load_pandc_policy_admin.ksh
#
# Shell wrapper for loading P&C Personal Lines Policy Admin tables via BTEQ.
# Follows the "embedded BTEQ in shell" pattern from the existing Teradata estate.
#
# Usage: ./load_pandc_policy_admin.ksh
#
# Environment variables required:
#   TD_SERVER, TD_USER, TD_PASSWORD, SEED_DATA_DIR
#/***********************************************************************************/

set -e

echo "============================================================"
echo " P&C Personal Lines Policy Admin — Seed Data Load"
echo " Division: Teradata"
echo "============================================================"
echo ""

# --- Step 1: Create schema and tables ---
echo "Step 1: Creating P&C policy admin tables..."

$BTEQ_COMMAND << EOB

.LOGON ${TD_SERVER}/${TD_USER},${TD_PASSWORD}

DATABASE pandc_policy_admin;

/*-- Reference data: product lines --*/
DELETE FROM pandc_policy_admin.DIM_PRODUCT_LINE ALL;

INSERT INTO pandc_policy_admin.DIM_PRODUCT_LINE VALUES ('MOT', 'Motor Insurance', 'PERSONAL', 'GENERAL_INSURANCE');
INSERT INTO pandc_policy_admin.DIM_PRODUCT_LINE VALUES ('HOM', 'Home Insurance', 'PERSONAL', 'GENERAL_INSURANCE');
INSERT INTO pandc_policy_admin.DIM_PRODUCT_LINE VALUES ('TRV', 'Travel Insurance', 'PERSONAL', 'GENERAL_INSURANCE');
INSERT INTO pandc_policy_admin.DIM_PRODUCT_LINE VALUES ('PET', 'Pet Insurance', 'PERSONAL', 'GENERAL_INSURANCE');

/*-- Reference data: channels --*/
DELETE FROM pandc_policy_admin.DIM_CHANNEL ALL;

INSERT INTO pandc_policy_admin.DIM_CHANNEL VALUES ('BRK', 'Insurance Broker', 'INTERMEDIATED');
INSERT INTO pandc_policy_admin.DIM_CHANNEL VALUES ('PCW', 'Price Comparison Website', 'INTERMEDIATED');
INSERT INTO pandc_policy_admin.DIM_CHANNEL VALUES ('DIR', 'Direct (Phone/Web)', 'DIRECT');
INSERT INTO pandc_policy_admin.DIM_CHANNEL VALUES ('AFF', 'Affinity Partner', 'INTERMEDIATED');

/*-- Reference data: perils --*/
DELETE FROM pandc_policy_admin.DIM_PERIL ALL;

INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('ACC', 'Accidental Damage', 'MOT,HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('THEFT', 'Theft', 'MOT,HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('FIRE', 'Fire', 'HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('FLOOD', 'Flood / Water Damage', 'HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('WS', 'Windscreen / Storm', 'MOT,HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('LIAB', 'Third Party Liability', 'MOT');

/*-- Reference data: brokers --*/
DELETE FROM pandc_policy_admin.DIM_BROKER ALL;

INSERT INTO pandc_policy_admin.DIM_BROKER VALUES (300001, 'BRK-001', 'Hastings Direct Broking', 'BROKER', 'FCA-311492', 12.50, 'Y');
INSERT INTO pandc_policy_admin.DIM_BROKER VALUES (300002, 'BRK-002', 'Swinton Group', 'BROKER', 'FCA-308958', 15.00, 'Y');
INSERT INTO pandc_policy_admin.DIM_BROKER VALUES (300003, 'BRK-003', 'Tesco Underwriting (Affinity)', 'AFFINITY', 'FCA-313250', 10.00, 'Y');
INSERT INTO pandc_policy_admin.DIM_BROKER VALUES (300004, 'BRK-004', 'Endsleigh Insurance Services', 'BROKER', 'FCA-304107', 14.00, 'Y');
INSERT INTO pandc_policy_admin.DIM_BROKER VALUES (300005, 'BRK-005', 'AA Insurance Services', 'AFFINITY', 'FCA-310120', 11.50, 'Y');

.LOGOFF
.EXIT

EOB

ReturnCode=$?

if [ ${ReturnCode} -eq 0 ]
then
    echo "Step 1 completed: Reference data loaded."
else
    echo "Step 1 FAILED (RC=${ReturnCode})"
    exit 1
fi

# --- Step 2: Load party seed data via BTEQ INSERT ---
echo ""
echo "Step 2: Loading conformed party seed data..."

$BTEQ_COMMAND << EOB

.LOGON ${TD_SERVER}/${TD_USER},${TD_PASSWORD}

DATABASE pandc_policy_admin;

DELETE FROM pandc_policy_admin.DIM_PARTY ALL;

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100001, 'AGS-0000001', 'AB123456C', 'Mr', 'James', 'Thompson', DATE '1978-03-15', 'M', 'j.thompson@example.co.uk', '07700 900100', '14 Elm Close', NULL, 'Bristol', 'Avon', 'BS1 4DJ', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100002, 'AGS-0000002', 'CD234567D', 'Mrs', 'Sarah', 'Williams', DATE '1985-07-22', 'F', 's.williams@example.co.uk', '07700 900101', '27 Oak Avenue', NULL, 'Manchester', 'Greater Manchester', 'M1 2AB', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100003, 'AGS-0000003', 'EF345678E', 'Mr', 'David', 'Brown', DATE '1972-11-03', 'M', 'd.brown@example.co.uk', '07700 900102', '8 Maple Drive', NULL, 'Birmingham', 'West Midlands', 'B2 5QR', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100004, 'AGS-0000004', 'GH456789F', 'Ms', 'Emma', 'Jones', DATE '1990-01-28', 'F', 'e.jones@example.co.uk', '07700 900103', '52 Cedar Lane', NULL, 'Leeds', 'West Yorkshire', 'LS1 3EX', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100005, 'AGS-0000005', 'IJ567890G', 'Mr', 'Michael', 'Taylor', DATE '1968-09-10', 'M', 'm.taylor@example.co.uk', '07700 900104', '3 Birch Road', NULL, 'Glasgow', 'Strathclyde', 'G1 1AA', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100006, 'AGS-0000006', 'KL678901H', 'Mrs', 'Helen', 'Davies', DATE '1982-04-17', 'F', 'h.davies@example.co.uk', '07700 900105', '91 Pine Street', NULL, 'Cardiff', 'South Glamorgan', 'CF10 2FE', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100007, 'AGS-0000007', 'MN789012I', 'Dr', 'Robert', 'Wilson', DATE '1975-12-05', 'M', 'r.wilson@example.co.uk', '07700 900106', '16 Ash Court', NULL, 'Edinburgh', 'Lothian', 'EH1 1RE', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100008, 'AGS-0000008', 'OP890123J', 'Mrs', 'Catherine', 'Evans', DATE '1988-06-30', 'F', 'c.evans@example.co.uk', '07700 900107', '44 Willow Way', NULL, 'Liverpool', 'Merseyside', 'L1 8JQ', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100009, 'AGS-0000009', 'QR901234K', 'Mr', 'Andrew', 'Roberts', DATE '1965-02-14', 'M', 'a.roberts@example.co.uk', '07700 900108', '7 Hazel Grove', NULL, 'Nottingham', 'Nottinghamshire', 'NG1 5FT', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100010, 'AGS-0000010', 'ST012345L', 'Ms', 'Laura', 'Clark', DATE '1993-08-21', 'F', 'l.clark@example.co.uk', '07700 900109', '33 Beech Crescent', NULL, 'Southampton', 'Hampshire', 'SO14 7FL', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100011, 'AGS-0000011', 'UV123456M', 'Mr', 'Peter', 'Lewis', DATE '1970-05-09', 'M', 'p.lewis@example.co.uk', '07700 900110', '61 Chestnut Hill', NULL, 'Newcastle upon Tyne', 'Tyne and Wear', 'NE1 4AH', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100012, 'AGS-0000012', 'WX234567N', 'Mrs', 'Susan', 'Walker', DATE '1980-10-12', 'F', 's.walker@example.co.uk', '07700 900111', '19 Rowan Place', NULL, 'Sheffield', 'South Yorkshire', 'S1 2EL', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100013, 'AGS-0000013', 'YZ345678O', 'Mr', 'Thomas', 'Hall', DATE '1987-03-26', 'M', 't.hall@example.co.uk', '07700 900112', '75 Larch Lane', NULL, 'Brighton', 'East Sussex', 'BN1 1AE', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100014, 'AGS-0000014', 'AB456789P', 'Ms', 'Rachel', 'Young', DATE '1974-07-08', 'F', 'r.young@example.co.uk', '07700 900113', '5 Poplar Close', NULL, 'Oxford', 'Oxfordshire', 'OX1 1BX', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100015, 'AGS-0000015', 'CD567890Q', 'Mr', 'Daniel', 'King', DATE '1991-12-19', 'M', 'd.king@example.co.uk', '07700 900114', '38 Sycamore Road', NULL, 'Cambridge', 'Cambridgeshire', 'CB2 1TN', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100016, 'AGS-0000016', 'EF678901R', 'Mrs', 'Fiona', 'Wright', DATE '1983-09-04', 'F', 'f.wright@example.co.uk', '07700 900115', '22 Laurel Drive', NULL, 'Bath', 'Somerset', 'BA1 5CH', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100017, 'AGS-0000017', 'GH789012S', 'Mr', 'George', 'Green', DATE '1969-06-27', 'M', 'g.green@example.co.uk', '07700 900116', '10 Holly Terrace', NULL, 'Exeter', 'Devon', 'EX1 1HN', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100018, 'AGS-0000018', 'IJ890123T', 'Ms', 'Victoria', 'Adams', DATE '1995-01-11', 'F', 'v.adams@example.co.uk', '07700 900117', '56 Magnolia Avenue', NULL, 'Norwich', 'Norfolk', 'NR1 3DP', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100019, 'AGS-0000019', 'KL901234U', 'Mr', 'William', 'Baker', DATE '1977-04-23', 'M', 'w.baker@example.co.uk', '07700 900118', '29 Ivy Court', NULL, 'York', 'North Yorkshire', 'YO1 7HJ', 'GB');

INSERT INTO pandc_policy_admin.DIM_PARTY (PARTY_KEY, PARTY_REF, NI_NUMBER, TITLE, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, COUNTY, POSTCODE, COUNTRY)
VALUES (100020, 'AGS-0000020', 'MN012345V', 'Mrs', 'Margaret', 'Scott', DATE '1966-11-16', 'F', 'm.scott@example.co.uk', '07700 900119', '84 Yew Lane', NULL, 'Chester', 'Cheshire', 'CH1 2AN', 'GB');

.LOGOFF
.EXIT

EOB

ReturnCode=$?

if [ ${ReturnCode} -eq 0 ]
then
    echo "Step 2 completed: Party seed data loaded."
else
    echo "Step 2 FAILED (RC=${ReturnCode})"
    exit 1
fi

echo ""
echo "============================================================"
echo " P&C Policy Admin load complete."
echo "============================================================"
