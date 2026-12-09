# Kubernetes Deployments

This directory contains the Kubernetes configuration files
for deploying the ShopOps microservices on Amazon EKS.

## Planned deployment files

- ui-deployment.yaml
- catalog-deployment.yaml
- cart-deployment.yaml
- orders-deployment.yaml
- checkout-deployment.yaml

## Deployment namespace

All application services will run in the `retail` namespace.

## Container registry

Docker images will be stored in Amazon ECR.
