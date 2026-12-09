# ShopOps infrastructure handoff

- Region: us-east-1
- EKS cluster: eks-shopops
- Node group: shopops-workers (2x t3.medium)
- Kubernetes namespace for the app: retail
- ECR repositories: <account-id>.dkr.ecr.us-east-1.amazonaws.com/shopops/{ui,catalog,cart,orders,checkout}
- Storage class: gp3 (EBS CSI driver), see k8s/storageclass-gp3.yaml
- DynamoDB: Terraform state lock table (shopops-terraform-locks) exists. Application tables shopops-carts and shopops-incidents are NOT created yet (planned for Step 3 and Step 6).
- IAM: LabRole only, no static AWS keys anywhere in the repo

