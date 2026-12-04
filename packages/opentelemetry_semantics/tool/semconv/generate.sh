#!/usr/bin/env bash
# Copyright The OpenTelemetry Authors
# SPDX-License-Identifier: Apache-2.0
#
# Generates the Dart semantic-convention code in lib/src/ with OTel Weaver,
# one pass of the `dart` target per registry:
#
#   lib/src/core/    from the core registry   (open-telemetry/semantic-conventions),
#                    exported by lib/opentelemetry_semantics.dart
#   lib/src/client/  from the client registry (open-telemetry/semantic-conventions-client-side),
#                    exported by lib/client.dart
#
# The result is formatted, and `dart analyze` must report no issue in lib/.
#
# Usage:
#   tool/semconv/generate.sh          regenerate in place
#   tool/semconv/generate.sh --check  fail if the committed code is out of date
#
# Needs Docker and network access. Run from anywhere.
set -euo pipefail

# --- Pins -------------------------------------------------------------------

# Weaver, pinned by digest: a tag can be moved to another image, a digest cannot.
WEAVER_IMAGE="otel/weaver:v0.28.0@sha256:5857bb81d8cc7ed608cdcae37c4b459eb020f21dd4acade35f7933cd6762fbcc"

# Core registry.
CORE_REPO="https://github.com/open-telemetry/semantic-conventions"
CORE_REF="v1.45.0"

# Client registry, pinned to a main commit instead of a release tag. The only
# release, v0.1.0-dev, depends on an unreleased core commit; main depends on
# core v1.45.0, the same core we generate above. Switch to a tag once the
# client registry releases one that depends on a core release.
CLIENT_REPO="https://github.com/open-telemetry/semantic-conventions-client-side"
CLIENT_REF="e04c139e3b093c37496e8a820f3a2eb514c87ce5"

# --- Setup ------------------------------------------------------------------

MODE="${1:-generate}"
if [ "$MODE" != "generate" ] && [ "$MODE" != "--check" ]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

PKG_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TEMPLATES="$PKG_ROOT/tool/semconv/templates"
OUT_DIRS=(core client) # under lib/src/, owned entirely by this script

# Generate into a temporary directory first. --check compares it with lib/src/;
# a regenerate replaces the generated directories with it. It is inside the
# package (in the ignored .dart_tool/), so `dart format` uses the package's
# language version.
mkdir -p "$PKG_ROOT/.dart_tool"
WORK="$(mktemp -d "$PKG_ROOT/.dart_tool/semconv.XXXXXX")"
LOGS="$(mktemp -d)"
trap 'rm -rf "$WORK" "$LOGS"' EXIT

# On Linux, run as the host user so the files are not owned by root. Weaver
# then needs a writable home for its download cache.
DOCKER_USER_ARGS=()
if [ "$(uname -s)" = "Linux" ]; then
  DOCKER_USER_ARGS=(--user "$(id -u):$(id -g)" --env HOME=/tmp)
fi

# generate <core|client> <repo> <ref>
#
# Weaver prints many upstream warnings (e.g. "definition/2 is not yet stable")
# that we cannot act on, so its output goes to a log shown only on failure.
generate() {
  echo "Generating lib/src/$1/ from $2@$3"
  local log="$LOGS/$1.log"
  # The `+` form expands an empty array safely under `set -u` in bash 3.2,
  # the version macOS ships.
  if ! docker run --rm ${DOCKER_USER_ARGS[@]+"${DOCKER_USER_ARGS[@]}"} \
    --volume "$TEMPLATES:/templates:ro" \
    --volume "$WORK:/out" \
    "$WEAVER_IMAGE" \
    registry generate --v2 \
    --registry "$2@$3[model]" \
    --templates /templates \
    --param "registry=$1" \
    --param "docs_url=$2/blob/$3" \
    dart /out >"$log" 2>&1; then
    cat "$log" >&2
    echo "Weaver failed for $1." >&2
    exit 1
  fi
}

# --- Generate ---------------------------------------------------------------

generate core "$CORE_REPO" "$CORE_REF"
generate client "$CLIENT_REPO" "$CLIENT_REF"

for dir in "${OUT_DIRS[@]}"; do
  if [ ! -d "$WORK/$dir" ]; then
    echo "Weaver produced no $dir/ directory." >&2
    exit 1
  fi
done
dart format "$WORK" >/dev/null

# analyze: fail if `dart analyze` reports any issue in lib/, which then holds
# the generated code.
analyze() {
  if ! (cd "$PKG_ROOT" && dart analyze --fatal-infos lib); then
    echo "The generated code has analyzer issues." >&2
    exit 1
  fi
}

if [ "$MODE" = "--check" ]; then
  stale=0
  for dir in "${OUT_DIRS[@]}"; do
    # Paths relative to the package: "Only in lib/src/core: x.dart".
    if ! (cd "$PKG_ROOT" && diff -rq "${WORK#"$PKG_ROOT"/}/$dir" "lib/src/$dir" >&2); then
      stale=1
    fi
  done
  if [ "$stale" -ne 0 ]; then
    echo "Generated code in lib/src/ is out of date (files above)." >&2
    echo "Run tool/semconv/generate.sh and commit the result." >&2
    exit 1
  fi
  analyze
  echo "Generated code is up to date."
  exit 0
fi

# Replace the generated directories, keeping the old ones until the new code
# passes `dart analyze`. On failure the old code is put back.
BACKUP="$WORK/.previous"
mkdir -p "$BACKUP"
for dir in "${OUT_DIRS[@]}"; do
  if [ -d "$PKG_ROOT/lib/src/$dir" ]; then
    mv "$PKG_ROOT/lib/src/$dir" "$BACKUP/$dir"
  fi
  cp -R "$WORK/$dir" "$PKG_ROOT/lib/src/$dir"
done
if ! (cd "$PKG_ROOT" && dart analyze --fatal-infos lib); then
  for dir in "${OUT_DIRS[@]}"; do
    rm -rf "${PKG_ROOT:?}/lib/src/$dir"
    if [ -d "$BACKUP/$dir" ]; then
      mv "$BACKUP/$dir" "$PKG_ROOT/lib/src/$dir"
    fi
  done
  echo "The generated code has analyzer issues; lib/src/ is unchanged." >&2
  exit 1
fi
echo "Done."
