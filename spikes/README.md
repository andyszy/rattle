# Spikes

Three spikes from 2026-12-18, run on an M4 Pro Mac (arm64, 24 GB). The aim was to learn AnTT and Rattle well enough to judge them, with models of code from Rabbithole, the school's TypeScript app. The full Rattle compiler needs x86-64 Linux, 32 GiB and four to six hours to bootstrap, so nothing here proves a contract on `.rt` code. That needs the compiler.

## Setup notes

- **AnTT builds natively on Apple Silicon.** `cargo build --release -p antt` in `antt/` took 9m39s. On macOS it runs without its proof cache, since it finds its own executable through `/proc/self/exe`. It says verdicts are unaffected, and everything here checks in under a second anyway.
- **In Docker Desktop's default 8 GB VM, the fat-LTO link is killed for memory.** `--config profile.release.lto=false --config profile.release.codegen-units=16`, which `bootstrap.sh` itself uses when it's given a compiler, builds in about 2 minutes.
- **Docker's x86-64 emulation reports AVX2** and runs what Rattle emits.

## antt-tenancy

A toy model of who may read a scholar's record: roles, school memberships and suspension. It has four theorems, including that staff reach a scholar only through a membership at the scholar's school and that ending a membership never grants a read. All 11 declarations check in 0.4 s, and every proof is one line (`grind_qf`, plus one induction). Four deliberately broken rules each made the matching theorem fail.

## antt-credit

A model of `ancestorWeights` from Rabbithole's practice engine (`convex/lib/practice/implicitCredit.ts`). It walks a prerequisite graph with a worklist and fuel for termination, and has three theorems for every input: the answered skill is never credited, every credited weight is at or above the 0.1 floor, and none exceeds 1.0. It runs to 153 lines: 60 of model, 81 of proof and 12 for a sample run that computes by `refl`. A Claude subagent wrote it with the `antt` skill in about 4 minutes and 10 checker runs. Taking out the self-skip or the floor prune makes the proof fail.

The proof is about the model, so `probe.mjs` checks the same three properties against the real TypeScript on 20,000 random graphs, with cycles, self-loops and NaN or infinite weights. It found 0 violations, and it reports 10,856 when the floor in the check is raised to 0.3. To run it, bundle the module with esbuild beside it as `implicitCredit.mjs`.

## stage0-hello

A small core-only Rattle program, built by stage 0 with nothing but AnTT, inside a Linux arm64 container. It took 9.5 minutes, gave a 110 KB x86-64 executable, and that returns 7 under emulation, as it should. Stage 0 checks no contracts, so this proves nothing about the program. It shows that the language front end and the verified bootstrap backend run without the full toolchain. Stage 0 first checks the backend's theorem, which took 7.8 s on macOS. `run.sh` reproduces all of it.
