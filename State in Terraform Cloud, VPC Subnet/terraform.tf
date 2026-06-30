"Terraform Cloud" backend config 

terraform { 
    backend "remote" {
        organization = "poridhi-practice"
    }
    workspaces {
        name = "poridhi-practice-lab"
    }
}

