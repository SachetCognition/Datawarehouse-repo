#!/usr/bin/env python3
"""
Generate deterministic synthetic P&C insurance seed data at scale.

Produces 10,000+ policyholders and proportional business-flow data.
All randomness is seeded for reproducibility across runs.
"""

import csv
import io
import os
import random
import string
from datetime import date, timedelta

SEED = 42
random.seed(SEED)

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                       "pandc-overlay", "seed-data")

# --- Reference data pools ---

UK_FIRST_NAMES_M = [
    "James","David","Michael","Robert","Andrew","Peter","Thomas","Daniel",
    "George","William","Richard","John","Edward","Mark","Paul","Stephen",
    "Christopher","Martin","Simon","Jonathan","Adam","Luke","Callum","Lewis",
    "Ryan","Nathan","Connor","Dylan","Harry","Oliver","Jack","Charlie",
    "Oscar","Leo","Alfie","Noah","Ethan","Jacob","Logan","Alexander",
    "Max","Samuel","Joseph","Henry","Benjamin","Matthew","Joshua","Liam",
    "Cameron","Finley","Archie","Sebastian","Theodore","Isaac","Arthur",
    "Freddie","Toby","Zachary","Reuben","Felix","Hugo","Stanley","Elliott",
    "Jasper","Louie","Harvey","Dexter","Albert","Rupert","Fraser","Angus",
    "Miles","Barnaby","Patrick","Stuart","Gareth","Owain","Iain","Hamish",
    "Craig","Douglas","Graham","Keith","Colin","Derek","Trevor","Malcolm",
    "Brian","Dennis","Alan","Ian","Roger","Terence","Cecil","Clive","Nigel",
    "Barry","Norman","Leslie","Ernest","Cyril","Reginald","Howard","Clifford",
]

UK_FIRST_NAMES_F = [
    "Sarah","Emma","Helen","Catherine","Laura","Rachel","Fiona","Victoria",
    "Margaret","Susan","Charlotte","Olivia","Amelia","Sophie","Emily","Grace",
    "Lily","Jessica","Hannah","Lucy","Eleanor","Alice","Mia","Ruby","Evie",
    "Poppy","Isla","Daisy","Molly","Ella","Chloe","Rosie","Amy","Katie",
    "Holly","Bethany","Natasha","Karen","Sharon","Tracy","Deborah","Dawn",
    "Julie","Wendy","Janice","Heather","Linda","Patricia","Sandra","Carol",
    "Diane","Christine","Gillian","Lesley","Pauline","Janet","Valerie",
    "Yvonne","Beverley","Denise","Brenda","Maureen","Marion","Irene",
    "Joyce","Audrey","Sheila","Doreen","Edith","Joan","Betty","Florence",
    "Gladys","Hilda","Ivy","Mabel","Norah","Olive","Pearl","Rita",
    "Vera","Winifred","Geraldine","Moira","Elspeth","Aileen","Rhona","Kirsty",
    "Catriona","Siobhan","Niamh","Aisling","Ffion","Angharad","Cerys","Megan",
]

UK_LAST_NAMES = [
    "Smith","Jones","Williams","Taylor","Brown","Davies","Wilson","Evans",
    "Thomas","Roberts","Johnson","Walker","Wright","Robinson","Thompson",
    "White","Hughes","Edwards","Green","Hall","Lewis","Harris","Clarke",
    "Patel","Jackson","Wood","Turner","Martin","Cooper","Hill","Ward",
    "Morris","Moore","Clark","King","Baker","Harrison","Morgan","Allen",
    "Young","James","Scott","Phillips","Mitchell","Carter","Collins","Stewart",
    "Murphy","Bell","Graham","Kelly","Cook","Richardson","Shaw","Campbell",
    "Price","Bennett","Brooks","Russell","Gray","Watson","Palmer","Lloyd",
    "Mills","Barnes","Knight","Adams","Marshall","Simpson","Ellis","Murray",
    "Dixon","Chapman","Rogers","Hunt","Henderson","Ross","Gibson","Gordon",
    "Hamilton","Grant","Wallace","Reid","Burns","MacDonald","Sinclair","MacLeod",
    "Fraser","Cameron","MacKenzie","Kerr","Crawford","Baxter","Ferguson","Boyd",
    "Pritchard","Rees","Griffiths","Vaughan","Parry","Bowen","Llewellyn","Rhys",
    "O'Brien","O'Neill","O'Sullivan","Gallagher","McCarthy","Kaur","Singh",
    "Khan","Ali","Ahmed","Hussain","Rahman","Begum","Chowdhury","Islam",
]

UK_STREETS = [
    "High Street","Church Lane","Mill Road","Park Avenue","Station Road",
    "London Road","Victoria Street","Manor Way","King Street","Queen Street",
    "Green Lane","The Crescent","Elm Close","Oak Drive","Birch Road",
    "Cedar Lane","Pine Street","Willow Way","Maple Drive","Ash Court",
    "Beech Crescent","Hazel Grove","Rowan Place","Larch Lane","Poplar Close",
    "Sycamore Road","Laurel Drive","Holly Terrace","Ivy Court","Yew Lane",
    "Chestnut Hill","Magnolia Avenue","Meadow Lane","Field View","Brook Road",
    "Spring Gardens","Hill Top","Valley Road","Orchard Way","Garden Close",
    "Bridge Street","Castle Road","Chapel Lane","Priory Road","Abbey Lane",
    "Grange Road","Farm Close","Barn Lane","Forge Lane","Well Lane",
    "Riverside","Lakeside","Hillside","Woodside","Brookside",
    "Moor Lane","Heath Road","Common Road","Forest Road","Grove Lane",
    "Church Road","School Lane","Cross Street","Market Place","The Square",
]

UK_CITIES = [
    ("London","Greater London","EC1A 1BB","SE"),
    ("London","Greater London","SW1A 2AA","SE"),
    ("London","Greater London","N1 9GU","SE"),
    ("London","Greater London","E14 5AB","SE"),
    ("London","Greater London","W1D 3AF","SE"),
    ("Manchester","Greater Manchester","M1 2AB","NW"),
    ("Manchester","Greater Manchester","M4 1HQ","NW"),
    ("Birmingham","West Midlands","B2 5QR","WM"),
    ("Birmingham","West Midlands","B1 1BB","WM"),
    ("Leeds","West Yorkshire","LS1 3EX","YH"),
    ("Leeds","West Yorkshire","LS2 7HY","YH"),
    ("Glasgow","Strathclyde","G1 1AA","SC"),
    ("Glasgow","Strathclyde","G2 4JR","SC"),
    ("Edinburgh","Lothian","EH1 1RE","SC"),
    ("Edinburgh","Lothian","EH3 9SP","SC"),
    ("Cardiff","South Glamorgan","CF10 2FE","WA"),
    ("Cardiff","South Glamorgan","CF24 0ED","WA"),
    ("Bristol","Avon","BS1 4DJ","SW"),
    ("Bristol","Avon","BS2 8QH","SW"),
    ("Liverpool","Merseyside","L1 8JQ","NW"),
    ("Sheffield","South Yorkshire","S1 2EL","YH"),
    ("Newcastle upon Tyne","Tyne and Wear","NE1 4AH","NE"),
    ("Nottingham","Nottinghamshire","NG1 5FT","EM"),
    ("Southampton","Hampshire","SO14 7FL","SE"),
    ("Brighton","East Sussex","BN1 1AE","SE"),
    ("Oxford","Oxfordshire","OX1 1BX","SE"),
    ("Cambridge","Cambridgeshire","CB2 1TN","EE"),
    ("Bath","Somerset","BA1 5CH","SW"),
    ("Exeter","Devon","EX1 1HN","SW"),
    ("Norwich","Norfolk","NR1 3DP","EE"),
    ("York","North Yorkshire","YO1 7HJ","YH"),
    ("Chester","Cheshire","CH1 2AN","NW"),
    ("Coventry","West Midlands","CV1 1FN","WM"),
    ("Leicester","Leicestershire","LE1 6RN","EM"),
    ("Derby","Derbyshire","DE1 2QQ","EM"),
    ("Plymouth","Devon","PL1 2EX","SW"),
    ("Swansea","West Glamorgan","SA1 3QQ","WA"),
    ("Aberdeen","Grampian","AB10 1AQ","SC"),
    ("Dundee","Tayside","DD1 4QB","SC"),
    ("Belfast","County Antrim","BT1 5GS","NI"),
    ("Inverness","Highland","IV1 1HG","SC"),
    ("Perth","Perthshire","PH1 5LU","SC"),
    ("Stirling","Stirlingshire","FK8 2ET","SC"),
    ("Ipswich","Suffolk","IP1 1DH","EE"),
    ("Peterborough","Cambridgeshire","PE1 1HF","EE"),
    ("Swindon","Wiltshire","SN1 1BD","SW"),
    ("Reading","Berkshire","RG1 1AZ","SE"),
    ("Milton Keynes","Buckinghamshire","MK9 2EA","SE"),
    ("Northampton","Northamptonshire","NN1 1ED","EM"),
    ("Worcester","Worcestershire","WR1 2ET","WM"),
    ("Gloucester","Gloucestershire","GL1 1TS","SW"),
    ("Cheltenham","Gloucestershire","GL50 1HN","SW"),
    ("Bournemouth","Dorset","BH1 1AA","SW"),
    ("Poole","Dorset","BH15 1BW","SW"),
    ("Colchester","Essex","CO1 1JA","EE"),
    ("Canterbury","Kent","CT1 2AU","SE"),
    ("Dover","Kent","CT16 1QH","SE"),
    ("Stoke-on-Trent","Staffordshire","ST1 1LZ","WM"),
    ("Wolverhampton","West Midlands","WV1 1ES","WM"),
    ("Blackpool","Lancashire","FY1 1AD","NW"),
    ("Lancaster","Lancashire","LA1 1RE","NW"),
    ("Carlisle","Cumbria","CA1 1QS","NW"),
    ("Middlesbrough","Cleveland","TS1 2AZ","NE"),
    ("Sunderland","Tyne and Wear","SR1 1PB","NE"),
    ("Durham","County Durham","DH1 3NJ","NE"),
    ("Hull","East Yorkshire","HU1 1NQ","YH"),
    ("Bradford","West Yorkshire","BD1 1HJ","YH"),
    ("Wakefield","West Yorkshire","WF1 1PQ","YH"),
    ("Huddersfield","West Yorkshire","HD1 2UD","YH"),
    ("Doncaster","South Yorkshire","DN1 1NH","YH"),
    ("Lincoln","Lincolnshire","LN1 3AE","EM"),
    ("Shrewsbury","Shropshire","SY1 1DY","WM"),
    ("Hereford","Herefordshire","HR1 2PX","WM"),
    ("Bangor","Gwynedd","LL57 1DQ","WA"),
    ("Wrexham","Clwyd","LL11 1AY","WA"),
    ("Newport","Gwent","NP20 1FW","WA"),
    ("Luton","Bedfordshire","LU1 2LJ","SE"),
    ("Watford","Hertfordshire","WD17 1HP","SE"),
    ("St Albans","Hertfordshire","AL1 1BU","SE"),
    ("Guildford","Surrey","GU1 3EH","SE"),
    ("Chelmsford","Essex","CM1 1JR","EE"),
    ("Maidstone","Kent","ME14 1XQ","SE"),
    ("Harrogate","North Yorkshire","HG1 1DE","YH"),
    ("Scarborough","North Yorkshire","YO11 1NR","YH"),
    ("Torquay","Devon","TQ1 1DD","SW"),
    ("Truro","Cornwall","TR1 2AF","SW"),
    ("Barnstaple","Devon","EX31 1EA","SW"),
    ("Taunton","Somerset","TA1 1RN","SW"),
    ("Salisbury","Wiltshire","SP1 1EJ","SW"),
    ("Winchester","Hampshire","SO23 9ES","SE"),
    ("Basingstoke","Hampshire","RG21 7QN","SE"),
    ("Aylesbury","Buckinghamshire","HP20 1UG","SE"),
    ("High Wycombe","Buckinghamshire","HP11 2AZ","SE"),
    ("Slough","Berkshire","SL1 1EL","SE"),
    ("Crawley","West Sussex","RH10 1HU","SE"),
    ("Worthing","West Sussex","BN11 1LJ","SE"),
    ("Eastbourne","East Sussex","BN21 4RJ","SE"),
    ("Hastings","East Sussex","TN34 1HE","SE"),
    ("Folkestone","Kent","CT20 1QD","SE"),
    ("Margate","Kent","CT9 1JD","SE"),
]

TITLES_M = ["Mr", "Dr"]
TITLES_F = ["Mrs", "Ms", "Miss", "Dr"]
GENDERS = {"M": UK_FIRST_NAMES_M, "F": UK_FIRST_NAMES_F}

PRODUCT_LINES = ["MOT", "HOM", "TRV", "PET"]
PRODUCT_WEIGHTS = [0.40, 0.30, 0.15, 0.15]  # Motor most common
CHANNELS = ["BRK", "PCW", "DIR", "AFF"]
CHANNEL_WEIGHTS = [0.35, 0.30, 0.20, 0.15]
POLICY_STATUSES = ["ACTIVE", "ACTIVE", "ACTIVE", "ACTIVE", "ACTIVE",
                   "ACTIVE", "ACTIVE", "LAPSED", "CANCELLED"]
PERIL_CODES = ["ACC", "THEFT", "FLOOD", "FIRE", "WS", "LIAB", "SUBSID",
               "ESCAPE", "STORM", "IMPACT"]
PERIL_WEIGHTS_MOT = [0.50, 0.15, 0.01, 0.02, 0.15, 0.10, 0.00, 0.00, 0.02, 0.05]
PERIL_WEIGHTS_HOM = [0.05, 0.15, 0.15, 0.10, 0.05, 0.05, 0.10, 0.20, 0.10, 0.05]
CLAIM_STATUSES = ["OPEN", "CLOSED", "CLOSED", "CLOSED", "VOID"]
FAULT_STATUSES = ["AT_FAULT", "AT_FAULT", "NON_FAULT", "SPLIT"]
TXN_TYPES = ["RESERVE", "PAYMENT", "RECOVERY", "EXPENSE"]
PAYMENT_METHODS = ["BACS", "BACS", "BACS", "CHEQUE", "CHAPS"]
BILLING_STATUSES_MONTHLY = ["CURRENT", "CURRENT", "CURRENT", "CURRENT", "ARREARS", "DEFAULT"]
FUEL_TYPES = ["PETROL", "DIESEL", "HYBRID", "ELECTRIC"]
FUEL_WEIGHTS = [0.40, 0.25, 0.25, 0.10]
PROPERTY_TYPES = ["DETACHED", "SEMI", "TERRACE", "FLAT", "BUNGALOW"]
PROPERTY_WEIGHTS = [0.15, 0.30, 0.25, 0.20, 0.10]
FLOOD_RISK = ["LOW", "LOW", "LOW", "MED", "MED", "HIGH"]

CAR_MAKES = [
    ("Ford", ["Fiesta","Focus","Puma","Kuga","Mondeo","EcoSport"], "08E-12E"),
    ("Vauxhall", ["Corsa","Astra","Mokka","Grandland","Insignia"], "06E-11E"),
    ("Volkswagen", ["Golf","Polo","T-Roc","Tiguan","Passat","ID.3"], "10E-18E"),
    ("BMW", ["1 Series","3 Series","X1","X3","5 Series","iX3"], "15E-25E"),
    ("Audi", ["A1","A3","A4","Q3","Q5","e-tron"], "14E-24E"),
    ("Toyota", ["Yaris","Corolla","C-HR","RAV4","Aygo X"], "03E-14E"),
    ("Nissan", ["Micra","Juke","Qashqai","Leaf","X-Trail"], "05E-15E"),
    ("Mercedes-Benz", ["A-Class","C-Class","GLA","GLC","E-Class"], "18E-28E"),
    ("Honda", ["Jazz","Civic","HR-V","CR-V","e:Ny1"], "07E-16E"),
    ("Kia", ["Picanto","Ceed","Sportage","Niro","EV6"], "04E-15E"),
    ("Hyundai", ["i10","i20","i30","Tucson","Kona","IONIQ 5"], "04E-15E"),
    ("Peugeot", ["208","308","2008","3008","e-208"], "06E-13E"),
    ("Renault", ["Clio","Captur","Megane","Kadjar","Zoe"], "05E-12E"),
    ("MINI", ["Hatch","Countryman","Clubman","Electric"], "12E-18E"),
    ("Skoda", ["Fabia","Octavia","Kamiq","Karoq","Superb"], "08E-14E"),
    ("Volvo", ["XC40","XC60","V40","S60","C40"], "16E-22E"),
    ("Mazda", ["2","3","CX-30","CX-5","MX-5"], "09E-15E"),
    ("Fiat", ["500","Panda","Tipo","500X","500e"], "03E-10E"),
    ("SEAT", ["Ibiza","Leon","Arona","Ateca","Tarraco"], "08E-14E"),
    ("Citroën", ["C3","C4","C5 Aircross","e-C4","Berlingo"], "05E-12E"),
    ("Land Rover", ["Defender","Discovery Sport","Range Rover Evoque","Freelander"], "22E-35E"),
    ("Jaguar", ["XE","XF","F-Pace","E-Pace","I-Pace"], "20E-30E"),
    ("Tesla", ["Model 3","Model Y","Model S","Model X"], "25E-40E"),
    ("MG", ["ZS","HS","5","4"], "06E-12E"),
    ("Dacia", ["Sandero","Duster","Jogger","Spring"], "03E-08E"),
]

BROKER_NAMES = [
    "Hastings Direct Broking","Swinton Group","Tesco Underwriting","Endsleigh Insurance",
    "AA Insurance Services","RAC Insurance","Direct Line for Business","Aviva Broker",
    "LV= Broker","Zurich Intermediary","Allianz Broker","RSA Broker",
    "AXA Partner","Admiral Group","esure Broking","Privilege Insurance",
    "Bell Insurance","Dial Direct","Elephant Insurance","1st Central",
    "Markerstudy Broking","ERS Insurance","NFU Mutual","Ecclesiastical",
    "Hiscox Broker","Chubb Partner","Markel Intermediary","Tokio Marine",
    "Sabre Insurance","KGM Underwriting","MCE Insurance","Carole Nash",
    "Bennetts Insurance","Devitt Insurance","Bikesure","The Insurance Emporium",
    "John Lewis Finance","M&S Insurance","Nationwide Insurance","Halifax Insurance",
    "Lloyds Banking Insurance","NatWest Insurance","Barclays Partner","HSBC Insurance",
    "Co-op Insurance","Post Office Insurance","Age UK Insurance","Saga Insurance",
    "Staysure Insurance","AllClear Insurance",
]
BROKER_TYPES = ["BROKER","BROKER","BROKER","AFFINITY","MGA"]

LOSS_DESCRIPTIONS_MOT = [
    "Rear-end collision at roundabout",
    "Side impact at T-junction",
    "Multi-vehicle pile-up on motorway",
    "Reversing collision in car park",
    "Vehicle stolen from driveway overnight",
    "Windscreen crack from stone chip",
    "Third-party personal injury claim",
    "Hit-and-run incident on dual carriageway",
    "Collision with deer on country road",
    "Aquaplaning in heavy rain on A-road",
    "Minor scrape in supermarket car park",
    "Theft of catalytic converter",
    "Vandalism to vehicle bodywork",
    "Write-off following head-on collision",
    "Bumper damage from low-speed impact",
    "Wing mirror clipped by passing vehicle",
    "Fire damage to engine bay",
    "Wheel damage from pothole",
    "Total loss following flood damage",
    "Hail damage to bonnet and roof",
]

LOSS_DESCRIPTIONS_HOM = [
    "Ground floor flooding due to storm",
    "Kitchen fire caused by faulty appliance",
    "Burglary - jewellery and electronics stolen",
    "Storm damage to roof tiles and guttering",
    "Escape of water from burst pipe",
    "Subsidence crack in external wall",
    "Impact damage from falling tree",
    "Malicious damage by intruder",
    "Accidental damage to glass patio doors",
    "Fire damage from electrical fault",
    "Theft from shed - tools and equipment",
    "Lightning strike damage to electrics",
    "Frozen pipe causing ceiling collapse",
    "Vandalism to garden fence and gate",
    "Flood damage to ground floor contents",
]

PAYEE_NAMES = [
    "AutoRepair Solutions Ltd","Bristol Auto Repairs Ltd","Merseyside Motors",
    "Glasgow Vehicle Repairs","Manchester Body Shop","Leeds Car Care",
    "Birmingham Panel Beaters","Sheffield Motor Works","Newcastle Auto Centre",
    "Cardiff Car Repairs","Edinburgh Bodywork Ltd","Liverpool Vehicle Services",
    "Enterprise Rent-A-Car","Hertz Vehicle Hire","Europcar UK",
    "Autoglass Ltd","National Windscreens","FloodDry Restoration Services",
    "Cardiff Fire Restoration Ltd","RoofRight Contractors","B&Q Building Supplies",
    "Travis Perkins Trade","Plumbing Solutions UK","ElectriFix Services",
    "Temporary Accommodation Services","Emergency Housing UK",
    "Loss Adjuster Services UK","Independent Assessors Ltd","Crawford & Company",
    "Sedgwick Claims Management","Medical Experts Panel","Rehabilitation Services UK",
    "Claimant Solicitors LLP","DWF Law","Kennedys Law LLP","DAC Beachcroft",
    "Locksmith Services 24/7","Security Systems Direct","Home Emergency Repairs",
    "Drainage Solutions Ltd","Tree Surgeons UK","Fencing Specialists Ltd",
    "Roofing Contractors Ltd","Damp Solutions UK","Structural Engineers Ltd",
]


def generate_ni_number(idx):
    """Generate a realistic-looking UK NI number."""
    prefix_chars = "ABCEGHJKLMNPRSTWXYZ"
    p1 = prefix_chars[(idx * 7 + 3) % len(prefix_chars)]
    p2 = prefix_chars[(idx * 13 + 11) % len(prefix_chars)]
    digits = f"{(idx * 97 + 12345) % 1000000:06d}"
    suffix = chr(65 + (idx % 4))  # A-D
    return f"{p1}{p2}{digits}{suffix}"


def generate_phone(idx):
    """Generate a UK mobile number."""
    return f"07{700 + (idx % 300):03d} {900000 + idx:06d}"


def generate_vrn(idx):
    """Generate a UK-style VRN."""
    letters1 = string.ascii_uppercase
    l1 = letters1[(idx * 3) % 26]
    l2 = letters1[(idx * 7 + 5) % 26]
    num = 10 + (idx % 70)
    l3 = letters1[(idx * 11 + 2) % 26]
    l4 = letters1[(idx * 17 + 9) % 26]
    l5 = letters1[(idx * 23 + 13) % 26]
    return f"{l1}{l2}{num} {l3}{l4}{l5}"


def generate_postcode(base_postcode, idx):
    """Generate a variant postcode based on a base."""
    parts = base_postcode.split(" ")
    if len(parts) == 2:
        outward = parts[0]
        num = (idx % 9) + 1
        letters = string.ascii_uppercase
        l1 = letters[(idx * 3) % 26]
        l2 = letters[(idx * 7 + 5) % 26]
        return f"{outward} {num}{l1}{l2}"
    return base_postcode


def weighted_choice(items, weights):
    return random.choices(items, weights=weights, k=1)[0]


def write_csv(filename, header, rows):
    path = os.path.join(OUT_DIR, filename)
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"  {filename}: {len(rows)} rows")


def main():
    NUM_PARTIES = 10500
    NUM_BROKERS = 50
    # Ratios
    POLICIES_PER_PARTY = 1.5  # avg
    CLAIM_RATE = 0.30  # 30% of policies have a claim
    TXNS_PER_CLAIM = 3.0  # avg

    print(f"Generating {NUM_PARTIES} policyholders + business flows...")

    # ========== 1. BROKERS ==========
    broker_rows = []
    for i in range(NUM_BROKERS):
        bk = 300001 + i
        code = f"BRK-{i+1:03d}"
        name = BROKER_NAMES[i % len(BROKER_NAMES)]
        if i >= len(BROKER_NAMES):
            name = f"{name} ({i // len(BROKER_NAMES) + 1})"
        btype = random.choice(BROKER_TYPES)
        fca = f"FCA-{300000 + i * 17 + 7:06d}"
        comm = round(random.uniform(8.0, 18.0), 2)
        active = "Y" if random.random() < 0.92 else "N"
        broker_rows.append([bk, code, name, btype, fca, comm, active])

    active_broker_keys = [r[0] for r in broker_rows if r[6] == "Y"]

    # ========== 2. PARTIES ==========
    party_rows = []
    for i in range(NUM_PARTIES):
        pk = 100001 + i
        pref = f"AGS-{i+1:07d}"
        ni = generate_ni_number(i)
        gender = "M" if random.random() < 0.52 else "F"
        if gender == "M":
            first = random.choice(UK_FIRST_NAMES_M)
            title = random.choice(TITLES_M)
        else:
            first = random.choice(UK_FIRST_NAMES_F)
            title = random.choice(TITLES_F)
        last = random.choice(UK_LAST_NAMES)
        # DOB: 18-85 years old relative to 2024-01-01
        age_days = random.randint(18 * 365, 85 * 365)
        dob = date(2024, 1, 1) - timedelta(days=age_days)
        email = f"{first[0].lower()}.{last.lower()}{i % 100:02d}@example.co.uk"
        phone = generate_phone(i)
        city_info = UK_CITIES[i % len(UK_CITIES)]
        house_num = random.randint(1, 150)
        street = random.choice(UK_STREETS)
        addr1 = f"{house_num} {street}"
        addr2 = ""
        city = city_info[0]
        county = city_info[1]
        postcode = generate_postcode(city_info[2], i)
        party_rows.append([
            pk, pref, ni, title, first, last, dob.isoformat(), gender,
            email, phone, addr1, addr2, city, county, postcode, "GB"
        ])

    # ========== 3. POLICIES ==========
    policy_rows = []
    policy_key = 200001
    party_policies = {}  # party_key -> list of (policy_key, product_line_code)

    for i in range(NUM_PARTIES):
        pk = 100001 + i
        # Most people have 1 policy; some have 2-3
        num_pols = random.choices([1, 2, 3], weights=[0.60, 0.30, 0.10], k=1)[0]
        products_used = set()
        for _ in range(num_pols):
            prod = weighted_choice(PRODUCT_LINES, PRODUCT_WEIGHTS)
            # Avoid duplicate product for same person (mostly)
            attempts = 0
            while prod in products_used and attempts < 5:
                prod = weighted_choice(PRODUCT_LINES, PRODUCT_WEIGHTS)
                attempts += 1
            products_used.add(prod)

            channel = weighted_choice(CHANNELS, CHANNEL_WEIGHTS)
            broker_key = ""
            if channel in ("BRK", "AFF"):
                broker_key = random.choice(active_broker_keys)

            # Inception date: spread across 2022-2024
            inception = date(2022, 1, 1) + timedelta(days=random.randint(0, 730))
            expiry = inception + timedelta(days=365)
            renewal_count = random.randint(0, 8)
            status = random.choice(POLICY_STATUSES)

            if prod == "MOT":
                annual_prem = round(random.uniform(250, 1800), 2)
            elif prod == "HOM":
                annual_prem = round(random.uniform(150, 800), 2)
            elif prod == "TRV":
                annual_prem = round(random.uniform(40, 250), 2)
            else:  # PET
                annual_prem = round(random.uniform(80, 450), 2)

            ipt = round(annual_prem * 0.12, 2)
            uw_year = inception.year
            pol_num = f"POL-{inception.month:02d}{inception.year % 100:02d}-{policy_key - 200000:06d}"

            policy_rows.append([
                policy_key, pol_num, pk, prod, inception.isoformat(),
                expiry.isoformat(), renewal_count, status, channel,
                broker_key, annual_prem, ipt, uw_year
            ])
            if pk not in party_policies:
                party_policies[pk] = []
            party_policies[pk].append((policy_key, prod))
            policy_key += 1

    # ========== 4. VEHICLES (for MOT policies) ==========
    vehicle_rows = []
    vehicle_key = 600001
    mot_policies = [(r[0], r[2]) for r in policy_rows if r[3] == "MOT"]

    for pol_key, party_key in mot_policies:
        make_info = random.choice(CAR_MAKES)
        make = make_info[0]
        model = random.choice(make_info[1])
        year = random.randint(2010, 2024)
        abi_range = make_info[2].split("-")
        abi_code = f"{random.randint(int(abi_range[0][:2]), int(abi_range[1][:2]))}E"
        engine_cc = random.choice([999, 1198, 1398, 1498, 1598, 1798, 1984, 1995, 2143, 2497, 2979, 0])
        if engine_cc == 0:
            fuel = "ELECTRIC"
            engine_cc = 0
        else:
            fuel = weighted_choice(FUEL_TYPES, FUEL_WEIGHTS)
            if fuel == "ELECTRIC":
                engine_cc = 0
        value = round(random.uniform(2000, 65000), 2)
        vrn = generate_vrn(vehicle_key - 600001)

        vehicle_rows.append([
            vehicle_key, pol_key, vrn, make, model, year, abi_code,
            engine_cc, fuel, value, party_key
        ])
        vehicle_key += 1

    # ========== 5. PROPERTIES (for HOM policies) ==========
    property_rows = []
    property_key = 700001
    hom_policies = [(r[0], r[2]) for r in policy_rows if r[3] == "HOM"]

    for pol_key, party_key in hom_policies:
        # Find the party's address
        party_idx = party_key - 100001
        party = party_rows[party_idx]
        addr1 = party[10]
        postcode = party[14]
        prop_type = weighted_choice(PROPERTY_TYPES, PROPERTY_WEIGHTS)
        year_built = random.randint(1850, 2023)
        bedrooms = random.randint(1, 6)
        rebuild = round(random.uniform(80000, 500000), 2)
        contents = round(random.uniform(15000, 100000), 2)
        flood = random.choice(FLOOD_RISK)

        property_rows.append([
            property_key, pol_key, addr1, postcode, prop_type,
            year_built, bedrooms, rebuild, contents, flood
        ])
        property_key += 1

    # ========== 6. CLAIMS ==========
    claim_rows = []
    claim_key = 400001
    claimable_policies = [(r[0], r[2], r[3]) for r in policy_rows
                          if r[7] != "CANCELLED"]  # not cancelled

    num_claims = int(len(claimable_policies) * CLAIM_RATE)
    claim_policies = random.sample(claimable_policies, min(num_claims, len(claimable_policies)))

    for pol_key, party_key, prod in claim_policies:
        # Find policy inception for date range
        pol_row = next(r for r in policy_rows if r[0] == pol_key)
        inception = date.fromisoformat(pol_row[4])
        # Loss date: inception to inception + 365
        days_after = random.randint(0, 364)
        date_of_loss = inception + timedelta(days=days_after)
        date_reported = date_of_loss + timedelta(days=random.randint(0, 5))

        if prod == "MOT":
            peril = weighted_choice(PERIL_CODES, PERIL_WEIGHTS_MOT)
            desc = random.choice(LOSS_DESCRIPTIONS_MOT)
        elif prod == "HOM":
            peril = weighted_choice(PERIL_CODES, PERIL_WEIGHTS_HOM)
            desc = random.choice(LOSS_DESCRIPTIONS_HOM)
        else:
            peril = random.choice(["ACC", "THEFT", "LIAB"])
            desc = "Claim under policy terms"

        status = random.choice(CLAIM_STATUSES)
        fault = random.choice(FAULT_STATUSES)

        if peril in ("ACC", "THEFT", "FIRE", "FLOOD", "SUBSID"):
            incurred = round(random.uniform(500, 50000), 2)
        elif peril in ("WS",):
            incurred = round(random.uniform(100, 500), 2)
        elif peril == "LIAB":
            incurred = round(random.uniform(1000, 100000), 2)
        else:
            incurred = round(random.uniform(200, 20000), 2)

        if status == "VOID":
            incurred = 0.00

        claim_rows.append([
            claim_key, f"CLM-{claim_key - 400000:06d}", pol_key, party_key,
            peril, date_of_loss.isoformat(), date_reported.isoformat(),
            status, desc, incurred, fault
        ])
        claim_key += 1

    # ========== 7. CLAIM TRANSACTIONS ==========
    txn_rows = []
    txn_key = 500001

    for claim in claim_rows:
        ck = claim[0]
        claim_status = claim[7]
        incurred = claim[9]
        date_reported = date.fromisoformat(claim[6])

        if claim_status == "VOID":
            continue

        # Always start with a RESERVE
        txn_rows.append([
            txn_key, ck, "RESERVE", date_reported.isoformat(),
            round(incurred * random.uniform(1.0, 1.5), 2), "", ""
        ])
        txn_key += 1

        if claim_status in ("CLOSED", "OPEN"):
            # 1-3 payment transactions
            num_payments = random.randint(1, 3)
            remaining = incurred
            for j in range(num_payments):
                pay_date = date_reported + timedelta(days=random.randint(14, 180))
                if j == num_payments - 1:
                    pay_amt = remaining
                else:
                    pay_amt = round(remaining * random.uniform(0.3, 0.7), 2)
                    remaining -= pay_amt
                payee = random.choice(PAYEE_NAMES)
                method = random.choice(PAYMENT_METHODS)
                txn_rows.append([
                    txn_key, ck, "PAYMENT", pay_date.isoformat(),
                    round(pay_amt, 2), payee, method
                ])
                txn_key += 1

            # 30% chance of an expense
            if random.random() < 0.30:
                exp_date = date_reported + timedelta(days=random.randint(5, 30))
                exp_amt = round(random.uniform(200, 3000), 2)
                txn_rows.append([
                    txn_key, ck, "EXPENSE", exp_date.isoformat(),
                    exp_amt, random.choice(PAYEE_NAMES[:10]), "BACS"
                ])
                txn_key += 1

            # 15% chance of a recovery (non-fault)
            if claim[10] == "NON_FAULT" and random.random() < 0.50:
                rec_date = date_reported + timedelta(days=random.randint(60, 300))
                rec_amt = round(-incurred * random.uniform(0.5, 1.0), 2)
                txn_rows.append([
                    txn_key, ck, "RECOVERY", rec_date.isoformat(),
                    rec_amt, "Third Party Insurer", "BACS"
                ])
                txn_key += 1

    # ========== 8. BILLING ACCOUNTS ==========
    billing_rows = []
    billing_key = 800001

    for pol in policy_rows:
        pol_key = pol[0]
        party_key = pol[2]
        annual = pol[10]
        ipt = pol[11]
        total = round(annual + ipt, 2)

        plan = random.choices(["MONTHLY", "ANNUAL"], weights=[0.65, 0.35], k=1)[0]
        if plan == "ANNUAL":
            deposit = total
            instalment_amt = 0.00
            num_inst = 1
            status = "PAID_UP"
            dd_ref = ""
        else:
            deposit = round(total * 0.10, 2)
            instalment_amt = round((total - deposit) / 11, 2)
            num_inst = 11
            status = random.choice(BILLING_STATUSES_MONTHLY)
            inception = date.fromisoformat(pol[4])
            dd_ref = f"DDM-{inception.isoformat().replace('-','')}-{pol_key - 200000:06d}"

        billing_rows.append([
            billing_key, pol_key, party_key, plan, total, deposit,
            instalment_amt, num_inst, status, dd_ref
        ])
        billing_key += 1

    # ========== 9. INSTALMENTS (sample — monthly plans only) ==========
    instalment_rows = []
    instalment_key = 900001

    monthly_billings = [b for b in billing_rows if b[3] == "MONTHLY"]
    # Generate instalments for a sample (all of them but cap detail)
    for bill in monthly_billings:
        bk = bill[0]
        pol_key = bill[1]
        amt = bill[6]
        num_inst = bill[7]
        status = bill[8]

        # Find policy inception
        pol_row = next(r for r in policy_rows if r[0] == pol_key)
        inception = date.fromisoformat(pol_row[4])

        paid_count = num_inst
        if status == "ARREARS":
            paid_count = random.randint(max(0, num_inst - 3), num_inst - 1)
        elif status == "DEFAULT":
            paid_count = random.randint(0, max(0, num_inst - 4))

        for j in range(num_inst):
            due = inception + timedelta(days=30 * (j + 1))
            if j < paid_count:
                paid_date = due + timedelta(days=random.randint(-1, 2))
                inst_status = "PAID"
                amt_paid = amt
            elif j == paid_count and status in ("ARREARS", "DEFAULT"):
                inst_status = "MISSED"
                amt_paid = 0.00
                paid_date = None
            else:
                inst_status = "PENDING"
                amt_paid = 0.00
                paid_date = None

            instalment_rows.append([
                instalment_key, bk, j + 1, due.isoformat(), amt,
                amt_paid, paid_date.isoformat() if paid_date else "",
                inst_status
            ])
            instalment_key += 1

    # ========== WRITE ALL CSVs ==========
    os.makedirs(OUT_DIR, exist_ok=True)
    print(f"\nWriting to {OUT_DIR}:")

    write_csv("party_seed.csv",
              ["PARTY_KEY","PARTY_REF","NI_NUMBER","TITLE","FIRST_NAME","LAST_NAME",
               "DATE_OF_BIRTH","GENDER","EMAIL","PHONE","ADDRESS_LINE_1","ADDRESS_LINE_2",
               "CITY","COUNTY","POSTCODE","COUNTRY"],
              party_rows)

    write_csv("broker_seed.csv",
              ["BROKER_KEY","BROKER_CODE","BROKER_NAME","BROKER_TYPE","FCA_NUMBER",
               "COMMISSION_RATE","ACTIVE_FLAG"],
              broker_rows)

    write_csv("policy_seed.csv",
              ["POLICY_KEY","POLICY_NUMBER","PARTY_KEY","PRODUCT_LINE_CODE",
               "INCEPTION_DATE","EXPIRY_DATE","RENEWAL_COUNT","STATUS",
               "CHANNEL_CODE","BROKER_KEY","ANNUAL_PREMIUM","IPT_AMOUNT",
               "UNDERWRITING_YEAR"],
              policy_rows)

    write_csv("vehicle_seed.csv",
              ["VEHICLE_KEY","POLICY_KEY","VRN","MAKE","MODEL","YEAR_OF_MANUFACTURE",
               "ABI_CODE","ENGINE_CC","FUEL_TYPE","ESTIMATED_VALUE","KEEPER_PARTY_KEY"],
              vehicle_rows)

    write_csv("property_seed.csv",
              ["PROPERTY_KEY","POLICY_KEY","ADDRESS_LINE_1","POSTCODE","PROPERTY_TYPE",
               "YEAR_BUILT","NUM_BEDROOMS","REBUILD_VALUE","CONTENTS_VALUE","FLOOD_RISK_BAND"],
              property_rows)

    write_csv("claim_seed.csv",
              ["CLAIM_KEY","CLAIM_NUMBER","POLICY_KEY","PARTY_KEY","PERIL_CODE",
               "DATE_OF_LOSS","DATE_REPORTED","CLAIM_STATUS","LOSS_DESCRIPTION",
               "TOTAL_INCURRED","FAULT_STATUS"],
              claim_rows)

    write_csv("claim_transaction_seed.csv",
              ["TXN_KEY","CLAIM_KEY","TXN_TYPE","TXN_DATE","TXN_AMOUNT",
               "PAYEE_NAME","PAYMENT_METHOD"],
              txn_rows)

    write_csv("billing_seed.csv",
              ["BILLING_ACCOUNT_KEY","POLICY_KEY","PARTY_KEY","PAYMENT_PLAN",
               "TOTAL_PREMIUM","DEPOSIT_AMOUNT","INSTALMENT_AMOUNT",
               "NUM_INSTALMENTS","BILLING_STATUS","DD_MANDATE_REF"],
              billing_rows)

    write_csv("instalment_seed.csv",
              ["INSTALMENT_KEY","BILLING_ACCOUNT_KEY","INSTALMENT_NUMBER",
               "DUE_DATE","AMOUNT_DUE","AMOUNT_PAID","PAID_DATE","STATUS"],
              instalment_rows)

    # Print summary
    print(f"\n=== SUMMARY ===")
    print(f"  Parties:            {len(party_rows):,}")
    print(f"  Brokers:            {len(broker_rows):,}")
    print(f"  Policies:           {len(policy_rows):,}")
    print(f"  Vehicles (Motor):   {len(vehicle_rows):,}")
    print(f"  Properties (Home):  {len(property_rows):,}")
    print(f"  Claims:             {len(claim_rows):,}")
    print(f"  Claim Transactions: {len(txn_rows):,}")
    print(f"  Billing Accounts:   {len(billing_rows):,}")
    print(f"  Instalments:        {len(instalment_rows):,}")

    # Cross-division distribution info
    all_party_keys = set(r[0] for r in party_rows)
    # Teradata: all
    td_keys = all_party_keys
    # Oracle: ~75%
    ora_keys = set(random.sample(sorted(all_party_keys), int(len(all_party_keys) * 0.75)))
    # SQL Server: ~50%
    ss_keys = set(random.sample(sorted(all_party_keys), int(len(all_party_keys) * 0.50)))
    # TPC-DS: ~30%
    tpc_keys = set(random.sample(sorted(all_party_keys), int(len(all_party_keys) * 0.30)))

    all_four = td_keys & ora_keys & ss_keys & tpc_keys
    three = len([k for k in all_party_keys
                 if sum([k in td_keys, k in ora_keys, k in ss_keys, k in tpc_keys]) == 3])
    two = len([k for k in all_party_keys
               if sum([k in td_keys, k in ora_keys, k in ss_keys, k in tpc_keys]) == 2])
    one = len([k for k in all_party_keys
               if sum([k in td_keys, k in ora_keys, k in ss_keys, k in tpc_keys]) == 1])

    print(f"\n=== CROSS-DIVISION DISTRIBUTION ===")
    print(f"  Teradata (all):   {len(td_keys):,}")
    print(f"  Oracle (~75%):    {len(ora_keys):,}")
    print(f"  SQL Server (~50%): {len(ss_keys):,}")
    print(f"  TPC-DS (~30%):    {len(tpc_keys):,}")
    print(f"  In all 4:         {len(all_four):,}")
    print(f"  In exactly 3:     {three:,}")
    print(f"  In exactly 2:     {two:,}")
    print(f"  In exactly 1:     {one:,}")

    # Write division distribution file for documentation
    dist_path = os.path.join(OUT_DIR, "division_distribution.csv")
    with open(dist_path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["PARTY_KEY", "TERADATA", "ORACLE", "SQLSERVER", "TPCDS"])
        for pk in sorted(all_party_keys):
            w.writerow([
                pk,
                "Y" if pk in td_keys else "N",
                "Y" if pk in ora_keys else "N",
                "Y" if pk in ss_keys else "N",
                "Y" if pk in tpc_keys else "N",
            ])
    print(f"\n  division_distribution.csv: {len(all_party_keys)} rows")


if __name__ == "__main__":
    main()
