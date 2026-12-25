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

## Why it is built this way

- **Private endpoint, not an IP allow list.** The public door is closed, so there is no list to maintain.
- **NSG rules on the endpoint subnet.** Network policies must be turned on there, or the rules are ignored.
- **No public IP on the VM.** Tests use Azure Run Command, so SSH is never open to the internet.
- **No storage keys.** Access needs an Entra ID identity.

## Clean up

```bash
az group delete -n rg-lab-private-network --yes
```
