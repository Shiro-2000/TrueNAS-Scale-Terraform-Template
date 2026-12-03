terraform {
  # 1.7+ is needed for for_each on import blocks (see imports.tf.example)
  required_version = ">= 1.7.0"

  required_providers {
    truenas = {
      source  = "truenas/truenas"
      version = "~> 1.0"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = ">= 0.18.0"
    }
  }

  # Remote state in any S3-compatible store (MinIO, Garage, AWS S3, ...).
  # Settings and credentials are supplied at init time, never committed:
  #   terraform init -backend-config=backend.hcl
  # See backend.hcl.example. Remove this block to keep state locally instead.
  # backend "s3" {}
}
