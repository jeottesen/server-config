variable "home_local_domains" {
  description = "The home domains."
  type        = list(string)
}

variable "home_dns_server" {
  description = "Resolver that answers the home domain."
  type        = string
}