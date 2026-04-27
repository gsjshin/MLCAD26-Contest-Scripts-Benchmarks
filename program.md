# MLCAD 2026 Contest Algorithm Discovery Program

This file is the operating guide for an autonomous Codex run whose goal is to win
the MLCAD 2026 Agentic Algorithm Discovery contest for timing optimization.

Read this file together with `AGENTS.md` before every iteration. The style rules
in `AGENTS.md` are binding: make simple, surgical, verifiable changes; state
assumptions; do not hide uncertainty; and keep every changed line tied to the
contest objective.

## 1. Objective

Maximize the contest score across all public benchmarks and generalize to hidden
benchmarks.

Public designs:

- `aes_cipher_top`
- `jpeg_encoder`
- `ariane`
- `nvdla_p`
- `nvdla_c`

The score is computed by `evaluation/compute_score.py`:

```text
Sfinal = SPPA - PERC - R - Davg - Poverflow
```

Where:

- `SPPA` rewards TNS improvement, dynamic power reduction, and leakage power
  reduction.
- `PERC` penalizes slew, capacitance, and fanout violations.
- `R` penalizes OpenROAD tool runtime and flow runtime.
- `Davg` penalizes average logic-cell displacement versus the baseline DEF.
- `Poverflow` penalizes global routing overflow.

Primary success criterion: improve total score across all public designs without
creating a fragile, design-specific hack that is likely to fail hidden designs.

## 2. Optimization Priorities

Use this priority order when judging candidate changes:

1. Improve TNS substantially.
2. Do not introduce or increase slew, capacitance, or fanout violations.
3. Keep global routing overflow at zero.
4. Keep average cell displacement small.
5. Reduce dynamic and leakage power when timing is not harmed.
6. Avoid runtime regressions unless the score gain clearly pays for them.
7. Prefer simple, localized changes in OpenROAD resizer behavior over broad
   rewrites.

WNS is useful diagnostic information, but the scoring script directly rewards
TNS, not WNS. Do not optimize WNS at the expense of score.

## 3. Allowed Work

Expected edit area:

- `OpenROAD/src/rsz/`

Likely useful files include:

- `OpenROAD/src/rsz/src/RepairSetup.cc`
- `OpenROAD/src/rsz/src/RepairSetup.hh`
- `OpenROAD/src/rsz/src/Resizer.cc`
- `OpenROAD/src/rsz/src/SizeUpMove.cc`
- `OpenROAD/src/rsz/src/SizeDownMove.cc`
- `OpenROAD/src/rsz/src/BufferMove.cc`
- `OpenROAD/src/rsz/src/CloneMove.cc`
- `OpenROAD/src/rsz/src/SplitLoadMove.cc`
- `OpenROAD/src/rsz/src/VTSwapMove.cc`
- `OpenROAD/src/rsz/src/SwapPinsMove.cc`
- `OpenROAD/src/rsz/src/RecoverPower.cc`

Do not edit evaluation scripts, benchmark inputs, library files, or scoring code
to make results look better. Those files are ground truth for local evaluation.

If a helper script is needed, keep it under a clearly named local experiment
directory and do not mix it into OpenROAD production code.

## 4. Contest Baseline Facts

Baseline metrics are in `benchmarks/<design>/metrics.csv`.

Important public-design characteristics:

- `aes_cipher_top`, `jpeg_encoder`, and `nvdla_p` start with no slew, cap, or
  fanout violations. New violations on these designs are especially expensive.
- `ariane` and `nvdla_c` start with slew violations. Reducing those violations
  can help, but timing and overflow must still be protected.
- Baseline global routing overflow is zero for all public designs. Any overflow
  is a direct score penalty and a hidden-benchmark risk.
- Runtime is part of the score. Avoid algorithms whose improvement comes only
  from excessive repeated full timing updates or exhaustive search.

## 5. Experiment Loop

Each iteration tests one idea. Do not combine unrelated changes in one candidate.

1. Inspect current state:
   - `git status --short`
   - current branch and latest commit
   - latest `contest_results.tsv` or equivalent notes, if present
   - best score per design so far
2. Choose one focused hypothesis.
3. Edit the minimum OpenROAD source needed for that hypothesis.
4. Build OpenROAD.
5. Evaluate the changed tool on the public designs.
6. Compute score for each design.
7. Record the result.
8. Keep the candidate only if it improves aggregate score or reveals a clearly
   useful partial direction worth isolating in a follow-up.
9. Revert losing source changes before trying the next unrelated idea.

Never keep a change because it is interesting. Keep it because the score and
logs justify it.

## 6. Build And Evaluation Commands

Build from the OpenROAD tree:

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/OpenROAD
./etc/Build.sh
```

Evaluate one design:

```bash
cd /root/MLCAD26-Contest-Scripts-Benchmarks/evaluation
source eval.sh <design_name>
python3 compute_score.py \
  --design_name <design_name> \
  --contest_post_dir <path_to_candidate_post_opt_dir> \
  --metrics <path_to_candidate_metrics.csv>
```

For local candidate outputs, use unique folders so previous results are not
overwritten. Keep paths and commands in the result log so runs are reproducible.

If a command fails:

- Read the first real compiler, linker, Tcl, or Python error.
- Fix only the cause of that failure.
- If the candidate idea itself is flawed, abandon and revert it.

## 7. Result Log Format

Maintain an untracked `contest_results.tsv` in the repo root.

Use tab-separated columns:

```text
candidate	commit	design	sfinal	tns_norm	dpower_norm	lpower_norm	perc	runtime_penalty	davg	overflow	status	description
```

Status values:

- `keep`: improves aggregate score or is the current best for at least one
  design without unacceptable regressions.
- `discard`: builds and runs but is worse overall.
- `crash`: does not build, crashes, times out, or produces invalid output.
- `probe`: diagnostic run that intentionally measures behavior but should not be
  considered a candidate.

Descriptions must be short and factual, for example:

```text
cand_014	abc1234	ariane	0.182	0.210	-0.003	0.001	0.000	0.018	0.006	0.000	keep	raise setup repair gain threshold for sizeup
```

## 8. Candidate Strategy

Start conservative. The public score strongly punishes side effects.

High-value directions:

- Tune repair setup move ordering so high-impact sizeup/buffer/clone moves are
  considered before lower-value or high-displacement moves.
- Make move acceptance more score-aware: reject timing fixes that create large
  power, displacement, violation, or congestion risk.
- Improve critical-path targeting using slack, TNS contribution, fanout, load,
  and transition information already available in resizer data structures.
- Add bounded design-adaptive thresholds based on benchmark size and violation
  profile, not hard-coded design names.
- Reduce unnecessary repeated work in timing repair loops when the same endpoint
  or net stops improving.
- Improve power recovery after timing repair, but only when TNS and violations
  remain protected.
- Explore Vt swaps and downsizing for leakage/dynamic power after timing is
  stable.
- Use buffering, cloning, and split-load moves only when they improve timing
  enough to justify possible area, movement, and congestion costs.

Avoid:

- Hard-coding public design names.
- Editing metrics, score, benchmark, or evaluation files to hide regressions.
- Large refactors before a small experiment proves the direction.
- Adding new dependencies.
- Changes that require manual intervention during evaluation.
- Broad placement movement that reduces timing but loses through `Davg`.

## 9. Acceptance Rules

Use aggregate score first, then robustness.

Keep a candidate when:

- Aggregate public-design score improves, and
- no design has a severe regression that suggests hidden-design fragility, and
- routing overflow remains zero or the score gain is large enough to justify a
  targeted follow-up to remove overflow.

Discard a candidate when:

- it improves one small design but badly hurts larger designs,
- it creates new violations on previously clean designs,
- it increases runtime without a matching score gain,
- it relies on public design names or benchmark-specific constants,
- it makes code substantially more complex for a marginal score change.

If two candidates have similar score, keep the simpler one.

## 10. Debugging Checklist

When score is worse, inspect the breakdown before changing code again:

- Did `TNS_norm` improve?
- Did dynamic or leakage power get worse enough to cancel timing gain?
- Did `PERC` increase from new slew, cap, or fanout violations?
- Did `Rtool` or `Rflow` dominate the result?
- Did `Davg` become too large?
- Did any global routing overflow appear?
- Did placement remain legal?
- Did total instance count grow unexpectedly?

Use the answer to choose the next single hypothesis.

## 11. Final Deliverable Standard

The final contest solution should be a small, reviewable OpenROAD change set that:

- builds cleanly,
- runs through the official evaluation flow,
- improves aggregate public score,
- avoids benchmark-name hacks,
- preserves legal placement and zero routing overflow when possible,
- includes enough result logs to justify why the final candidate was kept.

Do not stop after one improvement. Continue iterating until interrupted or until
additional experiments repeatedly fail to beat the current best.

## 12. Submission Packaging Requirements

After choosing the winning candidate for each benchmark, package the submission
to match the contest Docker contract exactly.

Inside the Docker image, organize files as:

```text
/root/<Contestant_team_id>/app/
└── <design_name>/
    ├── <design_name>_optimizer
    ├── <design_binary>
    ├── <design_name>_optimizer.sh
    ├── README.md
    ├── src/
    └── output/
```

The evaluator will call:

```bash
/app/<design_name>/<design_name>_optimizer.sh
```

That script must create these final files:

```text
/app/<design_name>/output/<design_name>_optimized.v
/app/<design_name>/output/<design_name>_optimized.def
```

The DEF must contain legalized placement. The `.v` and `.def` files in
`output/` are the only final outputs the evaluation flow should consume.

Docker image naming:

- Alpha submission image: `<team_id>_alpha:alpha`
- Beta phase image: `<team_id>_<phase>:<phase>`
- Example beta phase 1 image: `<team_id>_beta_phase_1:beta_phase_1`

For each beta phase, include updated solutions for previous alpha/beta
benchmarks plus the new beta benchmark solution.

## 13. Per-Design Wrapper Contract

Each `<design_name>_optimizer.sh` must be deterministic and self-contained for
its design directory.

Wrapper rules:

- Be executable.
- Resolve paths relative to the script directory, not the caller's current
  working directory.
- Create `output/` if it does not exist.
- Run the design-adapted binary for that benchmark.
- Write exactly `<design_name>_optimized.v` and `<design_name>_optimized.def`
  under `/app/<design_name>/output/`.
- Exit nonzero if the binary, required inputs, or generated outputs are missing.
- Do not require interactive input, network access, or recompilation.
- Do not write final outputs outside the design-local `output/` directory.

The `src/` directory is required for artifact review even though the evaluator
will run the compiled binary rather than compile the source.

## 14. Final Candidate Export

When a candidate is selected for submission:

1. Build the final design-adapted binary.
2. Create `/root/<Contestant_team_id>/app/<design_name>/`.
3. Copy the runnable optimizer binary into the design folder.
4. Copy the exact source used to build it into `src/`.
5. Add `<design_name>_optimizer.sh` with the wrapper behavior above.
6. Add `README.md` with concise run instructions and expected outputs.
7. Generate reference outputs in `output/`.
8. Re-run local evaluation using the files in `output/`.

Do not package temporary experiment logs as required runtime inputs. Keep runtime
inputs minimal and design-local.

## 15. Submission Verification Checklist

Before declaring a Docker image ready:

- Confirm every required design has `/app/<design_name>/`.
- Confirm every design folder has an executable
  `<design_name>_optimizer.sh`.
- Run each wrapper from a clean shell and from a different current working
  directory.
- Confirm each wrapper creates:
  - `/app/<design_name>/output/<design_name>_optimized.v`
  - `/app/<design_name>/output/<design_name>_optimized.def`
- Confirm the generated DEF passes placement legality in the evaluation flow.
- Confirm `src/` exists and contains the source corresponding to the binary.
- Confirm `README.md` explains how to run the wrapper and where outputs appear.
- Confirm no wrapper depends on public benchmark absolute paths except its own
  design-local Docker path.
- Confirm beta images include all required previous-phase benchmark solutions.
