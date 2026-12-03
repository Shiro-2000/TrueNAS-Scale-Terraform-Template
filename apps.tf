locals {
  compose_dir   = "${path.module}/docker_compose_files"
  service_files = fileset("${local.compose_dir}/services", "*.yaml")

  # Everything a compose file can reference as ${name}
  all_template_vars = merge(var.template_vars, local.secret_template_vars)
}

# ---------------------------------------------------------------------------
# Core stack: owns every shared Docker network. Other stacks mark those
# networks "external: true", so this one has to be up first.
# ---------------------------------------------------------------------------
resource "truenas_app" "core" {
  name                         = var.core_app_name
  custom_app                   = true
  running                      = true
  custom_compose_config_string = templatefile("${local.compose_dir}/core/core.yaml", local.all_template_vars)
}

# Optional gate: wait until the core stack answers before touching the rest.
# Re-runs whenever the core compose file changes.
resource "terraform_data" "core_healthy" {
  count = var.core_healthcheck_url == "" ? 0 : 1

  triggers_replace = [truenas_app.core.custom_compose_config_string]

  provisioner "local-exec" {
    # curl ships with Linux, macOS and Windows 10+
    command = "curl -sf --retry 10 --retry-delay 3 --retry-all-errors ${var.core_healthcheck_url}"
  }
}

# ---------------------------------------------------------------------------
# One TrueNAS custom app per file in docker_compose_files/services.
# App name = file name without .yaml. Drop a file in, apply, done.
# ---------------------------------------------------------------------------
resource "truenas_app" "services" {
  for_each = local.service_files

  name                         = trimsuffix(each.value, ".yaml")
  custom_app                   = true
  running                      = true
  custom_compose_config_string = templatefile("${local.compose_dir}/services/${each.value}", local.all_template_vars)

  depends_on = [truenas_app.core, terraform_data.core_healthy]
}
