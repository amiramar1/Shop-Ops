# ShopOps infrastructure handoff

- Region: us-east-1
- EKS cluster: eks-shopops
- Node group: shopops-workers (2x t3.medium)
- Kubernetes namespace for the app: retail
- ECR repositories: <account-id>.dkr.ecr.us-east-1.amazonaws.com/shopops/{ui,catalog,cart,orders,checkout}
- Storage class: gp3 (EBS CSI driver), see k8s/storageclass-gp3.yaml
- DynamoDB: state lock table shopops-terraform-locks; cart table shopops-carts (key id, index idx_global_customerId, see terraform/dynamodb.tf). The shopops-incidents table is not created yet (Step 6).
- IAM: LabRole only, no static AWS keys anywhere in the repo
- App deployment: k8s/deploy-retail.ps1 installs the five Helm charts into namespace retail (ui is exposed by a LoadBalancer; carts uses the real DynamoDB table).
- App deployment: k8s/deploy-retail.ps1 installs the five Helm charts into namespace retail (ui is exposed by a LoadBalancer; carts uses the real DynamoDB table).
