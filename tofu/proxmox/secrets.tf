provider "bitwarden" {
  client_implementation = "embedded"
}

ephemeral "bitwarden_item_login" "pve_mini_01_api" {
  search = "pve_mini_01_api"
}

ephemeral "bitwarden_item_login" "pve_mini_02_api" {
  search = "pve_mini_02_api"
}

ephemeral "bitwarden_item_login" "pve_dev_api" {
  search = "pve_dev_api"
}