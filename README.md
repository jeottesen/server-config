# server-config

Infrastructure as code for my homelab. OpenTofu builds a three-node Talos Linux Kubernetes cluster on Proxmox, and Argo CD deploys the cluster's apps from this repo (GitOps). Ansible configures the hypervisors and the remaining Docker Compose hosts: a NAS-based media stack behind a Traefik edge, and a sandbox VM for a coding agent. Secrets stay out of plain text through Ansible Vault, Sealed Secrets, Bitwarden lookups and encrypted OpenTofu state. Moving the Compose services onto the cluster is in progress.

```mermaid
flowchart TB
    tofu["OpenTofu + Ansible<br/>(admin workstation)"]
    web["Internet"]

    subgraph mini1["pve-mini-01"]
        cp1["k8s-cp-01 (Talos)"]
    end
    subgraph mini2["pve-mini-02"]
        cp2["k8s-cp-02 (Talos)"]
    end
    subgraph dev["pve-dev"]
        cp3["k8s-cp-03 (Talos)"]
        devbox["devbox: agent sandbox, GPU"]
    end
    subgraph nas["NAS"]
        garage["Garage S3: tofu state, backups"]
        compose["Docker Compose: Traefik, CrowdSec,<br/> media apps"]
    end

    apps["Cluster apps via Argo CD: Cilium, Traefik,<br/>cert-manager, Sealed Secrets, NetBird operator, ARC runners"]

    tofu -->|"provisions"| mini1 & mini2 & dev
    tofu -->|"encrypted state"| garage
    cp1 & cp2 & cp3 --- apps
    web -->|"tunnel"| compose
```

## References

Docker compose configuration based on guide found here:

[Smart Home Beginner Guide](https://www.smarthomebeginner.com/traefik-2-docker-tutorial/)

[Smart Home Beginner Repo](https://github.com/htpcBeginner/docker-traefik)
