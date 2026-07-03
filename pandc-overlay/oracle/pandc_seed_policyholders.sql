rem
rem  pandc_seed_policyholders.sql
rem
rem  Seed DIM_POLICYHOLDER with conformed party data.
rem  These 15 policyholders (of the 20 conformed set) appear in the Oracle
rem  Premium Analytics division.
rem  PARTY_KEY is the conformed key linking to all other divisions.
rem

SET FEEDBACK 1
SET ECHO OFF

Prompt ******  Seeding DIM_POLICYHOLDER (15 of 20 conformed policyholders) ....

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (1, 100001, 'AGS-0000001', 'AB123456C', 'Mr', 'James', 'Thompson', DATE '1978-03-15', 'M', 'j.thompson@example.co.uk', '07700 900100', '14 Elm Close', NULL, 'Bristol', 'Avon', 'BS1 4DJ', 'GB', 1, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (2, 100002, 'AGS-0000002', 'CD234567D', 'Mrs', 'Sarah', 'Williams', DATE '1985-07-22', 'F', 's.williams@example.co.uk', '07700 900101', '27 Oak Avenue', NULL, 'Manchester', 'Greater Manchester', 'M1 2AB', 'GB', 2, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (3, 100003, 'AGS-0000003', 'EF345678E', 'Mr', 'David', 'Brown', DATE '1972-11-03', 'M', 'd.brown@example.co.uk', '07700 900102', '8 Maple Drive', NULL, 'Birmingham', 'West Midlands', 'B2 5QR', 'GB', 3, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (4, 100004, 'AGS-0000004', 'GH456789F', 'Ms', 'Emma', 'Jones', DATE '1990-01-28', 'F', 'e.jones@example.co.uk', '07700 900103', '52 Cedar Lane', NULL, 'Leeds', 'West Yorkshire', 'LS1 3EX', 'GB', 4, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (5, 100005, 'AGS-0000005', 'IJ567890G', 'Mr', 'Michael', 'Taylor', DATE '1968-09-10', 'M', 'm.taylor@example.co.uk', '07700 900104', '3 Birch Road', NULL, 'Glasgow', 'Strathclyde', 'G1 1AA', 'GB', 5, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (6, 100006, 'AGS-0000006', 'KL678901H', 'Mrs', 'Helen', 'Davies', DATE '1982-04-17', 'F', 'h.davies@example.co.uk', '07700 900105', '91 Pine Street', NULL, 'Cardiff', 'South Glamorgan', 'CF10 2FE', 'GB', 6, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (7, 100007, 'AGS-0000007', 'MN789012I', 'Dr', 'Robert', 'Wilson', DATE '1975-12-05', 'M', 'r.wilson@example.co.uk', '07700 900106', '16 Ash Court', NULL, 'Edinburgh', 'Lothian', 'EH1 1RE', 'GB', 5, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (8, 100008, 'AGS-0000008', 'OP890123J', 'Mrs', 'Catherine', 'Evans', DATE '1988-06-30', 'F', 'c.evans@example.co.uk', '07700 900107', '44 Willow Way', NULL, 'Liverpool', 'Merseyside', 'L1 8JQ', 'GB', 2, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (9, 100009, 'AGS-0000009', 'QR901234K', 'Mr', 'Andrew', 'Roberts', DATE '1965-02-14', 'M', 'a.roberts@example.co.uk', '07700 900108', '7 Hazel Grove', NULL, 'Nottingham', 'Nottinghamshire', 'NG1 5FT', 'GB', 7, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (10, 100010, 'AGS-0000010', 'ST012345L', 'Ms', 'Laura', 'Clark', DATE '1993-08-21', 'F', 'l.clark@example.co.uk', '07700 900109', '33 Beech Crescent', NULL, 'Southampton', 'Hampshire', 'SO14 7FL', 'GB', 8, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (11, 100012, 'AGS-0000012', 'WX234567N', 'Mrs', 'Susan', 'Walker', DATE '1980-10-12', 'F', 's.walker@example.co.uk', '07700 900111', '19 Rowan Place', NULL, 'Sheffield', 'South Yorkshire', 'S1 2EL', 'GB', 4, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (12, 100015, 'AGS-0000015', 'CD567890Q', 'Mr', 'Daniel', 'King', DATE '1991-12-19', 'M', 'd.king@example.co.uk', '07700 900114', '38 Sycamore Road', NULL, 'Cambridge', 'Cambridgeshire', 'CB2 1TN', 'GB', 10, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (13, 100017, 'AGS-0000017', 'GH789012S', 'Mr', 'George', 'Green', DATE '1969-06-27', 'M', 'g.green@example.co.uk', '07700 900116', '10 Holly Terrace', NULL, 'Exeter', 'Devon', 'EX1 1HN', 'GB', 1, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (14, 100019, 'AGS-0000019', 'KL901234U', 'Mr', 'William', 'Baker', DATE '1977-04-23', 'M', 'w.baker@example.co.uk', '07700 900118', '29 Ivy Court', NULL, 'York', 'North Yorkshire', 'YO1 7HJ', 'GB', 4, DATE '2020-01-01', 'Y');

INSERT INTO dim_policyholder (policyholder_key, party_key, party_ref, ni_number, title, first_name, last_name, date_of_birth, gender, email, phone, address_line_1, address_line_2, city, county, postcode, country, geography_key, eff_from, current_flag)
VALUES (15, 100020, 'AGS-0000020', 'MN012345V', 'Mrs', 'Margaret', 'Scott', DATE '1966-11-16', 'F', 'm.scott@example.co.uk', '07700 900119', '84 Yew Lane', NULL, 'Chester', 'Cheshire', 'CH1 2AN', 'GB', 2, DATE '2020-01-01', 'Y');

COMMIT;

Prompt ******  DIM_POLICYHOLDER seeded (15 policyholders).
