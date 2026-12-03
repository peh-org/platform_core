terraform {
  required_version = ">= 1.5"

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.13.0"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.6.0"
    }
    flux = {
      source  = "fluxcd/flux"
      version = "~> 1.10.0"
    }
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = "~> 3.5.0"
    }
  }

  encryption {
    ## Step 1: Add the desired key provider:
    key_provider "pbkdf2" "my_key_provider_name" {
      passphrase = var.passphrase
    }
    ## Step 2: Set up your encryption method:
    method "aes_gcm" "my_method_name" {
      keys = key_provider.pbkdf2.my_key_provider_name
    }

    state {
      ## Step 3: Link the desired encryption method:
      method = method.aes_gcm.my_method_name

      ## Step 4: Run "tofu apply".

      ## Step 5: Consider adding the "enforced" option:
      enforced = true
    }

    ## Step 6: Repeat steps 3-5 for plan{} if needed.
  }
}

provider "flux" {
  kubernetes = {
    config_path = "${resource.kind_cluster.dev.name}-config"
  }
  git = {
    url = var.platform_gitops_github_url
    http = {
      username = "git"
      password = var.platform_gitops_github_pat
    }
  }
}

provider "kubernetes" {
  config_path = "${resource.kind_cluster.dev.name}-config"
}