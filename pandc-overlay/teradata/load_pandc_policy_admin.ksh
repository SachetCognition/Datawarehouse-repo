#!/usr/bin/ksh
#/***********************************************************************************/
# load_pandc_policy_admin.ksh
#
# Shell wrapper for loading P&C Personal Lines Policy Admin tables via BTEQ.
# Follows the "embedded BTEQ in shell" pattern from the existing Teradata estate.
#
# Loads 10,500 conformed policyholders and 50 brokers from CSV seed data.
# Party data is loaded via FastLoad (FL_pandc_party.fload) for bulk performance;
# reference data (product lines, channels, perils) uses BTEQ INSERTs.
#
# Usage: ./load_pandc_policy_admin.ksh
#
# Environment variables required:
#   TD_SERVER, TD_USER, TD_PASSWORD, SEED_DATA_DIR, BTEQ_COMMAND
#/***********************************************************************************/

set -e

echo "============================================================"
echo " P&C Personal Lines Policy Admin — Seed Data Load"
echo " Division: Teradata"
echo " Policyholders: 10,500  |  Brokers: 50  |  Policies: 15,662"
echo "============================================================"
echo ""

# --- Step 1: Load reference data via BTEQ ---
echo "Step 1: Loading reference data (product lines, channels, perils)..."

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
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('SUBSID', 'Subsidence', 'HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('ESCAPE', 'Escape of Water', 'HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('STORM', 'Storm Damage', 'HOM');
INSERT INTO pandc_policy_admin.DIM_PERIL VALUES ('IMPACT', 'Impact Damage', 'MOT,HOM');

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

# --- Step 2: Load brokers from CSV via BTEQ ---
echo ""
echo "Step 2: Loading broker seed data (50 brokers from broker_seed.csv)..."

$BTEQ_COMMAND << EOB

.LOGON ${TD_SERVER}/${TD_USER},${TD_PASSWORD}

DATABASE pandc_policy_admin;

DELETE FROM pandc_policy_admin.DIM_BROKER ALL;

/*-- Bulk load brokers from CSV using BTEQ .IMPORT --*/
.IMPORT VARTEXT ','
    FILE=${SEED_DATA_DIR}/broker_seed.csv
    SKIP=1

.REPEAT *

USING (
    IN_BROKER_KEY     VARCHAR(10),
    IN_BROKER_CODE    VARCHAR(10),
    IN_BROKER_NAME    VARCHAR(100),
    IN_BROKER_TYPE    VARCHAR(20),
    IN_FCA_NUMBER     VARCHAR(15),
    IN_COMMISSION     VARCHAR(10),
    IN_ACTIVE_FLAG    CHAR(1)
)

INSERT INTO pandc_policy_admin.DIM_BROKER
    (BROKER_KEY, BROKER_CODE, BROKER_NAME, BROKER_TYPE, FCA_NUMBER, COMMISSION_RATE, ACTIVE_FLAG)
VALUES
    (CAST(:IN_BROKER_KEY AS INTEGER),
     :IN_BROKER_CODE,
     :IN_BROKER_NAME,
     :IN_BROKER_TYPE,
     :IN_FCA_NUMBER,
     CAST(:IN_COMMISSION AS DECIMAL(5,2)),
     :IN_ACTIVE_FLAG);

.LOGOFF
.EXIT

EOB

ReturnCode=$?

if [ ${ReturnCode} -eq 0 ]
then
    echo "Step 2 completed: Broker seed data loaded (50 brokers)."
else
    echo "Step 2 FAILED (RC=${ReturnCode})"
    exit 1
fi

# --- Step 3: Load party seed data via FastLoad ---
echo ""
echo "Step 3: Loading conformed party seed data (10,500 policyholders via FastLoad)..."
echo "  Using: FL_pandc_party.fload"
echo "  Source: ${SEED_DATA_DIR}/party_seed.csv"

SCRIPT_DIR=$(dirname "$0")
$FLOAD_COMMAND < "${SCRIPT_DIR}/FL_pandc_party.fload"

ReturnCode=$?

if [ ${ReturnCode} -eq 0 ]
then
    echo "Step 3 completed: Party seed data loaded (10,500 policyholders)."
else
    echo "Step 3 FAILED (RC=${ReturnCode})"
    exit 1
fi

# --- Step 4: Load policies via MultiLoad ---
echo ""
echo "Step 4: Loading policy data (15,662 policies via MultiLoad)..."
echo "  Using: ML_pandc_policy.mld"
echo "  Source: ${SEED_DATA_DIR}/policy_seed.csv"

SCRIPT_DIR=$(dirname "$0")
$MLOAD_COMMAND < "${SCRIPT_DIR}/ML_pandc_policy.mld"

ReturnCode=$?

if [ ${ReturnCode} -eq 0 ]
then
    echo "Step 4 completed: Policy data loaded (15,662 policies)."
else
    echo "Step 4 FAILED (RC=${ReturnCode})"
    exit 1
fi

echo ""
echo "============================================================"
echo " P&C Policy Admin load complete."
echo " Parties:  10,500"
echo " Brokers:  50"
echo " Policies: 15,662"
echo "============================================================"
