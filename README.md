# Azure labs

[![Validate Bicep](https://github.com/bboydaves-afk/azure-labs/actions/workflows/validate.yml/badge.svg)](https://github.com/bboydaves-afk/azure-labs/actions/workflows/validate.yml)

Three small Azure environments, written as code. Each one solves a problem an IT team really has, and comes with a test to run and something to break and fix.

| Lab | Problem it solves | Skills | Deployed |
|---|---|---|---|
| [1. Private network](01-private-network/) | Storage should not be reachable from the internet | Hub-and-spoke, peering, NSGs, private endpoints, private DNS | [2026-12-28](01-private-network/#results) |
| [2. Governance guardrails](02-governance-guardrails/) | People deploy to the wrong region, skip tags and overspend | Azure Policy, RBAC, budgets, locks | [2026-12-28](02-governance-guardrails/#results) |
| [3. Security alerting](03-security-alerting/) | Nobody notices when a firewall rule changes | Azure Monitor, Log Analytics, KQL, action groups | [2026-12-28](03-security-alerting/#results) |

Every change is compiled and linted by GitHub Actions. "Deployed" links to the results in each lab's README, with the real output from my Azure subscription.

## Before you start

- An Azure subscription for testing, not a work or production one
- The Azure CLI, signed in with `az login`, or Azure Cloud Shell
- Bash, for the test scripts
- Contributor rights for lab 1, and Owner for labs 2 and 3

Some resources cost money while they exist. Run the cleanup step at the end of each lab.
