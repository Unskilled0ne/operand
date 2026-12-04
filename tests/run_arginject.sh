#!/usr/bin/env bash
# Run the operand argument-injection proof in a pinned Python image; argparse is
# the real option-parsing engine.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim python3 -I tests/test_operand.py
