terraform {
  required_version = ">= 1.5"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.140"
    }
  }
}

# Ключ сервисного аккаунта берётся из YC_SERVICE_ACCOUNT_KEY_FILE, в код и tfvars не попадает
provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}
