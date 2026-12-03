# All app secrets live in Bitwarden/Vaultwarden, never in this repo.
# Add items through var.bitwarden_items (terraform.tfvars), not here.

data "bitwarden_item_login" "truenas_api_key" {
  search = var.truenas_api_key_item
}

data "bitwarden_item_login" "item" {
  for_each = var.bitwarden_items
  search   = each.value
}

locals {
  # Every value goes through Docker Compose interpolation after templatefile(),
  # so a literal "$" in a password must be written as "$$".
  secret_template_vars = merge([
    for key, item in data.bitwarden_item_login.item : {
      "${key}_username" = replace(item.username != null ? item.username : "", "$", "$$")
      "${key}_password" = replace(item.password != null ? item.password : "", "$", "$$")
      "${key}_uri"      = replace(try(item.uri[0].value, ""), "$", "$$")
    }
  ]...)
}
