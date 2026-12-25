#!/usr/bin/env bash
# Proves the storage account is reachable only over the private network.
set -euo pipefail
RG="${1:-rg-lab-private-network}"

HOST=$(az deployment group show -g "$RG" -n main --query properties.outputs.blobHost.value -o tsv)
ACCOUNT="${HOST%%.*}"

echo "1. Public access setting (expect Disabled):"
az storage account show -g "$RG" -n "$ACCOUNT" --query publicNetworkAccess -o tsv

echo "2. Tests from inside the spoke:"
az vm run-command invoke -g "$RG" -n vm-test --command-id RunShellScript \
  --query 'value[0].message' -o tsv --scripts "
IP=\$(getent hosts $HOST | awk '{print \$1; exit}')
echo \"Address: \$IP\"
case \"\$IP\" in 10.0.1.*) echo 'PASS: name resolves to the private endpoint';; *) echo 'FAIL: name does not resolve to the private endpoint';; esac
timeout 5 bash -c \"</dev/tcp/$HOST/443\" && echo 'PASS: port 443 is open' || echo 'FAIL: port 443 is closed'
timeout 5 bash -c \"</dev/tcp/$HOST/80\" 2>/dev/null && echo 'FAIL: port 80 is open' || echo 'PASS: port 80 is blocked'
"
