locals {
  secrets = yamldecode(file("${path.module}/${var.secrets_file}"))
}

provider "bitwarden" {
  email           = local.secrets.bitwarden.email
  client_id       = local.secrets.bitwarden.client_id
  client_secret   = local.secrets.bitwarden.client_secret
  master_password = local.secrets.bitwarden.master_password
  server          = local.secrets.bitwarden.server # your Vaultwarden URL, or https://vault.bitwarden.com

  client_implementation = "embedded" # no need for the bw CLI locally
}

provider "truenas" {
  endpoint = "wss://${var.truenas_host}/api/current"
  api_key  = data.bitwarden_item_login.truenas_api_key.password
  username = var.truenas_username
  insecure = var.truenas_insecure
}
