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

## Results

Deployed on 2026-12-28 to East US 2. 6 resources, 29 seconds.

![What-if preview](images/lab3-whatif.png)
![Deployment](images/lab3-deploy.png)

**Trigger it.** Opening SSH from the internet on the detached test firewall succeeded, and the activity log recorded it as `securityRules/write`. The first change was made 90 seconds after the alert rule was created and nothing fired, which is the activation delay step 3 warns about. A second change to the same rule fired the alert within a minute, and Azure Monitor lists it with the email sent.

![Trigger the alert](images/lab3-trigger.png)
![The alert fires](images/lab3-fired.png)

**Investigate.** The first two rule changes never reached the workspace. They were made within minutes of the diagnostic setting being created, before the export was live, while events from a few minutes later arrived fine. A third change to the rule was exported within minutes, and the query named the caller, the IP address and the rule. Treat the first few minutes after creating a diagnostic setting as a blind spot.

![Who changed it](images/lab3-kql.png)

**The gap, confirmed.** The trigger screenshot also shows a firewall created from a template with the same risky rule already inside it. The activity log recorded that as `networkSecurityGroups/write`, not `securityRules/write`, so the alert stayed silent for it. The fix is a second alert on that operation, which is left as the exercise below.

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
