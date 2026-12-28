# R-LTS-H (extract, verbatim)
#### 7.4 R-LTS — idiomatic state-augmented LTS (primary baseline)

- **Configuration:** `Config = Q × M`, where `M` is a model-specific memory record (flags, possibly capped counters, last-of toggles, identities).
- **Step:** `step((q, m), e) = some (st_L(q, e), upd(m, e))` if `guard(q, m, e)`, else `none`.
- **Observation:** `observe = fst`.
- **Permitted idiomatic facilities, which must not be withheld:**
  - records and named fields;
  - reusable guard predicates and helpers;
  - modular sub-machines and product composition;
  - parameterization;
  - generic LTS combinators in an R-LTS framework.
- **Restriction:** no event log. That variant is R-LTS-H.

#### 7.5 R-LTS-H — R-LTS with an event log

- **Configuration:** `Config = Config_LTS × List Σ`, optionally also `× List Q`.
- **Step:** the step of R-LTS, lifted, appending the event to the log.
- **Observation:** via R-LTS.
- **Restrictions:**
  - Guards **must not read the log**; this is checked at FR1.
  - Its core is R-LTS's core and is not re-counted.
- **Added costs:** the log, the M2 query functions and `explain` form its history-aware profile (§7.9).
