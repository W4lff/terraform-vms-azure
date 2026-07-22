# terraform-vms-azure

Módulo Terraform que provisiona um grupo de VMs Linux idênticas na Azure, cada
uma com IP público (Standard, estático) e IP privado estático em uma subnet
existente. Pensado para criar grupos homogêneos de nós (ex: control-plane,
workers) reutilizando o mesmo módulo com prefixos e contagens diferentes.

Não cria resource group, rede ou NSG — essas dependências são passadas de fora
(`resource_group_name`, `location`, `subnet_id`), permitindo compor o módulo
com sua própria topologia de rede.

## Uso

```hcl
module "control_plane" {
  source = "git@github.com:W4lff/terraform-vms-azure.git?ref=v0.1.0"

  name_prefix           = "control"
  node_count            = 3
  resource_group_name   = azurerm_resource_group.lab.name
  location              = azurerm_resource_group.lab.location
  subnet_id             = azurerm_subnet.control_plane.id
  private_ip_addresses  = ["10.20.1.10", "10.20.1.11", "10.20.1.12"]
  admin_username        = "azureuser"
  ssh_public_key        = trimspace(file(pathexpand("~/.ssh/id_rsa.pub")))
  vm_size               = "Standard_B2ms"
  tags                  = { role = "control-plane" }
}
```

## Inputs

| Nome                    | Tipo           | Descrição                                                        |
|-------------------------|----------------|--------------------------------------------------------------------|
| `name_prefix`           | `string`       | Prefixo do nome das VMs (ex: `control`, `worker`)                  |
| `node_count`             | `number`       | Quantidade de VMs a criar                                          |
| `resource_group_name`    | `string`       | Resource group onde os recursos serão criados                      |
| `location`               | `string`       | Região Azure                                                        |
| `subnet_id`              | `string`       | ID da subnet existente onde as NICs serão criadas                  |
| `private_ip_addresses`   | `list(string)` | IPs privados estáticos, um por nó (`length == node_count`)         |
| `admin_username`         | `string`       | Usuário administrador criado em todas as VMs                        |
| `ssh_public_key`         | `string`       | Conteúdo (não o path) da chave pública SSH                         |
| `vm_size`                | `string`       | SKU de VM (ex: `Standard_B2ms`)                                     |
| `tags`                   | `map(string)`  | Tags aplicadas a todos os recursos (opcional)                       |

## Outputs

| Nome                    | Descrição                                  |
|-------------------------|---------------------------------------------|
| `vm_names`              | Nomes das VMs criadas                        |
| `public_ip_addresses`   | IPs públicos, na mesma ordem das VMs         |
| `private_ip_addresses`  | IPs privados, na mesma ordem das VMs         |
| `nic_ids`               | IDs das NICs, na mesma ordem das VMs — útil pra associar a um backend pool de Load Balancer |

## Detalhes de implementação

- Imagem: Ubuntu 22.04 LTS (`Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2`)
- Autenticação apenas por chave SSH (`disable_password_authentication = true`)
- Disco: `Standard_LRS`
- Public IP: SKU `Standard`, alocação estática
