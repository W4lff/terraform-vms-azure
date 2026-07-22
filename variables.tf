variable "name_prefix" {
  description = "Prefixo usado no nome das VMs deste grupo (ex: \"control\", \"worker\")."
  type        = string
}

variable "node_count" {
  description = "Quantidade de VMs a criar neste grupo."
  type        = number
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  description = "ID da subnet onde as NICs deste grupo serão criadas."
  type        = string
}

variable "private_ip_addresses" {
  description = "Lista de IPs privados estáticos, um por nó (length == node_count)."
  type        = list(string)
}

variable "admin_username" {
  type = string
}

variable "ssh_public_key" {
  description = "Conteúdo (não o path) da chave pública SSH."
  type        = string
}

variable "vm_size" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
