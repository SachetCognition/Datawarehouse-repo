#!/usr/bin/env python3
"""
Generate deterministic synthetic seed data for the InsureCompare digital
insurance comparison platform.

Produces 15,000 customers (with ~2,100 overlapping the P&C estate),
30 panel providers, 25 affiliates, 40 campaigns, and proportional
quote/conversion/session/event/reward/review data.

All randomness is seeded for reproducibility across runs.
"""

import csv
import os
import random
import string
import uuid
from datetime import date, datetime, timedelta

SEED = 43  # Different seed from P&C generator (SEED=42) for distinct data
random.seed(SEED)

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "seed-data")

# --- Reference data pools ---

UK_FIRST_NAMES_M = [
    "James", "Oliver", "Harry", "Jack", "Charlie", "Oscar", "Leo", "Alfie",
    "Noah", "Ethan", "Jacob", "Logan", "Alexander", "Max", "Samuel", "Joseph",
    "Henry", "Benjamin", "Matthew", "Joshua", "Liam", "Cameron", "Finley",
    "Archie", "Sebastian", "Theodore", "Isaac", "Arthur", "Freddie", "Toby",
    "Zachary", "Reuben", "Felix", "Hugo", "Elliott", "Jasper", "Harvey",
    "Dexter", "Rupert", "Fraser", "Angus", "Miles", "Patrick", "Ryan",
    "Nathan", "Connor", "Dylan", "Callum", "Lewis", "Adam", "Luke",
    "Daniel", "David", "Michael", "Robert", "Andrew", "Peter", "Thomas",
    "George", "William", "Richard", "Mark", "Paul", "Stephen",
    "Christopher", "Martin", "Simon", "Jonathan", "Craig", "Douglas",
    "Graham", "Keith", "Colin", "Stuart", "Gareth", "Hamish", "Iain",
]

UK_FIRST_NAMES_F = [
    "Olivia", "Amelia", "Sophie", "Emily", "Grace", "Lily", "Jessica",
    "Hannah", "Lucy", "Eleanor", "Alice", "Mia", "Ruby", "Evie", "Poppy",
    "Isla", "Daisy", "Molly", "Ella", "Chloe", "Rosie", "Amy", "Katie",
    "Holly", "Bethany", "Charlotte", "Emma", "Sarah", "Helen", "Laura",
    "Rachel", "Fiona", "Victoria", "Catherine", "Margaret", "Natasha",
    "Karen", "Sharon", "Tracy", "Julie", "Dawn", "Wendy", "Heather",
    "Kirsty", "Catriona", "Siobhan", "Niamh", "Aisling", "Ffion",
    "Angharad", "Cerys", "Megan", "Rhona", "Elspeth", "Moira",
]

UK_LAST_NAMES = [
    "Smith", "Jones", "Williams", "Taylor", "Brown", "Davies", "Wilson",
    "Evans", "Thomas", "Roberts", "Johnson", "Walker", "Wright", "Robinson",
    "Thompson", "White", "Hughes", "Edwards", "Green", "Hall", "Lewis",
    "Harris", "Clarke", "Patel", "Jackson", "Wood", "Turner", "Martin",
    "Cooper", "Hill", "Ward", "Morris", "Moore", "Clark", "King", "Baker",
    "Harrison", "Morgan", "Allen", "Young", "James", "Scott", "Phillips",
    "Mitchell", "Carter", "Collins", "Stewart", "Murphy", "Bell", "Graham",
    "Kelly", "Cook", "Richardson", "Shaw", "Campbell", "Price", "Bennett",
    "Brooks", "Russell", "Gray", "Watson", "Palmer", "Lloyd", "Mills",
    "Barnes", "Knight", "Adams", "Marshall", "Simpson", "Ellis", "Murray",
    "Dixon", "Chapman", "Rogers", "Hunt", "Henderson", "Ross", "Gibson",
    "Gordon", "Hamilton", "Grant", "Wallace", "Reid", "Burns", "MacDonald",
    "Sinclair", "Fraser", "Cameron", "MacKenzie", "Kerr", "Crawford",
    "Ferguson", "Boyd", "Pritchard", "Rees", "Griffiths", "Vaughan",
    "Parry", "Bowen", "Llewellyn", "Kaur", "Singh", "Khan", "Ali",
    "Ahmed", "Hussain", "Rahman", "Begum", "Chowdhury",
]

UK_CITIES = [
    ("London", "EC1A"), ("London", "SW1A"), ("London", "N1"),
    ("London", "E14"), ("London", "W1D"), ("London", "SE1"),
    ("Manchester", "M1"), ("Manchester", "M4"), ("Birmingham", "B2"),
    ("Birmingham", "B1"), ("Leeds", "LS1"), ("Leeds", "LS2"),
    ("Glasgow", "G1"), ("Edinburgh", "EH1"), ("Cardiff", "CF10"),
    ("Bristol", "BS1"), ("Liverpool", "L1"), ("Sheffield", "S1"),
    ("Newcastle upon Tyne", "NE1"), ("Nottingham", "NG1"),
    ("Southampton", "SO14"), ("Brighton", "BN1"), ("Oxford", "OX1"),
    ("Cambridge", "CB2"), ("Bath", "BA1"), ("Exeter", "EX1"),
    ("Norwich", "NR1"), ("York", "YO1"), ("Chester", "CH1"),
    ("Coventry", "CV1"), ("Leicester", "LE1"), ("Derby", "DE1"),
    ("Plymouth", "PL1"), ("Swansea", "SA1"), ("Aberdeen", "AB10"),
    ("Dundee", "DD1"), ("Belfast", "BT1"), ("Reading", "RG1"),
    ("Milton Keynes", "MK9"), ("Chelmsford", "CM1"), ("Guildford", "GU1"),
    ("Canterbury", "CT1"), ("Bournemouth", "BH1"), ("Colchester", "CO1"),
    ("Swindon", "SN1"), ("Luton", "LU1"), ("Watford", "WD17"),
    ("Crawley", "RH10"), ("Worthing", "BN11"), ("Eastbourne", "BN21"),
]

REGIONS = {
    "EC1A": "SE", "SW1A": "SE", "N1": "SE", "E14": "SE", "W1D": "SE",
    "SE1": "SE", "M1": "NW", "M4": "NW", "B2": "WM", "B1": "WM",
    "LS1": "YH", "LS2": "YH", "G1": "SC", "EH1": "SC", "CF10": "WA",
    "BS1": "SW", "L1": "NW", "S1": "YH", "NE1": "NE", "NG1": "EM",
    "SO14": "SE", "BN1": "SE", "OX1": "SE", "CB2": "EE", "BA1": "SW",
    "EX1": "SW", "NR1": "EE", "YO1": "YH", "CH1": "NW", "CV1": "WM",
    "LE1": "EM", "DE1": "EM", "PL1": "SW", "SA1": "WA", "AB10": "SC",
    "DD1": "SC", "BT1": "NI", "RG1": "SE", "MK9": "SE", "CM1": "EE",
    "GU1": "SE", "CT1": "SE", "BH1": "SW", "CO1": "EE", "SN1": "SW",
    "LU1": "SE", "WD17": "SE", "RH10": "SE", "BN11": "SE", "BN21": "SE",
}

AUTH_METHODS = ["EMAIL", "GOOGLE", "APPLE", "FACEBOOK"]
AUTH_WEIGHTS = [0.40, 0.30, 0.20, 0.10]
APP_PLATFORMS = ["WEB", "IOS", "ANDROID"]
APP_WEIGHTS = [0.45, 0.30, 0.25]
LOYALTY_TIERS = ["BRONZE", "SILVER", "GOLD", "PLATINUM"]
LOYALTY_WEIGHTS = [0.50, 0.30, 0.15, 0.05]

PRODUCT_LINES = ["MOT", "HOM", "TRV", "PET"]
PRODUCT_WEIGHTS = [0.45, 0.30, 0.15, 0.10]

DEVICE_TYPES = ["MOBILE", "TABLET", "DESKTOP"]
DEVICE_WEIGHTS = [0.55, 0.10, 0.35]
BROWSERS = ["Chrome", "Safari", "Firefox", "Edge", "App", "Samsung Internet"]
BROWSER_WEIGHTS = [0.40, 0.25, 0.10, 0.05, 0.15, 0.05]
OS_LIST = ["iOS", "Android", "Windows", "macOS"]
OS_WEIGHTS = [0.30, 0.25, 0.30, 0.15]
RESOLUTIONS = ["375x812", "414x896", "390x844", "360x780", "1920x1080",
               "1440x900", "1366x768", "2560x1440", "768x1024", "1024x768"]

UTM_SOURCES = ["google", "facebook", "instagram", "tiktok", "email",
               "direct", "referral", "bing", "twitter", "affiliate"]
UTM_WEIGHTS = [0.25, 0.15, 0.10, 0.08, 0.12, 0.10, 0.08, 0.04, 0.03, 0.05]
UTM_MEDIUMS = ["cpc", "organic", "social", "email", "display", "referral", "push"]
REFERRAL_SOURCES = ["ORGANIC", "GOOGLE_ADS", "SOCIAL", "EMAIL", "AFFILIATE"]
REFERRAL_WEIGHTS = [0.30, 0.25, 0.15, 0.15, 0.15]

COVER_LEVELS = ["THIRD_PARTY", "TP_FIRE_THEFT", "COMPREHENSIVE"]
COVER_WEIGHTS = [0.15, 0.25, 0.60]
QUOTE_STATUSES = ["QUOTED", "QUOTED", "QUOTED", "QUOTED", "DECLINED", "ERROR", "REFERRED"]
PAYMENT_METHODS = ["CARD", "DD_MONTHLY", "PAYPAL", "APPLE_PAY"]
PAYMENT_WEIGHTS = [0.35, 0.35, 0.15, 0.15]

REWARD_TYPES = ["CASHBACK", "REFERRAL_BONUS", "LOYALTY_CREDIT", "WELCOME"]
REWARD_WEIGHTS = [0.40, 0.20, 0.25, 0.15]

CAMPAIGN_TYPES = ["EMAIL", "PUSH", "SMS", "IN_APP", "SOCIAL"]
CAMPAIGN_CHANNELS = ["GOOGLE", "FACEBOOK", "INSTAGRAM", "TIKTOK", "EMAIL", "PUSH"]
TARGET_SEGMENTS = ["MILLENNIALS", "GENZ", "RENEWAL", "LAPSED", "CROSS_SELL",
                   "HIGH_VALUE", "NEW_DRIVER", "FIRST_HOME"]

LANDING_PAGES = [
    "/", "/motor-insurance", "/home-insurance", "/travel-insurance",
    "/pet-insurance", "/compare", "/get-quote", "/results",
    "/about-us", "/reviews", "/cashback", "/refer-a-friend",
    "/blog/cheapest-car-insurance", "/blog/home-insurance-guide",
    "/blog/young-driver-tips", "/app-download", "/login", "/account",
    "/renewal", "/help", "/contact", "/faq",
]

PAGE_PATHS = LANDING_PAGES + [
    "/quote/step-1", "/quote/step-2", "/quote/step-3", "/quote/step-4",
    "/quote/step-5", "/results/filter", "/results/sort-by-price",
    "/results/compare", "/provider/details", "/checkout",
    "/checkout/payment", "/checkout/confirmation", "/account/policies",
    "/account/rewards", "/account/settings", "/account/notifications",
]

EVENT_TYPES = ["PAGE_VIEW", "CLICK", "SCROLL", "FORM_SUBMIT", "CTA_CLICK",
               "FILTER_CHANGE", "SORT_CHANGE", "COMPARE_ADD", "COMPARE_REMOVE"]

PROVIDER_NAMES = [
    "Aviva Insurance", "Direct Line Group", "Admiral Group", "AXA UK",
    "Zurich Insurance UK", "Allianz UK", "RSA Insurance", "LV= Insurance",
    "esure Group", "Hastings Direct", "Privilege Insurance", "1st Central",
    "Markerstudy Group", "Sabre Insurance", "ERS Insurance", "NFU Mutual",
    "Ecclesiastical Insurance", "Hiscox UK", "Chubb UK", "Markel UK",
    "Tokio Marine Kiln", "QBE Insurance", "Covea Insurance", "Ageas UK",
    "AA Insurance", "RAC Insurance", "Saga Insurance", "Staysure",
    "AllClear Insurance", "By Miles",
]

PROVIDER_TYPES = ["INSURER", "INSURER", "INSURER", "INSURER", "MGA", "LLOYD_SYNDICATE"]

AFFILIATE_NAMES = [
    "MoneySavingExpert", "Which? Insurance", "Confused.com Partnerships",
    "TopCashback Insurance", "Quidco Insurance", "NerdWallet UK",
    "The Money Edit", "Forbes Advisor UK", "Finder UK", "Bankrate UK",
    "Insurance Choice", "Bought By Many Partners", "Simply Business Affiliate",
    "Uswitch Insurance", "Money.co.uk", "CompareNI", "GoCompare Partners",
    "Quotezone Affiliates", "PolicyExpert Partners", "Moneyfacts Insurance",
    "The Telegraph Insurance", "The Guardian Money", "BBC Good Food Partners",
    "Mumsnet Deals", "StudentBeans Insurance",
]
AFFILIATE_TYPES = ["BLOG", "COMPARISON", "CASHBACK", "INFLUENCER", "FINTECH"]
AFFILIATE_TYPE_WEIGHTS = [0.25, 0.30, 0.20, 0.10, 0.15]

CAR_MAKES = [
    ("Ford", ["Fiesta", "Focus", "Puma", "Kuga"]),
    ("Vauxhall", ["Corsa", "Astra", "Mokka"]),
    ("Volkswagen", ["Golf", "Polo", "T-Roc", "ID.3"]),
    ("BMW", ["1 Series", "3 Series", "X1"]),
    ("Toyota", ["Yaris", "Corolla", "C-HR", "Aygo X"]),
    ("Nissan", ["Micra", "Juke", "Qashqai", "Leaf"]),
    ("Kia", ["Picanto", "Ceed", "Sportage", "EV6"]),
    ("Hyundai", ["i10", "i20", "Tucson", "IONIQ 5"]),
    ("Tesla", ["Model 3", "Model Y"]),
    ("MG", ["ZS", "HS", "4"]),
    ("MINI", ["Hatch", "Countryman", "Electric"]),
    ("Peugeot", ["208", "2008", "e-208"]),
    ("Renault", ["Clio", "Captur", "Zoe"]),
    ("Dacia", ["Sandero", "Duster", "Spring"]),
]

FUEL_TYPES = ["PETROL", "DIESEL", "HYBRID", "ELECTRIC"]
FUEL_WEIGHTS = [0.35, 0.20, 0.30, 0.15]
PARKING_TYPES = ["GARAGE", "DRIVE", "STREET"]
LICENCE_TYPES = ["FULL_UK", "FULL_UK", "FULL_UK", "PROVISIONAL", "EU"]

PROPERTY_TYPES = ["DETACHED", "SEMI", "TERRACE", "FLAT", "BUNGALOW"]
PROPERTY_WEIGHTS = [0.15, 0.30, 0.25, 0.20, 0.10]
LOCKS_TYPES = ["STANDARD", "BS3621", "SMART"]
OCCUPANCY_TYPES = ["OWNER", "TENANT", "LANDLORD"]
OCCUPANCY_WEIGHTS = [0.55, 0.35, 0.10]

REVIEW_TEXTS_POSITIVE = [
    "Great service, got a really competitive quote!",
    "Easy to use app, found cheap insurance in minutes",
    "Saved over 200 pounds compared to my renewal quote",
    "Brilliant cashback offer, highly recommend",
    "Very smooth process from quote to purchase",
    "Best comparison site I've used, clear and simple",
    "Love the app - renewal reminders are really helpful",
    "Friendly customer service when I had a question",
    "Good range of providers, lots of options",
    "Quick and easy, no unnecessary questions",
]

REVIEW_TEXTS_NEUTRAL = [
    "Decent service, nothing special but gets the job done",
    "Okay experience, some providers took long to respond",
    "Average prices, similar to other comparison sites",
    "The website works fine but could be more modern",
    "Had to call for help with one step of the process",
]

REVIEW_TEXTS_NEGATIVE = [
    "Provider details were different when I contacted them directly",
    "Some quotes seemed to disappear when I went back later",
    "Add-on costs weren't clear until the final step",
    "Too many marketing emails after getting a quote",
    "App crashes sometimes on my older phone",
]


def weighted_choice(items, weights):
    return random.choices(items, weights=weights, k=1)[0]


def generate_postcode(base_area, idx):
    num = (idx % 9) + 1
    letters = string.ascii_uppercase
    l1 = letters[(idx * 3 + 7) % 26]
    l2 = letters[(idx * 11 + 3) % 26]
    return f"{base_area} {num}{l1}{l2}"


def generate_phone(idx):
    return f"07{800 + (idx % 200):03d} {100000 + idx:06d}"


def generate_vrn(idx):
    letters = string.ascii_uppercase
    l1 = letters[(idx * 5 + 1) % 26]
    l2 = letters[(idx * 9 + 3) % 26]
    num = 20 + (idx % 55)
    l3 = letters[(idx * 13 + 7) % 26]
    l4 = letters[(idx * 19 + 11) % 26]
    l5 = letters[(idx * 29 + 17) % 26]
    return f"{l1}{l2}{num} {l3}{l4}{l5}"


def generate_uuid(idx):
    random.seed(SEED + idx + 1000000)
    u = uuid.UUID(int=random.getrandbits(128), version=4)
    random.seed(SEED)
    # Re-advance state
    for _ in range(idx + 1):
        random.random()
    return str(u)


def write_csv(filename, header, rows):
    path = os.path.join(OUT_DIR, filename)
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"  {filename}: {len(rows)} rows")


def main():
    NUM_CUSTOMERS = 15000
    NUM_PANDC_OVERLAP = 2100
    NUM_PROVIDERS = 30
    NUM_AFFILIATES = 25
    NUM_CAMPAIGNS = 40

    os.makedirs(OUT_DIR, exist_ok=True)

    print(f"Generating InsureCompare seed data ({NUM_CUSTOMERS} customers)...")

    # ========== Read P&C party_seed.csv for dedup overlap ==========
    pandc_seed_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                                  "pandc-overlay", "seed-data")
    pandc_parties = []
    pandc_party_path = os.path.join(pandc_seed_dir, "party_seed.csv")
    if os.path.exists(pandc_party_path):
        with open(pandc_party_path, "r") as f:
            reader = csv.DictReader(f)
            for row in reader:
                pandc_parties.append(row)
        print(f"  Read {len(pandc_parties)} P&C parties for dedup overlap")

    # Select overlap subset from P&C parties
    if pandc_parties:
        overlap_parties = random.sample(pandc_parties,
                                        min(NUM_PANDC_OVERLAP, len(pandc_parties)))
    else:
        overlap_parties = []
    overlap_party_keys = {int(p["PARTY_KEY"]) for p in overlap_parties}

    # ========== 1. PANEL PROVIDERS ==========
    provider_rows = []
    for i in range(NUM_PROVIDERS):
        pk = 500001 + i
        code = f"PRV-{i+1:03d}"
        name = PROVIDER_NAMES[i]
        fca = f"FCA-{500000 + i * 23 + 11:06d}"
        ptype = random.choice(PROVIDER_TYPES)
        api_status = random.choices(["LIVE", "STAGING", "SUSPENDED"],
                                    weights=[0.85, 0.10, 0.05], k=1)[0]
        commission = round(random.uniform(5.0, 15.0), 2)
        avg_ms = random.randint(200, 3000)
        # Each provider offers 2-4 product lines
        num_prods = random.randint(2, 4)
        prods = random.sample(PRODUCT_LINES, num_prods)
        products = ",".join(sorted(prods))
        onboarded = date(2020, 1, 1) + timedelta(days=random.randint(0, 1200))
        provider_rows.append([
            pk, code, name, fca, ptype, api_status, commission, avg_ms,
            products, onboarded.isoformat()
        ])

    write_csv("provider_seed.csv",
              ["provider_key", "provider_code", "provider_name", "fca_number",
               "provider_type", "api_status", "commission_rate", "avg_response_ms",
               "products_offered", "onboarded_date"],
              provider_rows)

    live_provider_keys = [r[0] for r in provider_rows if r[5] == "LIVE"]

    # ========== 2. AFFILIATE PARTNERS ==========
    affiliate_rows = []
    for i in range(NUM_AFFILIATES):
        ak = 550001 + i
        code = f"AFF-{i+1:03d}"
        name = AFFILIATE_NAMES[i]
        atype = weighted_choice(AFFILIATE_TYPES, AFFILIATE_TYPE_WEIGHTS)
        rev_share = round(random.uniform(3.0, 25.0), 2)
        status = random.choices(["ACTIVE", "SUSPENDED", "TERMINATED"],
                                weights=[0.80, 0.12, 0.08], k=1)[0]
        onboarded = date(2021, 1, 1) + timedelta(days=random.randint(0, 900))
        url = f"https://www.{name.lower().replace(' ', '').replace('.', '')}.co.uk"
        affiliate_rows.append([
            ak, code, name, atype, rev_share, status, onboarded.isoformat(), url
        ])

    write_csv("affiliate_seed.csv",
              ["affiliate_key", "affiliate_code", "affiliate_name", "partner_type",
               "revenue_share", "status", "onboarded_date", "website_url"],
              affiliate_rows)

    # ========== 3. CAMPAIGNS ==========
    campaign_rows = []
    campaign_names = [
        "Summer Motor Sale", "New Year Home Offer", "Spring Renewal Push",
        "Student Car Insurance", "First Home Buyers", "Pet Parents Week",
        "Travel Season Launch", "Black Friday Deals", "Refer a Friend Q1",
        "Cashback Bonanza", "Young Driver Special", "Loyalty Reward Boost",
        "App Download Push", "Renewal Reminder Auto", "Lapsed Win-Back",
        "Gen Z Social Campaign", "TikTok Motor Challenge", "Instagram Home Tips",
        "Google PPC Motor Q1", "Google PPC Motor Q2", "Google PPC Motor Q3",
        "Google PPC Motor Q4", "Google PPC Home Q1", "Google PPC Home Q2",
        "Facebook Retargeting", "Email Weekly Digest", "Push Price Drop Alert",
        "SMS Renewal Nudge", "In-App Cross-Sell", "Affiliate Boost Month",
        "Christmas Travel Push", "Easter Break Travel", "Summer Holiday Cover",
        "New Provider Launch", "Price Guarantee Campaign", "5-Star Review Push",
        "Eco Driver Discount", "EV Insurance Launch", "Multi-Policy Discount",
        "Cyber Monday Insurance",
    ]
    for i in range(NUM_CAMPAIGNS):
        ck = 600001 + i
        code = f"CMP-{i+1:03d}"
        name = campaign_names[i]
        ctype = random.choice(CAMPAIGN_TYPES)
        channel = random.choice(CAMPAIGN_CHANNELS)
        start = date(2023, 1, 1) + timedelta(days=random.randint(0, 500))
        end = start + timedelta(days=random.randint(7, 90))
        budget = round(random.uniform(1000, 50000), 2)
        segment = random.choice(TARGET_SEGMENTS)
        status = "COMPLETED" if end < date(2024, 6, 1) else random.choice(["ACTIVE", "PAUSED"])
        campaign_rows.append([
            ck, code, name, ctype, channel, start.isoformat(),
            end.isoformat(), budget, segment, status
        ])

    write_csv("campaign_seed.csv",
              ["campaign_key", "campaign_code", "campaign_name", "campaign_type",
               "channel", "start_date", "end_date", "budget", "target_segment", "status"],
              campaign_rows)

    # ========== 4. CUSTOMER PROFILES ==========
    customer_rows = []
    dedup_mapping_rows = []

    # First: create customers from P&C overlap
    for i, pandc in enumerate(overlap_parties):
        party_key = int(pandc["PARTY_KEY"])
        city_info = UK_CITIES[i % len(UK_CITIES)]
        postcode = generate_postcode(city_info[1], i + 70000)

        reg_date = date(2021, 1, 1) + timedelta(days=random.randint(0, 1000))
        last_login = reg_date + timedelta(days=random.randint(1, 900))
        if last_login > date(2024, 7, 1):
            last_login = date(2024, 7, 1)

        auth = weighted_choice(AUTH_METHODS, AUTH_WEIGHTS)
        platform = weighted_choice(APP_PLATFORMS, APP_WEIGHTS)
        loyalty = weighted_choice(LOYALTY_TIERS, LOYALTY_WEIGHTS)
        consent = "Y" if random.random() < 0.85 else "N"
        push = "Y" if platform in ("IOS", "ANDROID") and random.random() < 0.60 else "N"
        ref_code = f"REF-{party_key - 100000:06d}"

        email = pandc.get("EMAIL", f"user{i}@example.co.uk")
        first = pandc.get("FIRST_NAME", random.choice(UK_FIRST_NAMES_M))
        last = pandc.get("LAST_NAME", random.choice(UK_LAST_NAMES))
        dob = pandc.get("DATE_OF_BIRTH", "1990-01-01")
        gender = pandc.get("GENDER", random.choice(["M", "F"]))
        phone = pandc.get("PHONE", generate_phone(i))

        customer_rows.append([
            party_key, email, first, last, dob, gender, phone,
            postcode, city_info[0], auth, platform, consent, push,
            reg_date.isoformat(),
            last_login.strftime("%Y-%m-%d %H:%M:%S") if last_login else "",
            loyalty, ref_code, "Y"
        ])

        dedup_mapping_rows.append([
            party_key, "Y", first, last, email, postcode
        ])

    # Then: create net-new customers
    for i in range(NUM_CUSTOMERS - len(overlap_parties)):
        party_key = 200001 + i
        gender = "M" if random.random() < 0.48 else "F"
        if gender == "M":
            first = random.choice(UK_FIRST_NAMES_M)
        else:
            first = random.choice(UK_FIRST_NAMES_F)
        last = random.choice(UK_LAST_NAMES)

        # Younger demographic skew for net-new
        age_days = random.randint(18 * 365, 55 * 365)
        dob = date(2024, 1, 1) - timedelta(days=age_days)

        city_info = UK_CITIES[i % len(UK_CITIES)]
        postcode = generate_postcode(city_info[1], i + 80000)

        email_num = random.randint(10, 99)
        email = f"{first[0].lower()}.{last.lower()}{email_num}@{'gmail.com' if random.random() < 0.5 else 'outlook.co.uk'}"
        phone = generate_phone(i + 20000)

        reg_date = date(2020, 6, 1) + timedelta(days=random.randint(0, 1400))
        last_login = reg_date + timedelta(days=random.randint(1, 1000))
        if last_login > date(2024, 7, 1):
            last_login = date(2024, 7, 1)

        auth = weighted_choice(AUTH_METHODS, AUTH_WEIGHTS)
        platform = weighted_choice(APP_PLATFORMS, APP_WEIGHTS)
        loyalty = weighted_choice(LOYALTY_TIERS, LOYALTY_WEIGHTS)
        consent = "Y" if random.random() < 0.88 else "N"
        push = "Y" if platform in ("IOS", "ANDROID") and random.random() < 0.65 else "N"
        ref_code = f"REF-{party_key - 200000 + 100000:06d}"

        customer_rows.append([
            party_key, email, first, last, dob.isoformat(), gender, phone,
            postcode, city_info[0], auth, platform, consent, push,
            reg_date.isoformat(),
            last_login.strftime("%Y-%m-%d %H:%M:%S") if last_login else "",
            loyalty, ref_code, "N"
        ])

        dedup_mapping_rows.append([
            party_key, "N", first, last, email, postcode
        ])

    write_csv("customer_seed.csv",
              ["party_key", "email", "first_name", "last_name", "date_of_birth",
               "gender", "phone", "postcode", "city", "auth_method", "app_platform",
               "marketing_consent", "push_enabled", "registration_date",
               "last_login_date", "loyalty_tier", "referral_code", "is_pandc_match"],
              customer_rows)

    write_csv("dedup_mapping.csv",
              ["party_key", "is_pandc_match", "first_name", "last_name",
               "email", "postcode"],
              dedup_mapping_rows)

    # Build lookup
    customer_by_idx = {i: row for i, row in enumerate(customer_rows)}
    customer_party_keys = [row[0] for row in customer_rows]

    # ========== 5. DIGITAL SESSIONS ==========
    session_rows = []
    session_key = 700001
    sessions_per_customer = {}  # customer_idx -> list of session_keys

    for ci in range(len(customer_rows)):
        cust = customer_rows[ci]
        reg_date = date.fromisoformat(cust[13])
        num_sessions = random.randint(1, 20)

        for _ in range(num_sessions):
            days_after = random.randint(0, min(900, (date(2024, 7, 1) - reg_date).days))
            sess_start = datetime.combine(
                reg_date + timedelta(days=days_after),
                datetime.min.time().replace(
                    hour=random.randint(6, 23),
                    minute=random.randint(0, 59)
                )
            )
            duration = random.randint(15, 1800)
            sess_end = sess_start + timedelta(seconds=duration)

            device = weighted_choice(DEVICE_TYPES, DEVICE_WEIGHTS)
            browser = weighted_choice(BROWSERS, BROWSER_WEIGHTS)
            os_val = weighted_choice(OS_LIST, OS_WEIGHTS)
            resolution = random.choice(RESOLUTIONS)
            landing = random.choice(LANDING_PAGES)
            exit_page = random.choice(LANDING_PAGES)
            page_views = random.randint(1, 25)
            events = random.randint(page_views, page_views * 4)

            quote_started = "Y" if random.random() < 0.35 else "N"
            quote_completed = "Y" if quote_started == "Y" and random.random() < 0.70 else "N"
            purchase = "Y" if quote_completed == "Y" and random.random() < 0.15 else "N"

            utm_src = weighted_choice(UTM_SOURCES, UTM_WEIGHTS)
            utm_med = random.choice(UTM_MEDIUMS)
            utm_camp = random.choice([c[2] for c in campaign_rows]) if random.random() < 0.3 else ""

            sess_id = f"{session_key - 700000:08x}-{random.randint(1000, 9999)}"

            session_rows.append([
                session_key, ci, sess_id,
                sess_start.strftime("%Y-%m-%d %H:%M:%S"),
                sess_end.strftime("%Y-%m-%d %H:%M:%S"),
                duration, device, browser, os_val, resolution, "GB",
                landing, exit_page, page_views, events,
                quote_started, quote_completed, purchase,
                utm_src, utm_med, utm_camp
            ])

            if ci not in sessions_per_customer:
                sessions_per_customer[ci] = []
            sessions_per_customer[ci].append(session_key)

            session_key += 1

    # Sample sessions to keep file size manageable (~50k)
    if len(session_rows) > 50000:
        session_rows = random.sample(session_rows, 50000)
        session_rows.sort(key=lambda r: r[0])

    write_csv("session_seed.csv",
              ["session_key", "customer_idx", "session_id", "session_start",
               "session_end", "duration_seconds", "device_type", "browser",
               "os", "screen_resolution", "ip_country", "landing_page",
               "exit_page", "page_views", "events_fired", "quote_started",
               "quote_completed", "purchase_completed", "utm_source",
               "utm_medium", "utm_campaign"],
              session_rows)

    valid_session_keys = {r[0] for r in session_rows}

    # ========== 6. QUOTE REQUESTS ==========
    quote_request_rows = []
    qr_key = 800001

    # Each customer makes 1-5 quote requests
    customer_quote_requests = {}  # ci -> list of (qr_key, product_line)

    for ci in range(len(customer_rows)):
        num_qr = random.randint(1, 5)
        cust = customer_rows[ci]
        reg_date = date.fromisoformat(cust[13])
        postcode = cust[7]

        for _ in range(num_qr):
            product = weighted_choice(PRODUCT_LINES, PRODUCT_WEIGHTS)
            days_after = random.randint(0, min(900, (date(2024, 7, 1) - reg_date).days))
            req_ts = datetime.combine(
                reg_date + timedelta(days=days_after),
                datetime.min.time().replace(
                    hour=random.randint(7, 22),
                    minute=random.randint(0, 59)
                )
            )

            num_called = random.randint(8, min(len(live_provider_keys), 25))
            # Filter providers that offer this product
            eligible = [p for p in provider_rows if p[5] == "LIVE" and product in p[8]]
            num_called = min(num_called, len(eligible))
            num_returned = max(0, num_called - random.randint(0, 5))

            if num_returned > 0:
                if product == "MOT":
                    premiums = [round(random.uniform(200, 2500), 2) for _ in range(num_returned)]
                elif product == "HOM":
                    premiums = [round(random.uniform(100, 900), 2) for _ in range(num_returned)]
                elif product == "TRV":
                    premiums = [round(random.uniform(30, 300), 2) for _ in range(num_returned)]
                else:
                    premiums = [round(random.uniform(50, 500), 2) for _ in range(num_returned)]
                premiums.sort()
                cheapest = premiums[0]
                median = premiums[len(premiums) // 2]
                most_exp = premiums[-1]
            else:
                cheapest = median = most_exp = None

            status = "COMPLETED" if num_returned > 0 else random.choice(["PARTIAL", "TIMEOUT", "ERROR"])
            device = weighted_choice(DEVICE_TYPES, DEVICE_WEIGHTS)
            ref_src = weighted_choice(REFERRAL_SOURCES, REFERRAL_WEIGHTS)
            ab_group = random.choice(["A", "B", "C", "CONTROL"])

            # Link to a session if possible
            sess_key = ""
            if ci in sessions_per_customer:
                avail = [s for s in sessions_per_customer[ci] if s in valid_session_keys]
                if avail:
                    sess_key = random.choice(avail)

            quote_request_rows.append([
                qr_key, ci, sess_key, product,
                req_ts.strftime("%Y-%m-%d %H:%M:%S"),
                postcode, num_called, num_returned,
                cheapest if cheapest else "", median if median else "",
                most_exp if most_exp else "",
                status, device, ref_src, ab_group
            ])

            if ci not in customer_quote_requests:
                customer_quote_requests[ci] = []
            customer_quote_requests[ci].append((qr_key, product))
            qr_key += 1

    write_csv("quote_request_seed.csv",
              ["quote_request_key", "customer_idx", "session_key", "product_line",
               "request_timestamp", "postcode", "num_providers_called",
               "num_quotes_returned", "cheapest_premium", "median_premium",
               "most_expensive", "request_status", "device_type",
               "referral_source", "ab_test_group"],
              quote_request_rows)

    # ========== 7. INDIVIDUAL QUOTES ==========
    quote_rows = []
    quote_key = 900001

    for qr in quote_request_rows:
        qr_k = qr[0]
        product = qr[3]
        num_returned = qr[7]
        status = qr[11]

        if status not in ("COMPLETED", "PARTIAL") or num_returned == 0:
            continue

        eligible = [p for p in provider_rows if p[5] == "LIVE" and product in p[8]]
        selected = random.sample(eligible, min(num_returned, len(eligible)))

        premiums = []
        for prov in selected:
            if product == "MOT":
                annual = round(random.uniform(200, 2500), 2)
            elif product == "HOM":
                annual = round(random.uniform(100, 900), 2)
            elif product == "TRV":
                annual = round(random.uniform(30, 300), 2)
            else:
                annual = round(random.uniform(50, 500), 2)
            premiums.append((prov[0], annual))

        premiums.sort(key=lambda x: x[1])

        for rank, (prov_key, annual) in enumerate(premiums, 1):
            monthly = round(annual / 11 * 1.08, 2)  # slight interest
            ipt = round(annual * 0.12, 2)
            vol_excess = random.choice([0, 100, 150, 250, 500])
            comp_excess = random.choice([100, 200, 250, 300, 500])
            cover = weighted_choice(COVER_LEVELS, COVER_WEIGHTS) if product == "MOT" else "COMPREHENSIVE"

            addons = []
            if random.random() < 0.4:
                addons.append("LEGAL_EXPENSES")
            if random.random() < 0.3:
                addons.append("BREAKDOWN")
            if random.random() < 0.2 and product == "MOT":
                addons.append("KEY_COVER")
            if random.random() < 0.25 and product == "HOM":
                addons.append("HOME_EMERGENCY")

            q_status = random.choice(QUOTE_STATUSES)
            resp_ms = random.randint(150, 4000)
            valid_until = date.fromisoformat(qr[4][:10]) + timedelta(days=30)
            q_ref = f"Q-{prov_key}-{qr_k}-{rank:02d}"

            quote_rows.append([
                quote_key, qr_k, prov_key, q_ref, annual, monthly, ipt,
                vol_excess, comp_excess, cover, ",".join(addons) if addons else "",
                rank, resp_ms, q_status, valid_until.isoformat()
            ])
            quote_key += 1

    # Cap to manageable size
    if len(quote_rows) > 200000:
        quote_rows = quote_rows[:200000]

    write_csv("quote_seed.csv",
              ["quote_key", "quote_request_key", "provider_key", "quote_reference",
               "annual_premium", "monthly_premium", "ipt_amount", "excess_voluntary",
               "excess_compulsory", "cover_level", "add_ons", "provider_rank",
               "response_time_ms", "quote_status", "valid_until"],
              quote_rows)

    # ========== 8. MOTOR RISK ==========
    motor_risk_rows = []
    mr_key = 1000001
    motor_qrs = [qr for qr in quote_request_rows if qr[3] == "MOT"]

    for qr in motor_qrs:
        make_info = random.choice(CAR_MAKES)
        make = make_info[0]
        model = random.choice(make_info[1])
        year = random.randint(2012, 2024)
        abi = f"{random.randint(3, 40)}E"
        fuel = weighted_choice(FUEL_TYPES, FUEL_WEIGHTS)
        mileage = random.choice([3000, 5000, 7000, 8000, 10000, 12000, 15000, 20000])
        parking = random.choice(PARKING_TYPES)
        mods = "Y" if random.random() < 0.08 else "N"
        ncb = random.randint(0, 15)
        licence = random.choice(LICENCE_TYPES)
        convictions = 0 if random.random() < 0.85 else random.randint(1, 3)
        claims_hist = 0 if random.random() < 0.70 else random.randint(1, 3)
        vrn = generate_vrn(mr_key - 1000001)

        motor_risk_rows.append([
            mr_key, qr[0], vrn, make, model, year, abi, fuel, mileage,
            parking, mods, ncb, licence, convictions, claims_hist
        ])
        mr_key += 1

    write_csv("motor_risk_seed.csv",
              ["motor_risk_key", "quote_request_key", "vrn", "make", "model",
               "year", "abi_group", "fuel_type", "annual_mileage",
               "overnight_parking", "modifications", "ncb_years", "licence_type",
               "convictions", "claims_history"],
              motor_risk_rows)

    # ========== 9. HOME RISK ==========
    home_risk_rows = []
    hr_key = 1100001
    home_qrs = [qr for qr in quote_request_rows if qr[3] == "HOM"]

    for qr in home_qrs:
        prop_type = weighted_choice(PROPERTY_TYPES, PROPERTY_WEIGHTS)
        year_built = random.randint(1850, 2024)
        bedrooms = random.randint(1, 6)
        rebuild = round(random.uniform(80000, 600000), 2)
        contents = round(random.uniform(15000, 120000), 2)
        flood = random.choice(["LOW", "LOW", "LOW", "MED", "HIGH"])
        subsid = "Y" if random.random() < 0.05 else "N"
        alarm = "Y" if random.random() < 0.45 else "N"
        locks = random.choice(LOCKS_TYPES)
        occupancy = weighted_choice(OCCUPANCY_TYPES, OCCUPANCY_WEIGHTS)
        claims_hist = 0 if random.random() < 0.75 else random.randint(1, 2)

        home_risk_rows.append([
            hr_key, qr[0], prop_type, year_built, bedrooms, rebuild,
            contents, flood, subsid, alarm, locks, occupancy, claims_hist
        ])
        hr_key += 1

    write_csv("home_risk_seed.csv",
              ["home_risk_key", "quote_request_key", "property_type", "year_built",
               "bedrooms", "rebuild_value", "contents_value", "flood_risk",
               "subsidence_history", "alarm_fitted", "locks_type",
               "occupancy_type", "claims_history"],
              home_risk_rows)

    # ========== 10. CONVERSIONS ==========
    conversion_rows = []
    conv_key = 1200001

    # ~12% of completed quote requests convert
    completed_qrs = [qr for qr in quote_request_rows if qr[11] == "COMPLETED"]
    converting_qrs = random.sample(completed_qrs,
                                   int(len(completed_qrs) * 0.12))

    for qr in converting_qrs:
        qr_key_val = qr[0]
        ci = qr[1]
        # Find the cheapest quoted provider for this QR
        qr_quotes = [q for q in quote_rows
                      if q[1] == qr_key_val and q[13] in ("QUOTED",)]
        if not qr_quotes:
            continue

        # 60% pick cheapest, 30% pick 2nd cheapest, 10% pick 3rd+
        qr_quotes.sort(key=lambda q: q[4])
        pick_idx = random.choices(
            range(min(3, len(qr_quotes))),
            weights=[0.60, 0.30, 0.10][:min(3, len(qr_quotes))],
            k=1
        )[0]
        chosen = qr_quotes[pick_idx]

        conv_ts = datetime.fromisoformat(qr[4]) + timedelta(
            minutes=random.randint(5, 120))
        payment = weighted_choice(PAYMENT_METHODS, PAYMENT_WEIGHTS)
        commission = round(chosen[4] * random.uniform(0.05, 0.15), 2)
        cashback = round(random.uniform(0, 30), 2) if random.random() < 0.40 else 0
        is_renewal = "Y" if random.random() < 0.15 else "N"
        pol_ref = f"IC-{conv_key - 1200000:06d}"

        utm_src = qr[18] if len(qr) > 18 else ""
        utm_med = qr[19] if len(qr) > 19 else ""
        utm_camp = qr[20] if len(qr) > 20 else ""

        conversion_rows.append([
            conv_key, chosen[0], ci, chosen[2],
            conv_ts.strftime("%Y-%m-%d %H:%M:%S"),
            pol_ref, chosen[4], payment, commission, cashback,
            is_renewal, utm_src, utm_med, utm_camp
        ])
        conv_key += 1

    write_csv("conversion_seed.csv",
              ["conversion_key", "quote_key", "customer_idx", "provider_key",
               "conversion_timestamp", "policy_reference", "annual_premium",
               "payment_method", "commission_earned", "cashback_amount",
               "is_renewal", "utm_source", "utm_medium", "utm_campaign"],
              conversion_rows)

    # ========== 11. REWARDS ==========
    reward_rows = []
    rw_key = 1300001

    # Cashback from conversions
    for conv in conversion_rows:
        if conv[9] > 0:  # has cashback
            rw_type = "CASHBACK"
            earned = date.fromisoformat(conv[4][:10])
            paid = earned + timedelta(days=random.randint(30, 90))
            status = "PAID" if paid < date(2024, 7, 1) else "PENDING"
            reward_rows.append([
                rw_key, conv[2], rw_type, conv[9], "GBP", status,
                earned.isoformat(),
                paid.isoformat() if status == "PAID" else "",
                conv[0], ""
            ])
            rw_key += 1

    # Welcome bonuses
    for ci in random.sample(range(len(customer_rows)), min(3000, len(customer_rows))):
        cust = customer_rows[ci]
        earned = date.fromisoformat(cust[13])
        reward_rows.append([
            rw_key, ci, "WELCOME", round(random.uniform(5, 15), 2), "GBP",
            "PAID", earned.isoformat(), earned.isoformat(), "", ""
        ])
        rw_key += 1

    # Referral bonuses
    for _ in range(800):
        ci = random.randint(0, len(customer_rows) - 1)
        ref_ci = random.randint(0, len(customer_rows) - 1)
        if ci == ref_ci:
            continue
        earned = date(2023, 1, 1) + timedelta(days=random.randint(0, 500))
        reward_rows.append([
            rw_key, ci, "REFERRAL_BONUS", round(random.uniform(15, 50), 2),
            "GBP", "PAID", earned.isoformat(), earned.isoformat(), "", ref_ci
        ])
        rw_key += 1

    write_csv("reward_seed.csv",
              ["reward_key", "customer_idx", "reward_type", "amount", "currency",
               "status", "earned_date", "paid_date", "conversion_key",
               "referred_customer_idx"],
              reward_rows)

    # ========== 12. CUSTOMER REVIEWS ==========
    review_rows = []
    rv_key = 1400001

    for conv in random.sample(conversion_rows, min(3000, len(conversion_rows))):
        ci = conv[2]
        prov_key = conv[3]
        rating = random.choices([1, 2, 3, 4, 5],
                                weights=[0.03, 0.05, 0.12, 0.35, 0.45], k=1)[0]
        if rating >= 4:
            text = random.choice(REVIEW_TEXTS_POSITIVE)
        elif rating == 3:
            text = random.choice(REVIEW_TEXTS_NEUTRAL)
        else:
            text = random.choice(REVIEW_TEXTS_NEGATIVE)

        rev_date = date.fromisoformat(conv[4][:10]) + timedelta(days=random.randint(1, 30))
        helpful = random.randint(0, 25)
        reported = "Y" if rating <= 2 and random.random() < 0.10 else "N"

        review_rows.append([
            rv_key, ci, prov_key, conv[0], rating, text,
            rev_date.isoformat(), "Y", helpful, reported
        ])
        rv_key += 1

    write_csv("review_seed.csv",
              ["review_key", "customer_idx", "provider_key", "conversion_key",
               "rating", "review_text", "review_date", "verified_purchase",
               "helpful_votes", "reported"],
              review_rows)

    # ========== 13. CAMPAIGN RESPONSES ==========
    camp_response_rows = []
    cr_key = 1500001

    for camp in campaign_rows:
        ck = camp[0]
        ctype = camp[3]
        num_sent = random.randint(500, 5000)
        recipients = random.sample(range(len(customer_rows)),
                                   min(num_sent, len(customer_rows)))

        for ci in recipients:
            cust = customer_rows[ci]
            sent_ts = datetime.combine(
                date.fromisoformat(camp[5]) + timedelta(days=random.randint(0, 14)),
                datetime.min.time().replace(hour=random.randint(8, 18),
                                            minute=random.randint(0, 59))
            )
            delivered = "Y" if random.random() < 0.95 else "N"
            opened = "Y" if delivered == "Y" and random.random() < 0.25 else "N"
            clicked = "Y" if opened == "Y" and random.random() < 0.30 else "N"
            converted = "Y" if clicked == "Y" and random.random() < 0.08 else "N"
            unsub = "Y" if random.random() < 0.005 else "N"
            device = weighted_choice(DEVICE_TYPES, DEVICE_WEIGHTS)

            camp_response_rows.append([
                cr_key, ck, ci,
                sent_ts.strftime("%Y-%m-%d %H:%M:%S"),
                delivered, opened, clicked, converted, unsub, device
            ])
            cr_key += 1

            if cr_key - 1500001 > 80000:
                break
        if cr_key - 1500001 > 80000:
            break

    write_csv("campaign_response_seed.csv",
              ["response_key", "campaign_key", "customer_idx", "sent_timestamp",
               "delivered", "opened", "clicked", "converted", "unsubscribed",
               "device_type"],
              camp_response_rows)

    # ========== Summary ==========
    print(f"\nInsureCompare seed data generated:")
    print(f"  Customers:           {len(customer_rows):,}")
    print(f"    P&C overlap:       {len(overlap_parties):,}")
    print(f"    Net-new:           {len(customer_rows) - len(overlap_parties):,}")
    print(f"  Panel providers:     {len(provider_rows):,}")
    print(f"  Affiliates:          {len(affiliate_rows):,}")
    print(f"  Campaigns:           {len(campaign_rows):,}")
    print(f"  Sessions:            {len(session_rows):,}")
    print(f"  Quote requests:      {len(quote_request_rows):,}")
    print(f"  Individual quotes:   {len(quote_rows):,}")
    print(f"  Motor risks:         {len(motor_risk_rows):,}")
    print(f"  Home risks:          {len(home_risk_rows):,}")
    print(f"  Conversions:         {len(conversion_rows):,}")
    print(f"  Rewards:             {len(reward_rows):,}")
    print(f"  Reviews:             {len(review_rows):,}")
    print(f"  Campaign responses:  {len(camp_response_rows):,}")


if __name__ == "__main__":
    main()
