#!/usr/bin/env bash

set -euo pipefail

module_name() {
  grep -A1 -E "module\\(" "$1/MODULE.bazel" | xargs |
    tr -d "," | awk '{print $NF}'
}

ROOT_NAME="$(module_name .)"

for module in . docs tests examples e2e e2e/smoke; do
  [[ ! -f "${module}/MODULE.bazel" ]] && continue

  pushd "${module}" > /dev/null

  echo
  if [[ "${module}" == "." ]]; then
    echo "--- [${ROOT_NAME}] --------------------------------"
  else
    echo "--- [${ROOT_NAME}/${module}] --------------------------------"
  fi
  echo

  # NOTE:
  # "no test targets" error (exit code 4) is allowed.
  # See the Bazel wrapper in tools/bazel
  bazel test //...

  popd > /dev/null
done
