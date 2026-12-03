terraform {
  required_providers {
    netbird = {
      source = "registry.terraform.io/netbirdio/netbird"
      version = "0.0.11"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = ">= 0.23.0"
    }
  }
  # Run this to init. Only needed on first run or when changed.
  # `tofu init -backend-config=../garage.s3.tfbackend`
  backend "s3" {
    key = "netbird/terraform.tfstate"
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

provider "netbird" {
  token = ephemeral.bitwarden_item_login.netbird_token.password
}