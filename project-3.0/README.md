# project-3.0 — image-service infrastructure

Terraform code for the **image-service** project: VPC networking, RDS
PostgreSQL, ECS Fargate compute, S3 storage, and the CI/CD wiring described in
[`docs/TASK.md`](docs/TASK.md).

## Architecture

```mermaid
flowchart TB
    USER["User / Browser"]

    subgraph GITHUB["GitHub — Three Independent Repositories"]
        BE["image-service-backend"]
        FE["image-service-frontend"]
        LA["image-processor-lambda"]
        CI["GitHub Actions + OIDC"]
    end

    subgraph AWS["AWS — us-east-1"]
        subgraph PUBLIC["Public Subnets — AZ A and AZ B"]
            ALB["Application Load Balancer<br/>HTTP 80 / HTTPS 443"]
            NAT["NAT Gateways"]
        end

        subgraph PRIVATE["Private Subnets — AZ A and AZ B"]
            subgraph ECS["ECS Fargate Cluster"]
                FRONT["Frontend Service<br/>Next.js :3000"]
                BACK["Backend Service<br/>NestJS :3001"]
            end

            RDS[("RDS PostgreSQL<br/>5432")]
        end

        S3[("S3 Image Bucket<br/>uploads/ and processed/")]
        LAMBDA["Image Processor Lambda<br/>Node.js + Sharp"]
        SM["Secrets Manager"]
        CW["CloudWatch Logs"]
        ECR["ECR — Three Image Repositories"]
    end

    USER -->|"HTTPS 443"| ALB
    ALB -->|"HTTP 3000"| FRONT
    ALB -->|"HTTP 3001"| BACK

    FRONT -->|"API requests / WebSocket"| ALB
    BACK -->|"PostgreSQL 5432"| RDS
    BACK -->|"AWS SDK / HTTPS 443"| S3
    USER -->|"Presigned PUT / GET — HTTPS 443"| S3

    S3 -->|"Object-created event: uploads/"| LAMBDA
    LAMBDA -->|"GetObject / PutObject — HTTPS 443"| S3
    LAMBDA -->|"POST /internal/images/events — HTTPS 443"| ALB

    BACK -->|"JWT / database credentials"| SM
    ECS -->|"Logs — HTTPS 443"| CW

    CI -->|"OIDC → AssumeRole"| AWS
    CI -->|"Push images — HTTPS 443"| ECR
    ECR -->|"Pull images — HTTPS 443"| ECS
    NAT -.->|"Private subnet outbound access"| ECS
```

### Flow in words

1. The **browser** reaches the app through the **ALB** (HTTPS 443), which
   routes to the **frontend** (Next.js :3000) and **backend** (NestJS :3001)
   Fargate services in the private subnets.
2. The **backend** talks to **RDS PostgreSQL** (5432), **S3** (via the AWS
   SDK), and reads credentials from **Secrets Manager**.
3. The **browser** uploads/downloads images directly with **presigned S3
   URLs** — objects land in `uploads/`.
4. An **S3 object-created event** triggers the **image-processor Lambda**,
   which reads from `uploads/`, writes the compressed result to `processed/`,
   and calls back to the backend (`POST /internal/images/events`) to mark the
   record `PROCESSED` / `FAILED`.
5. **GitHub Actions** authenticates to AWS via **OIDC** (no static keys),
   pushes images to **ECR**, and ECS pulls them to deploy.
6. **NAT gateways** give the private subnets outbound access (ECR pulls,
   Secrets Manager, AWS APIs), and containers ship logs to **CloudWatch**.
