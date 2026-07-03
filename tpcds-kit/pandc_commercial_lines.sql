-- 
-- pandc_commercial_lines.sql
--
-- P&C Insurance Commercial Lines & Affinity Partnerships
-- Division: TPC-DS (Commercial Lines)
-- Modelled on: UK commercial/affinity insurance products
--
-- Repurposes TPC-DS facts/dims as commercial premium & claims facts.
-- Keeps multi-dialect template style (ANSI SQL with dialect hints).
--
-- Mapping from TPC-DS:
--   store_sales     -> FACT_COMMERCIAL_PREMIUM
--   store_returns   -> FACT_COMMERCIAL_CLAIM
--   customer        -> DIM_PARTY
--   item            -> DIM_PRODUCT_LINE
--   store           -> DIM_AFFINITY_PARTNER
--   promotion       -> DIM_CAMPAIGN
--   date_dim        -> DIM_DATE
--   customer_address -> DIM_PARTY (address)
--   call_center     -> DIM_CLAIMS_CENTRE
--
-- PARTY_KEY is the conformed key linking to all other divisions.
--

-- ============================================================================
-- DIM_PARTY (conformed policyholder - 8 of 20 appear here)
-- ============================================================================

create table dim_party
(
    party_key               integer               not null,
    party_ref               char(20)              not null,
    ni_number               char(12)                      ,
    title                   char(10)                      ,
    first_name              varchar(40)           not null,
    last_name               varchar(40)           not null,
    date_of_birth           date                  not null,
    gender                  char(1)               not null,
    email                   varchar(100)                  ,
    phone                   varchar(25)                   ,
    address_line_1          varchar(100)          not null,
    postcode                varchar(10)           not null,
    city                    varchar(40)           not null,
    county                  varchar(40)                   ,
    country                 char(2)               not null,
    -- legacy TPC-DS columns retained for compatibility
    ca_address_sk           integer                       ,
    cd_demo_sk              integer                       ,
    primary key (party_key)
);

-- ============================================================================
-- DIM_PRODUCT_LINE (commercial products)
-- ============================================================================

create table dim_product_line
(
    product_line_key        integer               not null,
    product_line_code       varchar(10)           not null,
    product_line_desc       varchar(50)           not null,
    product_category        varchar(30)           not null,
    product_subcategory     varchar(50)                   ,
    -- legacy TPC-DS columns
    i_item_sk               integer                       ,
    primary key (product_line_key)
);

-- ============================================================================
-- DIM_AFFINITY_PARTNER (re-cast of store)
-- ============================================================================

create table dim_affinity_partner
(
    partner_key             integer               not null,
    partner_code            varchar(10)           not null,
    partner_name            varchar(100)          not null,
    partner_type            varchar(30)           not null,
    fca_number              varchar(15)                   ,
    commission_rate         decimal(5,2)                  ,
    region                  varchar(40)                   ,
    -- legacy TPC-DS columns
    s_store_sk              integer                       ,
    primary key (partner_key)
);

-- ============================================================================
-- DIM_CAMPAIGN (re-cast of promotion)
-- ============================================================================

create table dim_campaign
(
    campaign_key            integer               not null,
    campaign_name           varchar(60)           not null,
    campaign_type           varchar(30)           not null,
    campaign_channel        varchar(30)                   ,
    campaign_cost           decimal(10,2)                 ,
    campaign_start_date     date                          ,
    campaign_end_date       date                          ,
    lob_applicable          varchar(30)                   ,
    -- legacy TPC-DS columns
    p_promo_sk              integer                       ,
    primary key (campaign_key)
);

-- ============================================================================
-- DIM_CLAIMS_CENTRE (re-cast of call_center)
-- ============================================================================

create table dim_claims_centre
(
    centre_key              integer               not null,
    centre_name             varchar(50)           not null,
    centre_city             varchar(40)                   ,
    centre_region           varchar(40)                   ,
    manager_name            varchar(60)                   ,
    num_staff               integer                       ,
    primary key (centre_key)
);

-- ============================================================================
-- DIM_DATE (re-cast of date_dim)
-- ============================================================================

create table dim_date
(
    date_key                integer               not null,
    date_value              date                          ,
    calendar_year           integer                       ,
    calendar_quarter        integer                       ,
    calendar_month          integer                       ,
    day_of_week             integer                       ,
    day_name                char(9)                       ,
    quarter_name            char(6)                       ,
    is_weekend              char(1)                       ,
    is_bank_holiday         char(1)                       ,
    fiscal_year             integer                       ,
    underwriting_year       integer                       ,
    -- legacy TPC-DS columns
    d_date_sk               integer                       ,
    primary key (date_key)
);

-- ============================================================================
-- DIM_CHANNEL (commercial distribution)
-- ============================================================================

create table dim_channel
(
    channel_code            varchar(10)           not null,
    channel_desc            varchar(50)           not null,
    channel_class           varchar(20)           not null,
    primary key (channel_code)
);

-- ============================================================================
-- DIM_PERIL (commercial perils)
-- ============================================================================

create table dim_peril
(
    peril_code              varchar(10)           not null,
    peril_desc              varchar(100)          not null,
    lob_applicable          varchar(30)                   ,
    primary key (peril_code)
);

-- ============================================================================
-- FACT_COMMERCIAL_PREMIUM (re-cast of store_sales)
-- ============================================================================

create table fact_commercial_premium
(
    premium_key             integer               not null,
    party_key               integer               not null,
    product_line_key        integer               not null,
    partner_key             integer               not null,
    campaign_key            integer                       ,
    date_key                integer               not null,
    policy_number           varchar(20)                   ,
    gross_premium           decimal(12,2)         not null,
    ipt_amount              decimal(10,2)                 ,
    net_premium             decimal(12,2)                 ,
    commission_amount       decimal(10,2)                 ,
    quantity                integer               not null,
    primary key (premium_key)
);

-- ============================================================================
-- FACT_COMMERCIAL_CLAIM (re-cast of store_returns)
-- ============================================================================

create table fact_commercial_claim
(
    claim_key               integer               not null,
    claim_number            varchar(20)           not null,
    party_key               integer               not null,
    product_line_key        integer               not null,
    partner_key             integer                       ,
    centre_key              integer                       ,
    peril_code              varchar(10)                   ,
    date_of_loss_key        integer               not null,
    date_reported_key       integer                       ,
    claim_status            varchar(15)           not null,
    incurred_amount         decimal(12,2)         not null,
    paid_amount             decimal(12,2)                 ,
    reserve_amount          decimal(12,2)                 ,
    fault_status            varchar(10)                   ,
    primary key (claim_key)
);

-- ============================================================================
-- Seed reference data (ANSI SQL)
-- ============================================================================

insert into dim_product_line values (1,'MOT','Motor Insurance - Commercial Fleet','COMMERCIAL','Fleet',NULL);
insert into dim_product_line values (2,'HOM','Commercial Property','COMMERCIAL','Business Premises',NULL);
insert into dim_product_line values (3,'TRV','Business Travel','COMMERCIAL','Corporate Travel',NULL);
insert into dim_product_line values (4,'PET','Pet Insurance - Affinity','PERSONAL','Affinity Pet',NULL);
insert into dim_product_line values (5,'LIA','Public Liability','COMMERCIAL','Liability',NULL);
insert into dim_product_line values (6,'EMP','Employers Liability','COMMERCIAL','Liability',NULL);

insert into dim_channel values ('BRK','Commercial Broker','INTERMEDIATED');
insert into dim_channel values ('AFF','Affinity Partner','INTERMEDIATED');
insert into dim_channel values ('DIR','Direct Commercial','DIRECT');
insert into dim_channel values ('MGA','Managing General Agent','INTERMEDIATED');

insert into dim_peril values ('ACC','Accidental Damage','MOT,HOM');
insert into dim_peril values ('THEFT','Theft','MOT,HOM');
insert into dim_peril values ('FIRE','Fire','HOM');
insert into dim_peril values ('FLOOD','Flood / Water Damage','HOM');
insert into dim_peril values ('WS','Windscreen / Storm','MOT,HOM');
insert into dim_peril values ('LIAB','Third Party Liability','MOT,LIA');
insert into dim_peril values ('EL','Employers Liability','EMP');
insert into dim_peril values ('PI','Professional Indemnity','LIA');

insert into dim_affinity_partner values (1,'AFF-001','AA Business Services','AFFINITY','FCA-310120',11.50,'National',NULL);
insert into dim_affinity_partner values (2,'AFF-002','Tesco Business Insurance','AFFINITY','FCA-313250',10.00,'National',NULL);
insert into dim_affinity_partner values (3,'MGA-001','Covea Insurance MGA','MGA','FCA-227308',18.00,'South East',NULL);
insert into dim_affinity_partner values (4,'BRK-010','Aon Commercial','BROKER','FCA-310451',16.00,'National',NULL);

insert into dim_claims_centre values (1,'Stoke Claims Centre','Stoke-on-Trent','West Midlands','Jane Hartley',120);
insert into dim_claims_centre values (2,'Glasgow Claims Centre','Glasgow','Scotland','Alan MacPherson',85);

-- 8 conformed policyholders in commercial lines
insert into dim_party values (100001,'AGS-0000001','AB123456C','Mr','James','Thompson','1978-03-15','M','j.thompson@example.co.uk','07700 900100','14 Elm Close','BS1 4DJ','Bristol','Avon','GB',NULL,NULL);
insert into dim_party values (100003,'AGS-0000003','EF345678E','Mr','David','Brown','1972-11-03','M','d.brown@example.co.uk','07700 900102','8 Maple Drive','B2 5QR','Birmingham','West Midlands','GB',NULL,NULL);
insert into dim_party values (100005,'AGS-0000005','IJ567890G','Mr','Michael','Taylor','1968-09-10','M','m.taylor@example.co.uk','07700 900104','3 Birch Road','G1 1AA','Glasgow','Strathclyde','GB',NULL,NULL);
insert into dim_party values (100009,'AGS-0000009','QR901234K','Mr','Andrew','Roberts','1965-02-14','M','a.roberts@example.co.uk','07700 900108','7 Hazel Grove','NG1 5FT','Nottingham','Nottinghamshire','GB',NULL,NULL);
insert into dim_party values (100011,'AGS-0000011','UV123456M','Mr','Peter','Lewis','1970-05-09','M','p.lewis@example.co.uk','07700 900110','61 Chestnut Hill','NE1 4AH','Newcastle upon Tyne','Tyne and Wear','GB',NULL,NULL);
insert into dim_party values (100014,'AGS-0000014','AB456789P','Ms','Rachel','Young','1974-07-08','F','r.young@example.co.uk','07700 900113','5 Poplar Close','OX1 1BX','Oxford','Oxfordshire','GB',NULL,NULL);
insert into dim_party values (100016,'AGS-0000016','EF678901R','Mrs','Fiona','Wright','1983-09-04','F','f.wright@example.co.uk','07700 900115','22 Laurel Drive','BA1 5CH','Bath','Somerset','GB',NULL,NULL);
insert into dim_party values (100019,'AGS-0000019','KL901234U','Mr','William','Baker','1977-04-23','M','w.baker@example.co.uk','07700 900118','29 Ivy Court','YO1 7HJ','York','North Yorkshire','GB',NULL,NULL);

-- Sample commercial premium bookings
insert into fact_commercial_premium values (1,100001,1,4,NULL,20230115,'CPOL-2023-001',2450.00,294.00,2156.00,392.00,5);
insert into fact_commercial_premium values (2,100003,5,4,NULL,20230310,'CPOL-2023-002',1800.00,216.00,1584.00,288.00,1);
insert into fact_commercial_premium values (3,100005,1,1,NULL,20230120,'CPOL-2023-003',3200.00,384.00,2816.00,368.00,8);
insert into fact_commercial_premium values (4,100009,2,3,NULL,20230715,'CPOL-2023-004',4500.00,540.00,3960.00,810.00,1);
insert into fact_commercial_premium values (5,100011,6,4,NULL,20230801,'CPOL-2023-005',1200.00,144.00,1056.00,192.00,1);
insert into fact_commercial_premium values (6,100014,3,2,NULL,20231001,'CPOL-2023-006',650.00,78.00,572.00,65.00,3);
insert into fact_commercial_premium values (7,100016,2,1,NULL,20231108,'CPOL-2023-007',5800.00,696.00,5104.00,667.00,1);
insert into fact_commercial_premium values (8,100019,1,4,NULL,20230720,'CPOL-2023-008',1950.00,234.00,1716.00,312.00,3);

-- Sample commercial claims
insert into fact_commercial_claim values (1,'CCLM-2023-001',100001,1,4,1,'ACC',20230612,20230613,'CLOSED',8500.00,7200.00,1300.00,'NON_FAULT');
insert into fact_commercial_claim values (2,'CCLM-2023-002',100005,1,1,2,'THEFT',20230805,20230806,'OPEN',25000.00,15000.00,10000.00,'AT_FAULT');
insert into fact_commercial_claim values (3,'CCLM-2023-003',100009,2,3,1,'FLOOD',20231020,20231021,'OPEN',42000.00,18000.00,24000.00,'AT_FAULT');
insert into fact_commercial_claim values (4,'CCLM-2023-004',100019,1,4,2,'ACC',20230508,20230509,'CLOSED',3200.00,3200.00,0.00,'AT_FAULT');
