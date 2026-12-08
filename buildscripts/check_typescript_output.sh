#!/bin/bash

# Type-checks the TypeScript that template packages are expected to generate: every
# `.ts` file under a test's `expected/` directory, with the TypeScript compiler in
# strict mode. The template tests prove the output matches `expected/`; this proves
# `expected/` compiles. Run from the root of the repository. Requires Node.js (npx).

set -euo pipefail

# renovate: datasource=npm depName=typescript
TYPESCRIPT_VERSION=5.9.3

if ! command -v npx >/dev/null 2>&1; then
  echo "npx not found. Install Node.js to type-check generated TypeScript."
  exit 1
fi

files=()
while IFS= read -r -d '' file; do
  files+=("$file")
done < <(find templates -path '*/tests/*/expected/*' -name '*.ts' -print0 | sort -z)

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No generated TypeScript found under templates/*/*/tests/*/expected/."
  exit 1
fi

echo "Type-checking ${#files[@]} generated TypeScript file(s) with typescript@${TYPESCRIPT_VERSION} ..."
npx --yes --package "typescript@${TYPESCRIPT_VERSION}" -- tsc \
  --noEmit \
  --strict \
  --isolatedModules \
  --target es2022 \
  --module esnext \
  "${files[@]}"
echo "  ✅ PASS: generated TypeScript compiles."
