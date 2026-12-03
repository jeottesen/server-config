resource "proxmox_network_linux_bridge" "storage_pve_mini_01" {
  node_name = "pve-mini-01"
  name      = "vmbr1"
  address   = "10.5.40.10/24"
  ports     = ["nic1"]   
  comment   = "2.5Gb storage network,  isolated"
  autostart = true
}

resource "proxmox_network_linux_bridge" "storage_pve_mini_02" {
  provider  = proxmox.pve_mini_02
  node_name = "pve-mini-02"
  name      = "vmbr1"
  address   = "10.5.40.11/24"
  ports     = ["nic1"]   
  comment   = "2.5Gb storage network,  isolated"
  autostart = true
}

resource "proxmox_network_linux_bridge" "storage_pve_dev" {
  provider  = proxmox.pve_dev
  node_name = "pve-dev"
  name      = "vmbr1"
  address   = "10.5.40.12/24"
  ports     = ["nic1"]   
  comment   = "2.5Gb storage network,  isolated"
  autostart = true
}