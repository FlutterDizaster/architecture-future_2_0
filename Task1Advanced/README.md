# Задание 1. Модуль ВМ для нескольких сред

`modules/vm` создаёт в Yandex Cloud одну ВМ с загрузочным диском и отдельным подключаемым диском для данных. Окружения `envs/dev`, `envs/stage` и `envs/prod` вызывают один и тот же модуль, у каждого своя сеть, подсеть и свой `.tfvars`. Внутри модуля нет значений окружений, всё приходит через переменные.

Окружения разведены и в облаке: у каждого свой каталог (`future-dev`, `future-stage`, `future-prod`) и свой сервисный аккаунт (`tf-dev`, `tf-stage`, `tf-prod`) с ролями `compute.editor` и `vpc.admin` только на свой каталог. Ключ от dev не даёт тронуть prod.

```
Task1Advanced/
  modules/vm/      main.tf, variables.tf, outputs.tf, versions.tf
  envs/dev/        main.tf, variables.tf, outputs.tf, versions.tf, dev.tfvars
  envs/stage/      ... stage.tfvars
  envs/prod/       ... prod.tfvars
```

## Параметры модуля

| Переменная | Что это | По умолчанию |
|---|---|---|
| `name` | имя ВМ, от него же имя диска с данными | — |
| `zone` | зона доступности | — |
| `cores` | количество vCPU | — |
| `memory` | RAM, ГБ | — |
| `core_fraction` | гарантированная доля vCPU, % | 100 |
| `data_disk_size` | размер подключаемого диска, ГБ | — |
| `data_disk_type` | `network-hdd` или `network-ssd` | `network-hdd` |
| `subnet_id` | подсеть, куда ставится ВМ | — |
| `ssh_public_key` | публичный ключ (содержимое .pub) | — |
| `ssh_user` | пользователь для ключа | `ubuntu` |
| `boot_disk_size` | загрузочный диск, ГБ | 10 |
| `boot_disk_type` | тип загрузочного диска | `network-hdd` |
| `image_family` | образ | `ubuntu-2204-lts` |
| `platform_id` | платформа | `standard-v3` |
| `preemptible` | прерываемая ВМ | false |
| `nat` | публичный IP | true |
| `labels` | метки | `{}` |

Выходы: `vm_id`, `vm_name`, `internal_ip`, `external_ip`, `data_disk_id`, `fqdn`.

## Чем отличаются окружения

| | dev | stage | prod |
|---|---|---|---|
| vCPU / RAM | 2 / 2 ГБ | 2 / 4 ГБ | 2 / 8 ГБ |
| доля vCPU | 20% | 50% | 100% |
| прерываемая | да | да | нет |
| диск с данными | 5 ГБ HDD | 10 ГБ HDD | 10 ГБ SSD |
| подсеть | 10.10.0.0/24 | 10.20.0.0/24 | 10.30.0.0/24 |
| каталог и аккаунт | `future-dev`, `tf-dev` | `future-stage`, `tf-stage` | `future-prod`, `tf-prod` |

Размеры маленькие из-за квот пробного облака (2 vCPU, 20 ГБ HDD и 10 ГБ SSD на зону). Для настоящего prod поменял бы только `prod.tfvars`: ядра, память и размер диска, модуль и код окружения остаются как есть.

## Запуск

Нужны Terraform 1.5+ и ключ сервисного аккаунта своего окружения. Ключ в код не попадает, провайдер берёт его из переменной окружения. `cloud_id` и `folder_id` лежат в `.tfvars`, это не секреты.

```bash
export YC_SERVICE_ACCOUNT_KEY_FILE=~/.config/yandex/tf-dev-key.json

cd envs/dev
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
terraform destroy -var-file=dev.tfvars
```

Для stage и prod то же самое из `envs/stage` с `-var-file=stage.tfvars` и ключом `tf-stage`, из `envs/prod` с `-var-file=prod.tfvars` и ключом `tf-prod`. По умолчанию берётся ключ `~/.ssh/id_ed25519.pub`, другой можно передать через `-var ssh_public_key_path=...`.

State в этом задании локальный, у каждого окружения свой. Удалённый state в S3 и запуск из CI сделаны в задании 2.

## Проверка

Все три окружения поднимал по очереди, каждое под своим аккаунтом и в своём каталоге, и удалял после проверки. Выходы dev:

```
data_disk_id = "fhm..."
external_ip  = "<публичный IP>"
fqdn         = "future-dev-app.ru-central1.internal"
internal_ip  = "10.10.0.x"
subnet_id    = "e9b..."
vm_id        = "fhm..."
vm_name      = "future-dev-app"
```

На ВМ по SSH видно оба диска (`lsblk`: `vda` загрузочный и `vdb` с данными), число ядер и память совпадают с `dev.tfvars`. У stage и prod выходы такие же по составу, ВМ называются `future-stage-app` и `future-prod-app`.
