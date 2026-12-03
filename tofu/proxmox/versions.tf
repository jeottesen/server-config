terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.104.0"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "0.12.0"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = ">= 0.23.0"
    }
  }
  # Run this to init. Only needed on first run or when changed.
  # `tofu init -backend-config=../garage.s3.tfbackend`
  backend "s3" {
    key = "proxmox/terraform.tfstate"
  }
  encryption {
    key_provider "pbkdf2" "main" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "main" {
      keys = key_provider.pbkdf2.main
    }

    state {
      method = method.aes_gcm.main
      enforced = true
    }

    plan {
      method = method.aes_gcm.main
    }
  }
}

variable "state_passphrase" {
  description = "Passphrase for OpenTofu state and plan encryption"
  type        = string
  sensitive   = true
}

provider "proxmox" {
  endpoint  = try(ephemeral.bitwarden_item_login.pve_mini_01_api.uri[0].value, null)
  api_token = "${ephemeral.bitwarden_item_login.pve_mini_01_api.username}=${ephemeral.bitwarden_item_login.pve_mini_01_api.password}"
  insecure  = true
}

provider "proxmox" {
  alias     = "pve_mini_02"
  endpoint  = try(ephemeral.bitwarden_item_login.pve_mini_02_api.uri[0].value, null)
  api_token = "${ephemeral.bitwarden_item_login.pve_mini_02_api.username}=${ephemeral.bitwarden_item_login.pve_mini_02_api.password}"
  insecure  = true
}

# pve-dev Provider
provider "proxmox" {
  alias     = "pve_dev"
  endpoint  = try(ephemeral.bitwarden_item_login.pve_dev_api.uri[0].value, null)
  api_token = "${ephemeral.bitwarden_item_login.pve_dev_api.username}=${ephemeral.bitwarden_item_login.pve_dev_api.password}"
  insecure  = true
}

