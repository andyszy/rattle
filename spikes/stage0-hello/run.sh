#!/bin/bash
# Builds app/main.rt with stage 0 (AnTT alone) in a Linux arm64 container, then runs it under x86-64 emulation.
# Needs Docker Desktop. First builds the rattle-dev image and AnTT for Linux (about 12 minutes), then about 10 for core.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd) repo=$(cd "$here/../.." && pwd)

docker build -q -t rattle-dev - <<'END'
FROM rust:1-bookworm
RUN apt-get update -qq && apt-get install -y -qq gawk >/dev/null && rm -rf /var/lib/apt/lists/*
END

# Fat LTO's final link needs more than Docker Desktop's default 8 GB, so build without it.
docker run --rm --platform linux/arm64 -v "$repo":/rattle -v rattle-cargo:/usr/local/cargo -v rattle-target:/target \
  -e CARGO_TARGET_DIR=/target -w /rattle/antt rattle-dev \
  cargo build --release -p antt --config profile.release.lto=false --config profile.release.codegen-units=16

docker run --rm --platform linux/arm64 -v "$repo":/rattle -v rattle-target:/target \
  -e ANTT=/target/release/antt -e JOBS=2 -e JOB_MEMORY=3 -e WORK=/rattle/spikes/stage0-hello/work \
  -w /rattle/spikes/stage0-hello rattle-dev /rattle/rattle/reference/stage0/stage0.sh --unproved crates app.bin

docker run --rm --platform linux/amd64 -v "$here":/w debian:bookworm-slim sh -c '/w/app.bin; echo "exit status: $? (7 means all three checks held)"'
