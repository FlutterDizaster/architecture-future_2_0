# Задание 2. CI/CD и удалённый state

Здесь та же инфраструктура, что в задании 1 (сеть, подсеть, ВМ с диском), но state хранится в Yandex Object Storage, а разворачивает её GitHub Actions. Модуль ВМ не копировал, корень подключает его из `../Task1Advanced/modules/vm`, поэтому задание 2 запускается из этого репозитория целиком.

```
Task2Advanced/
  backend.tf      backend "s3" на Yandex Object Storage, бакет передаётся при init
  versions.tf     провайдер
  main.tf         сеть, подсеть, вызов модуля vm
  variables.tf
  outputs.tf
  envs/           dev.tfvars, stage.tfvars, prod.tfvars
.github/workflows/terraform.yml   пайплайн (GitHub ищет workflow только в корне репозитория)
```

## Изоляция окружений

Каждое окружение живёт отдельно и в облаке, и в GitHub:

| | dev | stage | prod |
|---|---|---|---|
| Каталог Yandex Cloud | `future-dev` | `future-stage` | `future-prod` |
| Бакет state (в каталоге окружения) | `tfstate-<id каталога dev>` | `tfstate-<id каталога stage>` | `tfstate-<id каталога prod>` |
| Аккаунт для apply | `tf-dev` | `tf-stage` | `tf-prod` |
| Аккаунт для plan (только чтение) | `tf-dev-ro` | `tf-stage-ro` | `tf-prod-ro` |
| GitHub Environment для plan | `dev-plan` | `stage-plan` | `prod-plan` |
| GitHub Environment для apply | `dev` (только ветка `main`) | `stage` (только `main`, Required reviewers) | `prod` (только `main`, Required reviewers) |

У аккаунта apply только три роли и только на свой каталог: `compute.editor`, `vpc.admin`, `storage.editor`. У аккаунта plan роли `viewer` и `storage.viewer`: он видит ресурсы и читает state, но ничего не меняет. Это я проверил руками: `apply` под `tf-dev-ro` упал на записи state и не создал ни одного ресурса.

## State

У каждого окружения свой приватный бакет с версионированием в своём каталоге, ключ state `future/terraform.tfstate`. Бакет не зашит в `backend.tf`, а передаётся при `init`, так один код работает с любым окружением. Бакеты создал один раз через `yc`, Terraform ими не управляет, иначе state лежал бы в ресурсе, который сам себя описывает:

```bash
yc storage bucket create --name tfstate-<folder_id> --folder-id <folder_id> --max-size 1073741824
yc storage bucket update --name tfstate-<folder_id> --versioning versioning-enabled
```

Параллельные запуски отсекает `use_lockfile = true`: Terraform кладёт рядом со state файл блокировки. Локально state не остаётся.

## Секреты и переменные

Всё чувствительное лежит в секретах GitHub Environments, а не репозитория: job получает ключи только того environment, к которому привязан. Имена одинаковые во всех шести environment, значения разные.

| Где | Имя | Что |
|---|---|---|
| Secrets environment | `YC_SA_KEY_JSON` | авторизованный ключ сервисного аккаунта (в `*-plan` ключ read-only аккаунта) |
| Secrets environment | `YC_S3_ACCESS_KEY`, `YC_S3_SECRET_KEY` | статический ключ того же аккаунта для бакета, уходит в backend как `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` |
| Variables environment | `TF_STATE_BUCKET` | бакет state окружения |
| Variables репозитория | `SSH_PUBLIC_KEY` | публичный ключ для ВМ, это не секрет |

В коде и tfvars только `cloud_id` и `folder_id`.

## Пайплайн

`.github/workflows/terraform.yml`, три job'а:

- `fmt` проверяет форматирование во всём репозитории, включая модуль из задания 1.
- `plan` запускается на каждый pull request, который трогает Terraform или сам workflow (план для dev), и при ручном запуске (Run workflow с выбором окружения). Работает в environment `<env>-plan`, то есть под read-only аккаунтом: `init` с бакетом окружения, `validate`, `plan -lock=false`. Блокировку не берёт, потому что писать в бакет не может. При ручном запуске план сохраняется артефактом на 3 дня.
- `apply` есть только у ручного запуска. Он привязан к environment с именем окружения: у `stage` и `prod` включены Required reviewers, поэтому job ждёт, пока кто-то нажмёт Approve. Ключи аккаунта с правом записи лежат только в этом environment, а у environment `dev`, `stage` и `prod` стоит deployment branch policy «только `main`»: job из другой ветки или из PR, даже с подправленным workflow, к ним не допускается. Environment `*-plan` открыты для любых веток, но там только read-only ключ. Применяется ровно сохранённый план. Если state успел измениться, Terraform откажется его применять.

Ещё в workflow: `permissions: contents: read`, `concurrency` по окружению без отмены уже идущего запуска. Ключи передаются через `env` только тем шагам, которым нужны, ключ аккаунта пишется в `$RUNNER_TEMP` и в логах не печатается.

## Как запустить локально

```bash
export YC_SERVICE_ACCOUNT_KEY_FILE=~/.config/yandex/tf-dev-key.json
export AWS_ACCESS_KEY_ID=...        # статический ключ tf-dev
export AWS_SECRET_ACCESS_KEY=...
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"

terraform init -backend-config="bucket=tfstate-<folder_id dev>"
terraform plan  -var-file=envs/dev.tfvars -out=tfplan
terraform apply tfplan
terraform destroy -var-file=envs/dev.tfvars
```

Для другого окружения `init -reconfigure` с его бакетом, его ключами и его tfvars.

## Проверка

Локально прогнал dev целиком: `plan` под `tf-dev-ro` (4 ресурса к созданию), попытка `apply` под ним же упала без изменений в облаке, `apply` под `tf-dev` создал 4 ресурса, state лёг в бакет dev, в папке его нет. После проверки `destroy`.
