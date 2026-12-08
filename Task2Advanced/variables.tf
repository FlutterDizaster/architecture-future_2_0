variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "zone" {
  type    = string
  default = "ru-central1-a"
}

variable "env" {
  description = "Имя окружения, попадает в имена ресурсов и метки"
  type        = string
}

variable "subnet_cidr" {
  type = string
}

variable "vm_cores" {
  type = number
}

variable "vm_memory" {
  type = number
}

variable "vm_core_fraction" {
  type = number
}

variable "vm_preemptible" {
  type = bool
}

variable "boot_disk_size" {
  type    = number
  default = 10
}

variable "data_disk_size" {
  type = number
}

variable "data_disk_type" {
  type = string
}

variable "ssh_public_key" {
  type        = string
  description = "Содержимое публичного ключа, в CI приходит из TF_VAR_ssh_public_key"
}
