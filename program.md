# MLCAD26 Contest Agent Program

## Local Evaluator Compatibility Patch

Before running experiments, keep the local compatibility fix in
`evaluation/compute_score.py`: `load_equiv_cells()` currently returns only
`equiv_groups`, so `calc_avg_displacement()` must assign that single return
value directly. This restores the scorer after the upstream validity-check
refactor; do not otherwise modify the judge, parser, validity checker,
technology files, or benchmarks.

This compatibility repair is the only allowed exception to the scorer-modify
ban, and it must not be used to change score semantics. Any candidate whose
score depends on another change to the judge, parser, validity checker,
technology files, or benchmark inputs is invalid.

This file is the operating program for an autonomous agent working in this
repository. The goal is to discover and keep adaptive timing-optimization
strategies that maximize the MLCAD26 contest score while remaining valid on
public and hidden benchmarks.

Read `AGENTS.md`, `README.md`, and `docs/` before making changes. Follow the
repository-specific scoring and validity rules, not generic ML training
templates.

## Goal

Win the contest by producing the highest valid score on the public benchmarks
without overfitting those public designs or harming hidden-benchmark robustness.
The target is not just a slightly different fixed OpenROAD heuristic; it is a
feature-driven optimization policy that can adapt repair aggressiveness, pass
ordering, or thresholds to each design's measured characteristics.

The metric to maximize is `Sfinal` from `evaluation/compute_score.py`:

```text
Sfinal = SPPA - PERC - R - Davg - Poverflow
```

Higher is better. A candidate is not useful if it improves timing but fails
validity, creates routing overflow, causes large displacement, or only wins by
modifying the evaluation harness.

Optimize the whole score profile, not a single public-design headline number.
Use `avg_sfinal` to compare broad progress, `min_sfinal` to catch weak designs,
and validity, overflow, runtime, displacement, and artifact risk as hard
decision signals. WNS and TNS are diagnostics; `Sfinal` is the objective.

## In-Scope Files

Allowed primary targets:

- `OpenROAD/src/rsz/` and closely related OpenROAD timing optimization code.
- Contestant-owned orchestration and analysis scripts under contestant-created
  working directories, if needed.
- `evaluation/<design>/design_setup.tcl` only when pointing evaluation at a
  contestant-generated DEF/netlist.

Good changes may still be small, but they should test a real contest-relevant
algorithmic idea. Prefer adaptive behavior based on design features such as TNS
magnitude, slew violation count, endpoint distribution, cell count, power
profile, congestion risk, or runtime risk.

Do not modify:

- `benchmarks/`
- `asap7/`
- `evaluation/compute_score.py`
- `evaluation/parse_log.py`
- `evaluation/validity_check/`
- baseline metrics, baseline `node.csv`, or baseline `nets.csv`

If a candidate requires changing the score script, parser, technology files, or
benchmark inputs, discard the idea. The contest score must come from a real
optimization result, not from changing the judge.

Do not hardcode public benchmark names as the strategy. A branch like
`if design_name == "ariane"` is overfit and unlikely to survive hidden
benchmarks. A branch like "if the design has large TNS magnitude and many slew
violations, run a more aggressive slew-first repair policy" is acceptable.

Use contestant-owned run directories such as `contest_runs/` only as prototype
and evidence-gathering space. They can generate DEF/netlist candidates, compare
repair sequences, and summarize results, but they are not the preferred final
solution path. Any policy that appears useful there should be moved into
OpenROAD behavior, or the final submission path must explicitly run the same
candidate-generation flow for every benchmark, including hidden ones.

Do not claim a candidate is better just because a pre-generated public-design
DEF/netlist scores well locally. First confirm that the judge-visible flow would
produce the same result without manual `design_setup.tcl` rewiring, scorer
changes, or benchmark-specific artifacts.

## Setup

Keep a stable best-known branch, and start every candidate from the current best
kept commit. Use one branch per candidate so that failed experiments can be
deleted without ambiguity:

```bash
git checkout <current-best-branch-or-commit>
git checkout -b contest/candNN-<short-name>
```

Do not begin a new candidate with a dirty worktree. If `git status --short` is
not clean, either commit the current kept candidate, record and discard the
failed candidate, or move untracked evidence into the candidate's
`contest_runs/<candidate>/` directory before creating the next branch.

Initialize an untracked result log:

```text
commit	candidate	designs_run	avg_sfinal	min_sfinal	best_design	worst_design	validity	status	description
```

Use a tab-separated file such as `contest_results.tsv`. Do not commit the result
log unless the user explicitly asks.

Before the first candidate, confirm that OpenROAD exists at:

```text
OpenROAD/build/bin/openroad
```

If it does not exist, build OpenROAD before running evaluations.

## Algorithm Discovery Operating Model

Use the sample algorithm-discovery flow as an operating loop, but specialize it
for this contest:

1. Read the current state: git branch, code diff, result log, and best known
   candidate.
2. Pick one falsifiable hypothesis about a contest-relevant algorithmic change.
3. Implement the smallest OpenROAD or contestant-owned prototype change that can
   test that hypothesis.
4. Build OpenROAD.
5. Run a fast sanity evaluation.
6. Run the full public benchmark set only after the sanity run is complete.
7. Run explicit validity checks for every evaluated design.
8. Record the score breakdown, dominant penalties, branch name, and commit.
9. Keep, discard, or mark the result as an artifact.
10. Return to the best kept commit before starting the next candidate.

The minimum source of truth is `contest_results.tsv`. Additional feedback files
are encouraged when automation is added:

- `results/best.txt`: current best candidate, commit, score profile, and reason.
- `results/history.csv`: one row per candidate/design with score and key
  penalties.
- `results/<candidate>/summary.txt`: what changed, why it was tried, and why it
  was kept or discarded.

Helper scripts such as `run_agent.sh`, `run_single_iteration.sh`,
`buildOpenROAD.sh`, and `evaluate_new_solution.sh` may be added under
contestant-owned directories later, but they are not a substitute for the
validity and score checks in this file.

## Evaluation Commands

Run evaluations from `evaluation/`:

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh <design>
```

Public designs:

```text
aes_cipher_top
jpeg_encoder
nvdla_p
ariane
nvdla_c
```

Each run writes:

- `<design>_evaluation/evaluation.log`
- `<design>_evaluation/metrics.csv`
- `<design>_evaluation/node.csv`
- `<design>_evaluation/nets.csv`
- `<design>_evaluation/score.txt`

Read `score.txt` first. Then inspect `metrics.csv` and `evaluation.log` when the
score is surprising or a run fails.

For an explicit validity check after evaluation:

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation/validity_check
python3 def_validity_check.py \
  --pre_opt ../../benchmarks/<design> \
  --post_opt ../<design>_evaluation
```

`eval.sh` does not prove validity by itself. It runs OpenROAD, parses metrics,
and computes score. Treat the explicit validity check as a required keep gate
for any candidate that might be retained.

## Candidate Loop

Loop until manually stopped:

1. Inspect current git state and the best recorded candidate.
2. Confirm the worktree is clean, then create `contest/candNN-<short-name>` from
   the current best kept commit.
3. Choose exactly one new algorithmic idea.
4. Implement the smallest code change that tests that idea.
5. Build OpenROAD.
6. Run a fast sanity evaluation on `aes_cipher_top` or `jpeg_encoder`.
7. If sanity passes, run all five public designs.
8. Run explicit validity checks for every evaluated design before keeping.
9. Record every result in `contest_results.tsv`.
10. If kept, commit the candidate and leave the candidate branch in place. If
    discarded, record the result, return to the best kept branch, and delete the
    candidate branch after preserving any useful evidence under
    `contest_runs/<candidate>/`.

Do not combine multiple unrelated ideas in one candidate. If a run improves, the
next candidate should build on the best kept commit. If it regresses, return to
the prior best before trying a different idea.

Before editing code, write the candidate hypothesis in one sentence:

```text
candidate_id: if <measured design condition>, then <specific algorithm change>
should improve <score driver> without increasing <main risk>.
```

Examples:

- If a large design has low TNS but many slew violations, a limited
  slew-focused repair pass should reduce `PERC` without increasing `Davg`.
- If a design has high TNS and zero electrical violations, a more aggressive
  timing repair threshold should improve `SPPA` without creating overflow.
- If a timing repair pass spends too long on low-value endpoints, pruning those
  attempts should reduce runtime without hurting TNS.

Avoid candidates that cannot be falsified by one sanity run plus a full
five-design run.

## Candidate Selection Discipline

Start every new candidate branch from the current best kept commit, unless the
result log explicitly says a different baseline is being tested. Do not stack a
new idea on top of a discarded or artifact candidate.

Choose candidates by reading the current worst design and dominant penalty first:

- Low `SPPA`: improve timing or power.
- High `PERC`: reduce slew, capacitance, or fanout violations.
- High `R`: reduce tool or flow runtime.
- High `Davg`: make optimization more physically conservative.
- Nonzero `Poverflow`: discard or add congestion-aware restraint before trying
  to improve timing further.

Public benchmark names must not define the policy. Public benchmark behavior may
suggest feature thresholds, but the final rule must be based on measured design
properties that can apply to hidden benchmarks.

## Keep and Discard Rules

Keep a candidate when all are true:

- The candidate branch has a commit containing the actual kept code or
  judge-visible generation flow.
- The result is valid for every evaluated design.
- `max_gr_overflow` and `total_gr_overflow` remain zero.
- No benchmark, ASAP7, parser, scorer, or validity checker file was modified.
- The improvement is reproducible through the judge-visible flow, not only a
  manually rewired public-design DEF or netlist.
- The multi-design score profile improves versus the current best, or a targeted
  design improves without unacceptable regressions elsewhere.
- The worst-design score does not regress enough to make hidden-benchmark
  robustness worse.

Prefer candidates that:

- Improve score-driving timing metrics, especially TNS, on difficult designs.
  Use WNS as a diagnostic signal, not as the primary objective.
- Preserve zero electrical violations on `aes_cipher_top`, `jpeg_encoder`, and
  `nvdla_p`.
- Reduce existing slew, capacitance, or fanout violations where present. `PERC`
  is computed relative to baseline, so reducing baseline violations can improve
  final score.
- Reduce power without trading away more timing score than it gains.
- Keep runtime close to baseline.
- Minimize `Davg`; placement movement is directly subtracted from score.

Discard a candidate when any are true:

- It fails to build and the fix is not a trivial typo or local integration issue.
- Evaluation crashes or produces incomplete metrics.
- Validity check fails.
- Routing overflow becomes nonzero.
- `Davg` dominates the timing/power gain.
- It improves one small design while materially hurting larger designs.
- It changes the judge instead of the optimization.
- It depends on public benchmark names, pre-generated public artifacts, missing
  metrics, or runtime/parser artifacts.

For a discarded candidate, first record the result in `contest_results.tsv`.
Then switch back to the current best kept branch and delete the candidate branch.
Do not delete `contest_runs/<candidate>/` evidence unless the user explicitly
asks for cleanup.

## Failure Handling

Build failure:

- Read the compiler error.
- Fix only the candidate code.
- Rebuild once or twice if the issue is mechanical.
- If the idea requires invasive unrelated changes, discard it.

Evaluation failure:

- Inspect the tail of `<design>_evaluation/evaluation.log`.
- Check for missing DEF/netlist paths, placement legality failure, route failure,
  or missing `node.csv`/`nets.csv`.
- If the failure is caused by the candidate algorithm, discard or simplify it.

Score regression:

- Read the score breakdown: `SPPA`, `PERC`, `R`, `Davg`, and `Poverflow`.
- Identify the dominant penalty before proposing the next candidate.
- Do not keep a regression just because one submetric improved.

Score artifact:

- Treat suspicious score improvements as invalid until explained.
- If `tool_runtime`, `flow_runtime`, placement legality, or any required metric
  is missing or parsed as an impossible value, fix the evaluation setup before
  comparing candidates.
- Do not count runtime rewards caused by missing or malformed metrics as real
  optimization gains.
- Record artifact results with `status=artifact`, and do not use them as the
  parent for the next algorithmic candidate.

## Design Strategy

Use the smaller designs for quick compile/evaluation sanity, but optimize for
the full benchmark set.

- `aes_cipher_top`: small and fast; good for catching obvious breakage.
- `jpeg_encoder`: medium, fast enough for early signal.
- `nvdla_p`: timing-sensitive with low power; avoid runtime and overflow
  regressions.
- `ariane`: large TNS and slew opportunity; high-impact target.
- `nvdla_c`: largest design; important for robustness and runtime discipline.

Good candidate families include:

- Design-aware gate sizing thresholds.
- Feature-driven policy selection from measured timing, electrical, power, and
  design-size signals.
- Adaptive pass scheduling, such as changing repair order or iteration limits
  based on the current violation profile.
- More selective buffering or repair moves.
- Slew-focused repair for designs with existing slew penalty.
- Power recovery after timing repair.
- Runtime-aware pruning of low-value repair attempts.
- Physical-awareness that improves timing without moving many cells.

Research-informed candidate families from
`sample_algorithm_discovery_flow_and_resources/resources.md` should be translated
into small OpenROAD experiments before implementation:

- Sensitivity-guided sizing: prioritize cells or paths whose sizing is likely to
  improve TNS per power or displacement cost.
- Lagrangian-inspired sizing priority: rank timing repair moves by slack benefit
  versus power and legality penalties.
- Selective buffering: add or prune buffering only where fanout, slew, or path
  criticality predicts score gain.
- Slew-first repair: apply only when measured slew penalty is a dominant score
  limiter.
- Power recovery after timing repair: downsize or swap cells only after timing
  gains are protected.
- Runtime-aware pruning: skip low-value repair attempts on large designs when
  runtime is becoming a score risk.
- Physical-aware repair: prefer moves with low expected displacement and low
  congestion risk.

When local candidate ideas are exhausted, repeated candidates plateau, or the
dominant penalty is not explained by current heuristics, consult both
`sample_algorithm_discovery_flow_and_resources/resources.md` and additional
external papers on timing optimization, gate sizing, buffering, placement,
physical-aware synthesis, and EDA algorithm discovery. Use papers as sources of
next-candidate proposals, not as authority to add large systems. Extract the
smallest testable mechanism, for example a priority score, threshold rule,
candidate pruning rule, pass ordering change, or repair acceptance criterion.

Before implementing a paper-inspired idea, reduce it to:

```text
paper_idea: <paper or concept>
contest_translation: <small OpenROAD behavior change>
expected_score_driver: <SPPA|PERC|R|Davg|Poverflow>
main_risk: <validity|overflow|runtime|displacement|power|overfit>
first_test: <sanity design and metric to inspect>
```

Discard paper-inspired ideas that require unavailable training data, hidden
benchmark labels, broad infrastructure, large ML models, non-judge-visible
flows, or benchmark-name-specific tuning. Prefer ideas that can be implemented
as deterministic, feature-driven heuristics inside the existing OpenROAD timing
optimization flow.

Candidate types:

- Surgical candidates: one local OpenROAD resizer heuristic change that tests a
  narrow idea.
- Adaptive candidates: a policy layer or meta-heuristic that chooses thresholds,
  pass order, repair aggressiveness, or pruning rules from design metrics.
- Prototype candidates: external Tcl or script-driven experiments under
  `contest_runs/` used to learn whether a policy is promising. These are
  disposable unless the same behavior is integrated into the judge-visible flow.

Avoid broad refactors unless a narrow experiment has shown the direction is
worth pursuing. A useful adaptive candidate should still be explainable and
revertible.

## Result Logging

For each candidate, save a concise description:

```text
commit	candidate	designs_run	avg_sfinal	min_sfinal	best_design	worst_design	validity	status	description
```

Status values:

- `keep`: candidate commit becomes the new best; keep the candidate branch.
- `discard`: candidate ran but did not improve enough; delete the candidate
  branch after recording the result.
- `crash`: build or evaluation failed.
- `testing`: partial evidence exists, but the candidate is not yet proven by a
  full valid run.
- `artifact`: apparent score gain is caused by evaluation, parser, runtime, or
  setup artifacts and must not become the best candidate.

For kept candidates, the `commit` column must be the real candidate commit hash.
For discarded candidates, record the evaluated candidate branch HEAD if it was
committed; otherwise use `uncommitted:<branch-name>` so the row is not mistaken
for a preserved Git snapshot. Do not reuse the parent best commit hash for a
different candidate result.

The description should say what changed, why it was tried, and which score
driver or penalty dominated the result. Keep it short and specific, for example:

```text
limit repair_timing buffer insertion to worst negative slack endpoints
```

Keep detailed logs under a candidate result directory when useful, but the TSV
must be enough to reconstruct the experiment history. A single-design sanity
result is evidence, not a best-candidate decision. Prefer full five-design rows
for keep/discard decisions.

## Current Best and Next Move

At the start of each iteration, identify:

- current best kept commit or candidate;
- best full five-design `avg_sfinal`;
- worst design by `Sfinal`;
- dominant penalty on the worst design;
- last discarded or artifact idea, so it is not repeated blindly.

If no kept candidate exists, use the current clean OpenROAD baseline as the
starting point and create a fresh `contest_results.tsv` header before recording
the first experiment.

## Baseline Sanity References

Existing sample scores in this repository include:

- `aes_cipher_top`: `Sfinal` around `1.0566`
- `ariane`: `Sfinal` around `-0.5144`

These are sanity references, not guaranteed universal baselines. Always compare
against the current best result produced in the active experiment branch.

## Operating Principles

- Make one surgical change per candidate.
- Prefer simple changes that are easy to explain and revert.
- Never hide uncertainty in the result; record crashes and regressions.
- Optimize the actual contest score, not only WNS or TNS.
- Treat validity, routing cleanliness, and evaluation integrity as hard gates.
- Continue iterating until manually stopped.
