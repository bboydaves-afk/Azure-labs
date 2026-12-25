# Lab 2: Governance guardrails

**Problem:** people deploy to the wrong region, forget cost tags, overspend and delete things by accident.

**Goal:** have Azure stop these mistakes, instead of finding them later.

| Mistake | Guardrail |
|---|---|
| Wrong region | Azure Policy denies it |
| Missing `CostCenter` tag | Azure Policy denies it |
| Spending too much | Budget emails at 80% actual and 100% forecast |
| Too much access | Reader role given to a group, not to individuals |
| Accidental deletion | Delete lock |

## Steps

1. Preview, then deploy.

   ```bash
   az deployment sub what-if -l eastus2 -f main.bicep -p location=eastus2 alertEmail=you@example.com
   az deployment sub create  -l eastus2 -f main.bicep -p location=eastus2 alertEmail=you@example.com
   ```

   To test read-only access, add `readerGroupId=<Entra group object ID>`.

2. Wait for the policies to start working. This can take up to about 30 minutes.
3. Run the test. It tries each mistake and checks that Azure blocks it for the right reason.

   ```bash
   ./test.sh
   ```

## Break it, then fix it

1. Remove the tag rule.

   ```bash
   az policy assignment delete -n require-tag -g rg-lab-guardrails
   ```

   The delete lock should refuse. A lock on a resource group also protects the policies assigned to it.

2. Decide what you would do in a real environment: who can remove the lock, and how you would know they did. [Lab 3](../03-security-alerting/) covers alerting on changes.

## Why it is built this way

- **Built-in policies.** Microsoft maintains them, so there is less to look after.
- **Clear denial messages.** People are told how to fix the problem, which means fewer tickets.
- **A budget is a warning, not a limit.** It emails you, but it does not stop spending.

## Clean up

```bash
az lock delete -n do-not-delete -g rg-lab-guardrails
az group delete -n rg-lab-guardrails --yes
```
