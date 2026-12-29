# R-LTS (extract, verbatim)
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
