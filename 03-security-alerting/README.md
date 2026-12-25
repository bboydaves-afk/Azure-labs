# Lab 3: Security alerting

**Problem:** someone opens a firewall rule to fix something quickly, and nobody notices.

**Goal:** send an email when a rule changes, and be able to find out who did it.

```mermaid
flowchart LR
    A[NSG rule changes] --> B[Activity log]
    B --> C[Alert rule] --> D[Email]
    B --> E[Log Analytics] --> F[Query: who, when, where from]
```

## Steps

1. Preview, then deploy.

   ```bash
   az deployment sub what-if -l eastus2 -f main.bicep -p location=eastus2 alertEmail=you@example.com
   az deployment sub create  -l eastus2 -f main.bicep -p location=eastus2 alertEmail=you@example.com
   ```

2. Make a risky change. This firewall is not attached to anything, so nothing is exposed.

   ```bash
   az network nsg rule create -g rg-lab-alerting --nsg-name nsg-alert-test -n Open-SSH \
     --priority 100 --access Allow --protocol Tcp --direction Inbound \
     --source-address-prefixes Internet --destination-port-ranges 22
   ```

3. Wait for the email. A new alert rule can take a few minutes to become active, so if nothing arrives, change the rule again.
4. Investigate. In the portal, open the `log-lab-alerting` workspace, choose **Logs**, and run [`who-changed-it.kql`](who-changed-it.kql). It shows who made the change and from which IP address.

## Find the gap

The alert watches for changes to a single rule. Create a new firewall with the risky rule already inside it, using a template, and Azure records a different operation: `Microsoft.Network/networkSecurityGroups/write`.

Test whether the alert catches that, then add a second alert for the other operation.

**The lesson:** test an alert against more than one way of doing the same thing.

## Why it is built this way

- **It covers the whole subscription.** New firewalls are included automatically.
- **Email for speed, logs for evidence.** The alert says something happened. The query shows who and when.
- **A daily limit on log data.** It keeps a small lab from creating a surprise bill.

## Clean up

```bash
az monitor diagnostic-settings subscription delete -n lab-activity-to-logs --yes
az group delete -n rg-lab-alerting --yes
```
