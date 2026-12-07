locals {
  labels = {
    env     = var.env
    project = "future-2-0"
  }
}

resource "yandex_vpc_network" "this" {
  name   = "future-ci-${var.env}"
  labels = local.labels
}

resource "yandex_vpc_subnet" "this" {
  name           = "future-ci-${var.env}-${var.zone}"
  zone           = var.zone
  network_id     = yandex_vpc_network.this.id
  v4_cidr_blocks = [var.subnet_cidr]
  labels         = local.labels
}

module "vm" {
  source = "../Task1Advanced/modules/vm"

  name           = "future-ci-${var.env}-app"
  zone           = var.zone
  cores          = var.vm_cores
  memory         = var.vm_memory
  core_fraction  = var.vm_core_fraction
  preemptible    = var.vm_preemptible
  boot_disk_size = var.boot_disk_size
  data_disk_size = var.data_disk_size
  data_disk_type = var.data_disk_type
  subnet_id      = yandex_vpc_subnet.this.id
  ssh_public_key = var.ssh_public_key
  labels         = local.labels
}
