output "amqp_in_cluster" {
    description = "RabbitMQ AMQP endpoint in cluster"
    value = "${kubernetes_service_v1.rabbitmq.metadata[0].name}.${kubernetes_service_v1.rabbitmq.metadata[0].namespace}.svc.cluster.local:5672"
}

output "amqp_management_ui" {
    description = "RabbitMQ management UI endpoint"
    value = "http://localhost:15672"
}