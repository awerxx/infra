locals {
  rabbitmq_labels = {
    "app.kubernetes.io/name" = "rabbitmq"
  }
}

resource "kubernetes_secret_v1" "rabbitmq" {
  metadata {
    name      = "rabbitmq-credentials"
    namespace = kubernetes_namespace_v1.messaging.metadata[0].name
  }

  data = {
    username = "admin"
    password = var.rabbitmq_password
  }
}

resource "kubernetes_deployment_v1" "rabbitmq" {
  metadata {
    name      = "rabbitmq"
    namespace = kubernetes_namespace_v1.messaging.metadata[0].name
    labels    = local.rabbitmq_labels
  }

  spec {
    replicas = 1

    selector {
      match_labels = local.rabbitmq_labels
    }

    template {
      metadata {
        labels = local.rabbitmq_labels
      }

      spec {
        container {
          name  = "rabbitmq"
          image = "rabbitmq:4.4-management"


          port {
            name           = "amqp"
            container_port = 5672
          }

          port {
            name           = "management"
            container_port = 15672
          }

          env {
            name = "RABBITMQ_DEFAULT_USER"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.rabbitmq.metadata[0].name
                key  = "username"
              }
            }
          }

          env {
            name = "RABBITMQ_DEFAULT_PASS"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.rabbitmq.metadata[0].name
                key  = "password"
              }
            }
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "256Mi"
            }
          }

          readiness_probe {
            tcp_socket {
              port = "amqp"
            }
            initial_delay_seconds = 10
            period_seconds        = 10
          }
        }
      }
    }
  }
}
