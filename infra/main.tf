terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "pa3" {
  name = "pa3-net"
}

resource "docker_volume" "output" {
  name = "pa3-out"
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = "net2008-pa3:1.0"
  must_run = false
  command  = ["/data/access.log", "/out"]

  networks_advanced {
    name = docker_network.pa3.name
  }

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.output.name
    container_path = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

resource "docker_image" "debian" {
  name = "debian:bookworm-slim"
}

resource "docker_container" "report" {
  name    = "pa3-report"
  image   = docker_image.debian.image_id
  command = ["sleep", "infinity"]

  depends_on = [docker_container.app]

  networks_advanced {
    name = docker_network.pa3.name
  }

  volumes {
    volume_name    = docker_volume.output.name
    container_path = "/out"
  }

  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}
