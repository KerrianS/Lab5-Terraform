# Lab 5: Terraform Infrastructure - Load Balancers, Subnets & Security Groups

This project implements the infrastructure for Lab 5 using Terraform on AWS. It is divided into two main components/roles:

## Architecture

### 1. Network Stack (Student X)
*   **VPC**: Uses existing "Lab5-6" VPC.
*   **Subnets**: Defines 1 Private subnet and 2 Public subnets (in different AZs).
*   **Security Groups**:
    *   `public`: Allows HTTP/HTTPS from Internet.
    *   `internal`: Allows traffic only from the `public` SG.
*   **Load Balancer (ALB)**: Application Load Balancer routing traffic to Nginx and Tomcat target groups based on path (`/nginx` and `/tomcat`).

### 2. Application Stack (Student Y)
*   **Auto Scaling Groups (ASG)**:
    *   **Nginx**: Deployed in private subnet, using Bitnami Nginx AMI.
    *   **Tomcat**: Deployed in private subnet, using Bitnami Tomcat AMI.
*   **Integration**: Automatically attaches instances to the ALB Target Groups created by the Network stack.

## Usage

### Prerequisites
*   AWS Credentials configured (Access Key & Secret Key).
*   Terraform installed.

### Deployment Order
1.  **Deploy Network**:
    ```bash
    cd network
    terraform init
    terraform apply
    ```
2.  **Deploy Applications**:
    ```bash
    cd ec2
    terraform init
    terraform apply
    ```

## Cleanup
To destroy resources, run `terraform destroy` in reverse order:
1.  `ec2` stack first.
2.  `network` stack second.
