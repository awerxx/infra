# Local infrastructure

A local Kubernetes cluster running on [Colima](https://github.com/abiosoft/colima), provisioned with Terraform. It currently runs a single service: RabbitMQ.

## Prerequisites

macOS with [Homebrew](https://brew.sh):

```sh
brew install colima docker kubectl
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

Terraform 1.6 or newer is required.

## Start the cluster

```sh
colima start --kubernetes
kubectl config use-context colima
kubectl get nodes
```

The node should report `Ready`.

## Provision the infrastructure

Set the RabbitMQ password. If you skip this step, Terraform prompts for it.

```sh
# zsh: reads the password without echoing it or saving it in shell history
read -rs "TF_VAR_rabbitmq_password?RabbitMQ password: " && export TF_VAR_rabbitmq_password
```

Then apply:

```sh
terraform init
terraform apply
```

Check that the pod is running:

```sh
kubectl get pods -n messaging
```

## Service addresses

The services are not exposed outside the cluster. Forward the ports to your machine and keep the command running while you use them:

```sh
kubectl port-forward -n messaging deployment/rabbitmq 5672:5672 15672:15672
```

| Service | Address | Credentials |
|---|---|---|
| RabbitMQ (AMQP) | `amqp://localhost:5672` | user `admin`, password set above |
| RabbitMQ management UI | http://localhost:15672 | user `admin`, password set above |

## Stop, restart, delete

| Command | Effect |
|---|---|
| `colima stop` | Stops the VM. The cluster definition is kept. |
| `colima start` | Brings the cluster back. No need to run Terraform again. |
| `colima delete` | Deletes the VM. Run `colima start --kubernetes` and `terraform apply` to recreate it. |

## Limitations

- **RabbitMQ data is not persistent.** There is no volume, so queues, messages and manually added users are lost when the pod restarts, including after `colima stop`.
- **Changing the password** requires a pod restart after `terraform apply`: `kubectl rollout restart -n messaging deployment/rabbitmq`.
- **Terraform state contains the password in plain text.** The state files are listed in `.gitignore`; do not commit them.
