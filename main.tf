terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app" {
  name = "app"
}

resource "docker_volume" "pgdata" {
  name = "pgdata"
}

resource "random_password" "db" {
  length  = 20
  special = false
}

resource "docker_image" "postgres" {
  name = "postgres:16"
}

resource "docker_image" "adminer" {
  name = "adminer:latest"
}

resource "docker_container" "db" {
  name  = "db"
  image = docker_image.postgres.image_id

  env = ["POSTGRES_PASSWORD=${random_password.db.result}"]

  networks_advanced {
    name = docker_network.app.name
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  ports {
    internal = 5432
    external = 5434
  }
}

resource "docker_container" "adminer" {
  name  = "adminer"
  image = docker_image.adminer.image_id

  env = ["ADMINER_DEFAULT_SERVER=db"]

  networks_advanced {
    name = docker_network.app.name
  }

  ports {
    internal = 8080
    external = 8081
  }
}

output "db_password" {
  value     = random_password.db.result
  sensitive = true
}
