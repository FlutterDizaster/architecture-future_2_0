variable "name" {
  description = "Имя ВМ, от него же строится имя диска с данными"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
}

variable "platform_id" {
  description = "Платформа Compute"
  type        = string
  default     = "standard-v3"
}

variable "cores" {
  description = "Количество vCPU"
  type        = number
}

variable "memory" {
  description = "Объём RAM, ГБ"
  type        = number
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU, %: 20, 50 или 100"
  type        = number
  default     = 100
}

variable "image_family" {
  description = "Семейство образа загрузочного диска"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "boot_disk_size" {
  description = "Размер загрузочного диска, ГБ"
  type        = number
  default     = 10
}

variable "boot_disk_type" {
  description = "Тип загрузочного диска"
  type        = string
  default     = "network-hdd"
}

variable "data_disk_size" {
  description = "Размер подключаемого диска с данными, ГБ"
  type        = number
}

variable "data_disk_type" {
  description = "Тип подключаемого диска: network-hdd или network-ssd"
  type        = string
  default     = "network-hdd"
}

variable "subnet_id" {
  description = "ID подсети, в которую ставится ВМ"
  type        = string
}

variable "nat" {
  description = "Выдать ли ВМ публичный IP"
  type        = bool
  default     = true
}

variable "ssh_user" {
  description = "Пользователь, которому прописывается ключ"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ (содержимое .pub)"
  type        = string
}

variable "preemptible" {
  description = "Прерываемая ВМ (дешевле, облако может остановить её в любой момент)"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Метки ресурсов"
  type        = map(string)
  default     = {}
}
