#!/usr/bin/env bash
# Tries to break each rule. A new policy can take a while to start working.
set -uo pipefail
RG="${1:-rg-lab-guardrails}"
OTHER_REGION="${2:-westeurope}"
REGION=$(az group show -n "$RG" --query location -o tsv) || exit 1

expect_block() { # description, text the error must contain, command...
  local what="$1" reason="$2" out; shift 2
  if out=$("$@" 2>&1); then echo "FAIL: $what was allowed"
  elif grep -qi "$reason" <<<"$out"; then echo "PASS: $what was blocked"
  else echo "UNCLEAR: $what failed for another reason:"; echo "$out" | head -3; fi
}

expect_block "a resource with no tag" "RequestDisallowedByPolicy" \
  az network nsg create -g "$RG" -n nsg-no-tag -l "$REGION"
expect_block "a resource in $OTHER_REGION" "RequestDisallowedByPolicy" \
  az network nsg create -g "$RG" -n nsg-wrong-region -l "$OTHER_REGION" --tags CostCenter=Lab

if az network nsg create -g "$RG" -n nsg-good -l "$REGION" --tags CostCenter=Lab -o none; then
  echo "PASS: a correct resource was allowed"
  expect_block "deleting a locked resource" "ScopeLocked" \
    az network nsg delete -g "$RG" -n nsg-good
else
  echo "FAIL: a correct resource was blocked"
fi
