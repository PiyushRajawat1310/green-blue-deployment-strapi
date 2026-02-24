## Strapi Blue/Green Deployment on AWS (ECS Fargate + CodeDeploy)

This project provisions a **production-ready blue/green deployment foundation** for a Strapi application on **AWS ECS Fargate** behind an **Application Load Balancer (ALB)**, using **CodeDeploy** for controlled traffic shifting.

The infrastructure is built with **Terraform** and is **CI/CD ready** for GitHub Actions.

### 1. What This Terraform Stack Creates

- **ECS & Fargate**
  - `ecs_cluster`: ECS cluster for Strapi tasks.
  - `ecs_service`: Fargate service using deployment controller **CodeDeploy**.
  - `ecs_task_definition`: Dummy container (nginx) exposing **port 1337**. This is intentionally simple so CI/CD can replace it with your Strapi image.

- **ALB & Target Groups**
  - Internet-facing **ALB** in your public subnets.
  - **Two target groups** (`blue` and `green`) with:
    - Target type: `ip`
    - Port: `1337`
    - Health check path: `/_health` (override with `health_check_path` if you prefer `/admin`).
  - **HTTP listener on port 80** routing default traffic to the **blue** target group and wired for CodeDeploy traffic shifting.

- **Security Groups**
  - `alb_sg`:
    - Inbound: `80` and `443` from `0.0.0.0/0`
    - Outbound: all
  - `ecs_sg`:
    - Inbound: `1337` **only from** `alb_sg`
    - Outbound: all

- **CodeDeploy (ECS Blue/Green)**
  - CodeDeploy **application** with compute platform `ECS`.
  - CodeDeploy **deployment group** configured for:
    - `BLUE_GREEN` deployments
    - Default config `CodeDeployDefault.ECSCanary10Percent5Minutes` (override via variable)
    - Automatic rollback on deployment failure
    - Terminate old (blue) tasks after successful deploy
    - Correct wiring to:
      - ECS cluster + service
      - ALB listener
      - Blue and green target groups

- **IAM Roles**
  - **ECS task execution role**
    - Uses AWS managed policy: `service-role/AmazonECSTaskExecutionRolePolicy`
  - **ECS task role**
    - Empty by default; extend with app-specific permissions (S3, SSM, etc.) as needed.
  - **CodeDeploy ECS service role**
    - Uses AWS managed policy: `service-role/AWSCodeDeployRoleForECS`

### 2. Required Inputs and How to Provide Them

All critical configuration is parameterized via Terraform variables in `variables.tf`:

- **Required variables**
  - `aws_region` (string): e.g. `"us-east-1"`.

- **Optional variables**
  - `vpc_cidr` (string, default `"10.0.0.0/16"`): CIDR for the new VPC that Terraform will create.
  - `public_subnet_count` (number, default `2`): how many public subnets to create (for the ALB).
  - `private_subnet_count` (number, default `2`): how many private subnets to create (for ECS tasks).
  - `ecr_repository_name` (string, default `"strapi"`): name of the ECR repository Terraform will create.
  - `app_name` (string, default `"strapi"`).
  - `environment` (string, default `"prod"`).
  - `health_check_path` (string, default `"/_health"`).
  - `deployment_config_name` (string, default `"CodeDeployDefault.ECSCanary10Percent5Minutes"`).

Example `terraform.tfvars`:

```hcl
aws_region         = "us-east-1"
vpc_cidr           = "10.0.0.0/16"
ecr_repository_name = "strapi"

app_name     = "strapi"
environment  = "prod"

# If your Strapi health endpoint is different:
# health_check_path = "/admin"
```

### 3. AWS Credentials (NO Hardcoding)

Terraform will use whichever AWS credentials are available in your environment. **Do not hardcode credentials in code.**

Supported mechanisms:

- **Local development**
  - Configure with AWS CLI:
    - `aws configure`
  - Terraform will automatically pick these credentials.

- **GitHub Actions (recommended)**
  - Use `aws-actions/configure-aws-credentials` with:
    - An **IAM role** that your GitHub OIDC provider can assume; or
    - Access key / secret stored as GitHub secrets.

Example GitHub secrets (names you should use):

- **If using access keys**
  - `AWS_ACCESS_KEY_ID`
  - `AWS_SECRET_ACCESS_KEY`
  - `AWS_REGION` (must match `aws_region` variable)

- **If using role assumption with OIDC (recommended)**
  - `AWS_ROLE_TO_ASSUME` (ARN of IAM role with permissions for ECS, CodeDeploy, IAM, ELB, etc.)
  - `AWS_REGION`

You must ensure the IAM principal (user or role) used by Terraform has permissions to manage:

- `ecs:*`
- `elasticloadbalancing:*`
- `codedeploy:*`
- `iam:*` (for creating roles/policies mentioned above)
- `logs:*`

These can be granted via a custom IAM policy attached to your deployment role.

### 4. How to Run Terraform

From the repo root:

```bash
terraform init
terraform plan   -out=tfplan
terraform apply  tfplan
```

After `terraform apply` completes successfully, Terraform will output:

- `alb_dns_name` – public URL of the ALB
- `ecs_cluster_name` – ECS cluster name
- `ecs_service_name` – ECS service name
- `codedeploy_app_name` – CodeDeploy ECS application name

You can use `alb_dns_name` in a browser to verify the dummy container responds (nginx by default, until you replace it with the Strapi image via CI/CD).

### 5. Strapi Application & Docker Image

This repository now includes a **generic Strapi-ready `Dockerfile`** at the root. It assumes that:

- Your Strapi application code (generated via `npx create-strapi-app`) lives in the **same repository root** as the `Dockerfile`.
- Standard Node scripts exist:
  - `npm run build` (or `yarn build`)
  - `npm run start` (or `yarn start`)

To create the Strapi app locally:

```bash
npx create-strapi-app@latest . \
  --quickstart \
  --no-run
```

Then you can build the Docker image that the ECS service expects:

```bash
docker build -t strapi-app:local .
```

The ECS task definition and ALB are already configured to use **port 1337**, which is Strapi’s default.

### 6. CI/CD Readiness (GitHub Actions + CodeDeploy)

This Terraform stack is designed so that **GitHub Actions can update the ECS task definition and trigger CodeDeploy blue/green deployments** without changing Terraform.

At a high level, your GitHub Actions workflow should:

1. **Build and push the Strapi Docker image** to ECR:
   - Required GitHub secrets:
     - `AWS_REGION`
     - `AWS_ROLE_TO_ASSUME` *or* (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`)
     - `ECR_REGISTRY` (use `ecr_repository_url` Terraform output **without** the repository name, e.g., `123456789012.dkr.ecr.us-east-1.amazonaws.com`)
     - `ECR_REPOSITORY` (use `ecr_repository_name` Terraform output, e.g., `strapi`)

2. **Generate a new ECS task definition JSON** (separate from Terraform) that:
   - Uses the new image URI (e.g., `ECR_REGISTRY/ECR_REPOSITORY:sha-...`).
   - Keeps:
     - Container name: `strapi`
     - Container port: `1337`

3. **Create an AppSpec file (`appspec.json`)** in your repo that references:
   - The ECS cluster and service:
     - `ecs_cluster_name` (Terraform output)
     - `ecs_service_name` (Terraform output)
   - The new task definition ARN (supplied at deploy time).
   - The ALB listener and target groups are already wired by Terraform via CodeDeploy.

4. **Invoke CodeDeploy** from GitHub Actions:
   - Required GitHub secrets:
     - `CODEDEPLOY_APP_NAME` (set to `codedeploy_app_name` output)
     - `CODEDEPLOY_DEPLOYMENT_GROUP` (set to the deployment group name; see `modules/codedeploy/outputs.tf`)
   - Use the AWS CLI in the workflow to call:
     - `aws deploy create-deployment` with:
       - `--application-name` = `CODEDEPLOY_APP_NAME`
       - `--deployment-group-name` = `CODEDEPLOY_DEPLOYMENT_GROUP`
       - `--revision` pointing to your `appspec.json` and updated task definition.

> **Important:** CodeDeploy handles traffic shifting between the **blue** and **green** target groups using the ALB listener and deployment configuration you set via Terraform. You **do not** need to change Terraform for each deployment.

### 7. Where to Put Everything

- **Terraform variables**
  - Use `terraform.tfvars` or `-var` flags for:
    - `aws_region`, `vpc_cidr`, `public_subnet_count`, `private_subnet_count`, `app_name`, `environment`, `health_check_path`, `deployment_config_name`.

- **AWS credentials / permissions**
  - **Local**: Configure via `aws configure`.
  - **CI/CD**: Store credentials/role ARNs in GitHub secrets as listed above and grant required IAM permissions to that principal.

- **GitHub secrets (suggested names)**
  - `AWS_REGION`
  - `AWS_ROLE_TO_ASSUME` *or* (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`)
  - `ECR_REGISTRY` (derived from `ecr_repository_url` output)
  - `ECR_REPOSITORY` (from `ecr_repository_name` output)
  - `CODEDEPLOY_APP_NAME`
  - `CODEDEPLOY_DEPLOYMENT_GROUP`
  - `ECS_EXECUTION_ROLE_ARN` (from `ecs_task_execution_role_arn` Terraform output)
  - `ECS_TASK_ROLE_ARN` (from `ecs_task_role_arn` Terraform output)

Once credentials and variables are set correctly, you can:

1. Run Terraform locally or from GitHub Actions to provision infrastructure.
2. Use a CI/CD workflow to:
   - Build and push a new Strapi image.
   - Register a new ECS task definition.
   - Trigger a CodeDeploy blue/green deployment using the existing application and deployment group.

