output "vm_id" {
  value = module.vm.vm_id
}

output "vm_name" {
  value = module.vm.vm_name
}

output "external_ip" {
  value = module.vm.external_ip
}

output "internal_ip" {
  value = module.vm.internal_ip
}

output "data_disk_id" {
  value = module.vm.data_disk_id
}

output "fqdn" {
  value = module.vm.fqdn
}

output "subnet_id" {
  value = yandex_vpc_subnet.this.id
}
