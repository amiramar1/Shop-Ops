
# ShopOps Kubernetes Deployment

## Namespace
- retail

## Microservices
- ui
- catalog
- cart
- orders
- checkout

## Deployment requirements
- Deploy all five microservices to the retail namespace.
- Expose the UI using a Kubernetes LoadBalancer service.
- Configure the required service-to-service communication.
- Configure cart persistence using DynamoDB.
- Use Amazon ECR images for the application deployments.

## Deployment target
Amazon EKS
