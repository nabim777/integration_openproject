#!/bin/bash

# SPDX-FileCopyrightText: 2026 Jankari Tech Pvt. Ltd.
# SPDX-License-Identifier: AGPL-3.0-or-later

SCRIPT_DIR="$(dirname "$0")"
REPORTS_DIR="${SCRIPT_DIR}/reports"
EXPECTED_FAILURES_FILE="$REPORTS_DIR/expected-failures.txt"
FAILURES_FILE="$REPORTS_DIR/failures.txt"
UNEXPECTED_PASSES_FILE="$REPORTS_DIR/unexpected-passes.txt"

# options for behat command
BEHAT_OPTIONS=(-f pretty)

if [ -n "$BEHAT_FILTER_TAGS" ]; then
  BEHAT_OPTIONS+=(--tags "$BEHAT_FILTER_TAGS")
fi

function run_test() {
  local args=("${BEHAT_OPTIONS[@]}")
  if [ -n "$BEHAT_FEATURE_PATH" ]; then
    args+=("$BEHAT_FEATURE_PATH")
  fi
  composer run test:api -- "${args[@]}"
}
# run_test

# BEHAT_FEATURE_PATH=tests/acceptance/features/api/directUpload.feature:15

# Run two workers in parallel by specifying WORKER1_PATH and WORKER2_PATH
# or by setting BEHAT_WORKERS=2. Each worker runs a separate behat invocation
# with its own feature path (no tags required).
function run_two_workers() {
  local p1 p2
  p1="${WORKER1_PATH:-$SCRIPT_DIR/../features/api/capabilities.feature}"
  p2="${WORKER2_PATH:-$SCRIPT_DIR/../features/api/directUploadPrepare.feature}"

  # p1="tests/acceptance/features/api/capabilities.feature"
  # p2="tests/acceptance/features/api/directUploadPrepare.feature"

  rm -rf "$REPORTS_DIR"

  echo "Starting worker 1: $WORKER1_PATH"
  composer run test:api  \
      --profile "$SCRIPT_DIR/config/behat.yml" \
      "$WORKER1_PATH" &

  PID1=$!


  echo "Starting worker 2: $WORKER2_PATH"
  composer run test:api  \
      --profile "$SCRIPT_DIR/config/behat.yml" \
      "$WORKER2_PATH" &

  PID2=$!

  ( export BEHAT_FEATURE_PATH="$p1"; run_test ) &
  pid1=$!

  ( export BEHAT_FEATURE_PATH="$p2"; run_test ) &
  pid2=$!

  wait $pid1
  status1=$?
  wait $pid2
  status2=$?

  # if either worker failed, mark as failure
  if [ $status1 -ne 0 ] || [ $status2 -ne 0 ]; then
    exit_code=1
  else
    exit_code=0
  fi

  # local args=("${BEHAT_OPTIONS[@]}")
  # if [ -n "$BEHAT_FEATURE_PATH" ]; then
  #   args+=("$BEHAT_FEATURE_PATH")
  # fi
  # composer run test:api -- "${args[@]}"
}

run_two_workers

# cleanup reports directory
rm -rf "$REPORTS_DIR"

# run the tests
# if [ "${BEHAT_WORKERS}" = "2" ] || [ -n "${WORKER1_PATH}" ] || [ -n "${WORKER2_PATH}" ]; then
#   run_two_workers
# else
#   run_test
#   exit_code=$?
# fi

exit_code=$?

if [ ! -f "$FAILURES_FILE" ] && [ ! -f "$UNEXPECTED_PASSES_FILE" ]; then
  # pass the test execution if the exit code is 1
  # but there are expected failures defined.
  if [ $exit_code -eq 1 ] && [ -s "$EXPECTED_FAILURES_FILE" ]; then
    exit_code=0
  fi
else
  if [ -s "$FAILURES_FILE" ]; then
    echo ""
    echo "[ERROR] Failed scenarios:"
    cat "$FAILURES_FILE"
    exit_code=1
  fi
  if [ -s "$UNEXPECTED_PASSES_FILE" ]; then
    echo ""
    echo "[ERROR] Unexpected passed scenarios:"
    cat "$UNEXPECTED_PASSES_FILE"
    exit_code=1
  fi
fi

if [ -s "$EXPECTED_FAILURES_FILE" ]; then
  echo ""
  echo "[INFO] Expected failed scenarios:"
  cat "$EXPECTED_FAILURES_FILE"
fi

echo ""
exit $exit_code