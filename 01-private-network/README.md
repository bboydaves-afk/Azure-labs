# Lab 1: Private network

**Problem:** company files sit in a storage account that anyone on the internet can try to reach.

**Goal:** make storage reachable only from inside the network, and prove it.

```mermaid
flowchart LR
    NET[Internet] -. blocked .-> ST[(Storage account)]
    subgraph Spoke [Spoke network 10.1.0.0/16]
        VM[Test VM, no public IP]
    end
    subgraph Hub [Hub network 10.0.0.0/16]
        PE[Private endpoint]
    end
    VM -- peering, port 443 only --> PE --> ST
```

## Steps

1. Create the resource group.

   ```bash
   az group create -n rg-lab-private-network -l eastus2
   ```

2. Preview the changes, then deploy.

   ```bash
   KEY="$(cat ~/.ssh/id_rsa.pub)"
   az deployment group what-if -g rg-lab-private-network -f main.bicep -p sshPublicKey="$KEY"
   az deployment group create  -g rg-lab-private-network -n main -f main.bicep -p sshPublicKey="$KEY"
   ```

   No SSH key yet? Run `ssh-keygen -t rsa -b 4096` first. If the VM size is not available, add `-p vmSize=<another size>`.

3. Run the test. It checks from inside the network that the storage name gives a private address, port 443 is open and port 80 is blocked.

   ```bash
   ./test.sh
   ```

## Break it, then fix it

1. Delete the DNS link for the spoke.

   ```bash
   az network private-dns link vnet delete -g rg-lab-private-network \
     -z privatelink.blob.core.windows.net -n link-spoke --yes
   ```

2. Run `./test.sh` again. The network path is still fine, but the name should no longer give the private address. Cached answers can delay this by a few minutes.
3. Fix it by deploying again. The template puts back only what is missing.

**The lesson:** when a private endpoint "doesn't work", check DNS before the firewall.

## Results

Deployed on 2026-12-28 to East US 2. 14 resources, 1 minute 8 seconds.

- `Standard_B1s` had no capacity in East US 2 that day, so the deployment used `-p vmSize=Standard_D2als_v7`, as the note in step 2 suggests.
- A test run 60 seconds after the deployment reported port 443 closed. The same test a few minutes later passed, so give a new private endpoint a moment to settle before trusting a failure.

![What-if preview](images/lab1-whatif.png)
![Deployment](images/lab1-deploy.png)

**Test.** The name resolves to the private endpoint at 10.0.1.4, port 443 is open and port 80 is blocked.

![Test](images/lab1-test.png)

**Break it.** With the spoke DNS link gone, the name resolves to the storage account's public address instead. The test fails on DNS, and it also reports ports 443 and 80 open, because the public endpoint still accepts a TCP connection. The firewall on the storage account works at the service layer, so requests are refused there. The VM's resolver cache was flushed so the change showed up straight away.

![Break it](images/lab1-break.png)

**Fix it.** Deploying the template again put back only the missing link, and the test passed.

![Fix it](images/lab1-fix.png)

## Why it is built this way

- **Private endpoint, not an IP allow list.** The public door is closed, so there is no list to maintain.
- **NSG rules on the endpoint subnet.** Network policies must be turned on there, or the rules are ignored.
- **No public IP on the VM.** Tests use Azure Run Command, so SSH is never open to the internet.
- **No storage keys.** Access needs an Entra ID identity.

## Clean up

```bash
az group delete -n rg-lab-private-network --yes
```
