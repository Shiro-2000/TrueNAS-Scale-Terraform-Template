# ---------------------------------------------------------------------------
# TrueNAS connection
# ---------------------------------------------------------------------------
variable "truenas_host" {
  description = "Hostname or IP of your TrueNAS SCALE server, e.g. truenas.lan or 192.0.2.10."
  type        = string
}

variable "truenas_username" {
  description = "TrueNAS user the API key belongs to (a dedicated, non-root user is recommended)."
  type        = string
  default     = "terraform"
}

variable "truenas_insecure" {
  description = "Skip TLS verification of the TrueNAS API. Only true while TrueNAS still uses its self-signed cert."
  type        = bool
  default     = false
}

variable "truenas_api_key_item" {
  description = "Name of the Bitwarden/Vaultwarden login item whose password field holds the TrueNAS API key."
  type        = string
  default     = "truenas api key terraform"
}

# ---------------------------------------------------------------------------
# Secrets
# ---------------------------------------------------------------------------
variable "secrets_file" {
  description = "Path to the YAML file with the Bitwarden/Vaultwarden login (see secrets/secrets.example.yaml)."
  type        = string
  default     = "secrets/secrets.yaml"
}

variable "bitwarden_items" {
  description = <<-EOT
    Bitwarden/Vaultwarden login items to expose to the compose files.
    Map key = prefix used in the compose templates, value = item name to search for.
    For key "vaultwarden" the templates get:
      $${vaultwarden_username}, $${vaultwarden_password}, $${vaultwarden_uri}
  EOT
  type        = map(string)
  default     = {}
}

# ---------------------------------------------------------------------------
# Apps
# ---------------------------------------------------------------------------
variable "core_app_name" {
  description = "Name of the TrueNAS app that owns the shared Docker networks. Deployed before every other app."
  type        = string
  default     = "core"
}

variable "core_healthcheck_url" {
  description = "Optional URL that must answer before the other apps are touched (e.g. your reverse proxy's admin API). Empty = no check."
  type        = string
  default     = ""
}

variable "template_vars" {
  description = "Non-secret values passed to every compose template (domains, paths, IPs, timezone, PUID/PGID...)."
  type        = map(string)
  default     = {}
}
