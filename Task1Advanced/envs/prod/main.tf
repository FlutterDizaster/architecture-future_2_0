locals {
  labels = {
    env     = var.env
    project = "future-2-0"
  }
}

resource "yandex_vpc_network" "this" {
  name   = "future-${var.env}"
  labels = local.labels
}

resource "yandex_vpc_subnet" "this" {
  name           = "future-${var.env}-${var.zone}"
  zone           = var.zone
  network_id     = yandex_vpc_network.this.id
  v4_cidr_blocks = [var.subnet_cidr]
  labels         = local.labels
}

module "vm" {
  source = "../../modules/vm"

  name           = "future-${var.env}-app"
  zone           = var.zone
  cores          = var.vm_cores
  memory         = var.vm_memory
  core_fraction  = var.vm_core_fraction
  preemptible    = var.vm_preemptible
  boot_disk_size = var.boot_disk_size
  data_disk_size = var.data_disk_size
  data_disk_type = var.data_disk_type
  subnet_id      = yandex_vpc_subnet.this.id
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
  labels         = local.labels
}
