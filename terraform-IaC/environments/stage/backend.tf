terraform {
  backend "local" {
    path = "terraform-stage.tfstate"
  }
}
