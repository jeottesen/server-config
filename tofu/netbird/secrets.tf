provider "bitwarden" {
  client_implementation = "embedded"
}

ephemeral "bitwarden_item_login" "netbird_token" {
  search = "netbird_token"
}