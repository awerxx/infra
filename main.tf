resource "kubernetes_namespace_v1" "messaging" {
  metadata {
    name = "messaging"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}
