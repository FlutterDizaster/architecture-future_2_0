# Бакет у каждого окружения свой (в каталоге окружения) и передаётся при init:
#   terraform init -backend-config="bucket=<бакет окружения>"
# Доступ по статическому ключу сервисного аккаунта окружения из AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY.
terraform {
  backend "s3" {
    key    = "future/terraform.tfstate"
    region = "ru-central1"
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }

    use_lockfile = true

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
