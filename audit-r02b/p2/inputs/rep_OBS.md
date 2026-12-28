# R-OBS (extract, verbatim)
#### 7.3 R-OBS — observation-only baseline (frozen fibre policy)

- **Configuration and functions:** `Config = Q`; `init = q₀`; `step(q, e) = st_OBS(q, e)` (its own encoding of `st`); `observe(q) = q`.
- **Frozen fibre policy (RD-12): structural permissive.** In every observation fibre, R-OBS enables exactly the structurally possible events, `{e | Struct(q, e)}`, regardless of how the enabled sets of histories in that fibre conflict.
- **Rationale:**
  - It is spec-derived, deterministic and history-blind.
  - It is what an observation-only implementer reads off the status diagram.
  - Alternatives (intersection, majority) were rejected because they would require inspecting histories to construct.
- **Consequences:**
  - On NC1 and NC2 (`HAdm ≡ true`), R-OBS coincides with the specification. It **must** satisfy the contract there (§8.2).
  - On W01–W12 it over-accepts. Its mismatches are counted and reported, but they are not a gate failure.
