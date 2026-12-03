variable "proxmox_cloud_image_url" {
  description = "The URL to the Debian cloud-init image"
  type        = string
  default     = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
}