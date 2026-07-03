# Informatica — shared services

- iics-bteq-orchestration/ — an IICS (Informatica Cloud) project that orchestrates BTEQ
  pre-processing before loads: sanitized BTEQ scripts, implementation doc, and screenshots.

Migration notes: Command Tasks wrapping native DB utilities are a classic hidden-dependency
pattern — the orchestration logic and the SQL both need migrating.
