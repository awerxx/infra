resource "kubernetes_namespace_v1" "messeging" {
  metadata {
    name = "messaging"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}
