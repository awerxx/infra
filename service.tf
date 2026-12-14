resource "kubernetes_service_v1" "rabbitmq" {
  metadata {
    name      = "rabbitmq"
    namespace = kubernetes_namespace_v1.messaging.metadata[0].name
    labels    = local.rabbitmq_labels
  }

  spec {
    type     = "LoadBalancer"
    selector = local.rabbitmq_labels

    port {
      name        = "amqp"
      port        = 5672
      target_port = "amqp"
    }
    port {
      name        = "management"
      port        = 15672
      target_port = "management"
    }
  }
}
