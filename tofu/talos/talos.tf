# --- Talos cluster: secrets, shared control-plane config, nodes, bootstrap, kubeconfig ---
module "talos_image" {
  source = "../modules/talos_image"
}

locals {
  cluster_name       = "samurai-cluster"
  cluster_vip        = "192.168.50.214"
  kubernetes_version = "v1.37.1"

  talos_installer = module.talos_image.installer
  talos_nodes = {
    "k8s-cp-01" = "192.168.50.215"
    "k8s-cp-02" = "192.168.50.216"
    "k8s-cp-03" = "192.168.50.217"
  }
}

resource "talos_machine_secrets" "this" {
  talos_version = module.talos_image.talos_version
}

data "talos_client_configuration" "this" {
  cluster_name         = local.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = values(local.talos_nodes)
  nodes                = values(local.talos_nodes)
}



data "talos_machine_configuration" "controlplane" {
  cluster_name       = local.cluster_name
  cluster_endpoint   = "https://${local.cluster_vip}:6443"
  machine_type       = "controlplane"
  machine_secrets    = talos_machine_secrets.this.machine_secrets
  talos_version      = module.talos_image.talos_version
  
  kubernetes_version = local.kubernetes_version

  config_patches = [
    templatefile("${path.module}/patches/install.yaml", { installer = local.talos_installer }),
    file("${path.module}/patches/scheduling.yaml"),
    templatefile("${path.module}/patches/vip.yaml", { vip = local.cluster_vip }),
    file("${path.module}/patches/cilium.yaml"),

    # Cilium is applied by Talos at bootstrap, because nodes can't go Ready (and Argo
    # can't run) without a CNI. Argo CD adopts it afterwards from k8s-apps/cilium.
    # Talos only creates these objects, it never updates or deletes them.
    # Rendered with: helm template cilium . -n kube-system > ../../tofu/talos/cilium-manifest.yaml
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeInlineManifestConfig"
      name       = "cilium"
      manifest   = file("${path.module}/cilium-manifest.yaml")
    }),

    file("${path.module}/patches/longhorn.yaml"),
    file("${path.module}/patches/swap.yaml"),
    file("${path.module}/patches/kubelet.yaml")
  ]
}

# Built locally from the secrets, so draining on upgrade has no dependency on the bootstrapped cluster
ephemeral "talos_cluster_kubeconfig" "this" {
  cluster_name    = local.cluster_name
  machine_secrets = talos_machine_secrets.this.machine_secrets
  endpoint        = "https://${local.cluster_vip}:6443"
}

# One resource per node, chained so upgrades go one node at a time and etcd keeps quorum
resource "talos_machine" "cp_01" {
  node                  = local.talos_nodes["k8s-cp-01"]
  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.controlplane.machine_configuration
  image                 = local.talos_installer
  kubeconfig_wo         = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw

  ignore_kubernetes_upgrade_drift = true
}

resource "talos_machine" "cp_02" {
  depends_on = [talos_machine.cp_01]

  node                  = local.talos_nodes["k8s-cp-02"]
  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.controlplane.machine_configuration
  image                 = local.talos_installer
  kubeconfig_wo         = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw

  ignore_kubernetes_upgrade_drift = true
}

resource "talos_machine" "cp_03" {
  depends_on = [talos_machine.cp_02]

  node                  = local.talos_nodes["k8s-cp-03"]
  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.controlplane.machine_configuration
  image                 = local.talos_installer
  kubeconfig_wo         = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw

  ignore_kubernetes_upgrade_drift = true
}

resource "talos_cluster" "this" {
  depends_on = [talos_machine.cp_01, talos_machine.cp_02, talos_machine.cp_03]
  

  node                 = local.talos_nodes["k8s-cp-01"]
  control_plane_nodes  = values(local.talos_nodes)
  client_configuration = talos_machine_secrets.this.client_configuration
  kubernetes_version   = local.kubernetes_version
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on = [talos_cluster.this]

  node                 = local.talos_nodes["k8s-cp-03"]
  client_configuration = talos_machine_secrets.this.client_configuration
}