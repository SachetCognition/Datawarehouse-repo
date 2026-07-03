# P&C Source Estate Brief

## Re-cast Summary

The assembled data warehouse estate has been re-cast from a generic
"Meridian Financial Group" scenario to a **Property & Casualty insurance
source-system landscape** representing a UK personal-lines insurer.

### What Changed

1. **Source folders are in scope.** The original DEVIN_TASK.md constraint
   ("Do not modify anything under the source folders") has been relaxed.
   Source folders now contain P&C DDL, scripts, and seed data alongside
   the original sample objects.

2. **Division roles re-assigned.** Each platform division now represents a
   specific insurance operational system:
   - Teradata → Personal Lines Policy Administration
   - Oracle → Premium & Renewals Analytics
   - SQL Server → Claims & Billing
   - TPC-DS → Commercial Lines & Affinity Partnerships
   - Informatica → MDM & Party Synchronisation

3. **Conformed policyholder.** A deterministic set of 10,500 UK policyholders
   (stable `PARTY_KEY` 100001-110500) threads across all divisions. The
   same people appear in multiple systems with consistent attributes.
   Division membership is recorded in `division_distribution.csv`.

4. **P&C overlay architecture.** P&C scripts and seed data are committed in
   `pandc-overlay/` and applied to division folders by `assemble.sh` after
   cloning the original sample repos. This keeps the P&C additions
   version-controlled while preserving the assembly workflow.

5. **No target layer.** This is source-only. Phases 2-4 of DEVIN_TASK.md
   (target design, migration, validation) are explicitly out of scope.
   No `target/` folder has been created.

### Insurance Domain

- **Lines of Business:** Motor, Home, Travel, Pet (personal lines);
  Fleet, Commercial Property, Business Travel, Public Liability,
  Employers' Liability (commercial lines in TPC-DS)
- **Distribution:** Insurance brokers, price-comparison websites (PCW),
  direct (phone/web), affinity partners
- **Key Entities:** Party/Policyholder, Policy, Coverage/Section, Peril,
  Vehicle (Motor), Property (Home), Claim, ClaimTransaction,
  Premium/Instalment/Billing, Broker/Intermediary
- **Regulatory Context:** UK FCA-regulated general insurance

### Documents

| Document | Purpose |
|---|---|
| `docs/pandc-model.md` | Canonical domain model with entity definitions |
| `docs/pandc-source-mappings.md` | Per-division column mappings + policyholder overlap matrix |
| `docs/DEVIN_TASK.md` | Updated task brief with constraint relaxation |
| `README.md` | Updated division table and getting-started guide |
