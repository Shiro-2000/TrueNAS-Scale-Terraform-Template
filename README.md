# TrueNAS SCALE apps with Terraform

Manage TrueNAS SCALE custom apps (Docker Compose) as code. Every `.yaml` file in
`docker_compose_files/services/` becomes a TrueNAS custom app, and every secret
those apps need is pulled at apply time from Bitwarden or a self-hosted
Vaultwarden, so no password ever lives in this repo.

```
.
├── versions.tf               Terraform + provider versions, S3 backend stub
├── providers.tf              TrueNAS and Bitwarden providers
├── variables.tf              All settings (filled in via terraform.tfvars)
├── secrets.tf                Bitwarden lookups → template variables
├── apps.tf                   Core stack + one app per compose file
├── outputs.tf
├── terraform.tfvars.example  Copy to terraform.tfvars
├── backend.hcl.example       Copy to backend.hcl (remote state)
├── imports.tf.example        Adopt apps that already exist in TrueNAS
├── secrets/
│   └── secrets.example.yaml  Copy to secrets/secrets.yaml (Bitwarden login)
├── docker_compose_files/
│   ├── core/core.yaml        Deployed first; owns the shared Docker networks
│   └── services/*.yaml       One TrueNAS app per file
└── dispatcharr/              Optional, separate module for Dispatcharr playlists
```

## Requirements

- TrueNAS SCALE 25.04 or newer (apps run on Docker) with an API key for a dedicated user
- Terraform 1.7+
- A Bitwarden or Vaultwarden account with a personal API key
- `curl` on the machine running Terraform, only if you use `core_healthcheck_url`
- Optional: an S3-compatible bucket (MinIO, Garage, AWS) for remote state

## Setup

1. **Create the TrueNAS API key.** In TrueNAS, create a user (e.g. `terraform`) with the
   rights to manage apps, then create an API key for it. Store it in Bitwarden as a login
   item named `truenas api key terraform`, with the key in the password field.

2. **Bitwarden login.** Copy `secrets/secrets.example.yaml` to `secrets/secrets.yaml` and
   fill it in. This is the only credential stored on disk, and it is gitignored.

3. **Settings.** Copy `terraform.tfvars.example` to `terraform.tfvars` and set your TrueNAS
   host, dataset paths, domain and Bitwarden item names.

4. **State.** Copy `backend.hcl.example` to `backend.hcl` and fill it in, export the bucket
   credentials as `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`, then:

   ```sh
   terraform init -backend-config=backend.hcl
   ```

   For local state instead, delete the `backend "s3" {}` line in `versions.tf` and run
   `terraform init`. Keep `terraform.tfstate` out of git: it holds every secret in clear text.

5. **Deploy.**

   ```sh
   terraform plan
   terraform apply
   ```

   If the apps already exist in TrueNAS, adopt them first with `imports.tf.example`.

## Adding an app

1. Drop `myapp.yaml` into `docker_compose_files/services/`. The TrueNAS app is named `myapp`.
2. If it needs secrets, add a login item in Bitwarden and map it in `terraform.tfvars`:

   ```hcl
   bitwarden_items = {
     myapp = "myapp terraform"
   }
   ```

   The compose file can then use `${myapp_username}`, `${myapp_password}` and `${myapp_uri}`.
3. If it joins a shared network, define the network in `docker_compose_files/core/core.yaml`
   and mark it `external: true` in the app's file.
4. `terraform apply`.

## Compose file rules

The compose files are rendered with Terraform's `templatefile()` before TrueNAS sees them:

| You write | TrueNAS receives | Use for |
|---|---|---|
| `${tz}` | value of `tz` | Values from `template_vars` or Bitwarden |
| `$${HOSTNAME}` | `${HOSTNAME}` | Variables Docker Compose itself should resolve |
| `$$` in a command | `$` | Literal dollar signs |

- Every `${name}` must exist in `template_vars` or `bitwarden_items`, or `plan` fails.
- Secret values have `$` escaped to `$$` for you, so passwords containing `$` work.
- Everything you pass is available to every compose file, so keep names unique.
- Comments are templated too: a `${` in a YAML comment also needs escaping.

## Troubleshooting

- **`Failed 'up' action for '<app>'`**: TrueNAS couldn't start the stack. Run
  `tail -n 100 /var/log/app_lifecycle.log` on TrueNAS for the real Docker error
  (common causes: a missing `external` network, a host port already in use, a dataset path
  that doesn't exist, or an image tag that can't be pulled).
- **`Configuration for import target does not exist`**: an `imports.tf` entry names an app
  whose compose file is no longer in `services/`. Remove that entry.
- **`Invalid template interpolation value` / `vars map does not contain key`**: a `${...}`
  in a compose file isn't defined. Add it to `template_vars`, or escape it as `$${...}`.

## Security notes

- Never commit `secrets/`, `*.tfvars`, `backend.hcl` or any `*.tfstate`. The included
  `.gitignore` covers them; check `git status` before your first push.
- Set `truenas_insecure = false` once TrueNAS has a trusted certificate.
- Terraform state contains every secret it read. Keep the state bucket private and,
  if your S3 store supports it, encrypted.
