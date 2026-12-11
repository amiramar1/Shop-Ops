
param(
  [Parameter(Mandatory=$true)]
  [string]$ImageTag,

  [string]$AwsRegion = "us-east-1"
)

# Check required tools
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
  Write-Host "AWS CLI is not installed." -ForegroundColor Red
  exit 1
}

if (-not (Get-Command helm -ErrorAction SilentlyContinue)) {
  Write-Host "Helm is not installed." -ForegroundColor Red
  exit 1
}

# Get AWS account ID
$AwsAccountId = aws sts get-caller-identity --query Account --output text --region $AwsRegion

if ($LASTEXITCODE -ne 0) {
  Write-Host "Failed to retrieve AWS account ID." -ForegroundColor Red
  exit 1
}

# Build ECR registry URL
$EcrRegistry = "$AwsAccountId.dkr.ecr.$AwsRegion.amazonaws.com"

Write-Host "Using ECR registry: $EcrRegistry" -ForegroundColor Cyan
Write-Host "Using image tag: $ImageTag" -ForegroundColor Cyan

# Check deployment command result
function Check($step) {
  if ($LASTEXITCODE -ne 0) {
    Write-Host "FAILED at: $step" -ForegroundColor Red
    exit 1
  }
  Write-Host "OK: $step" -ForegroundColor Green
}

# Catalog
helm upgrade --install catalog src\catalog\chart -n retail --create-namespace `
  --set-string "image.repository=$EcrRegistry/shopops/catalog" `
  --set-string "image.tag=$ImageTag" `
  --set app.persistence.provider=mysql `
  --set mysql.create=true
Check "catalog"

# Cart
helm upgrade --install carts src\cart\chart -n retail `
  --set-string "image.repository=$EcrRegistry/shopops/cart" `
  --set-string "image.tag=$ImageTag" `
  --set app.persistence.provider=dynamodb `
  --set app.persistence.dynamodb.tableName=shopops-carts `
  --set app.persistence.dynamodb.region=$AwsRegion `
  --set dynamodb.create=false
Check "carts"

# Orders
helm upgrade --install orders src\orders\chart -n retail `
  --set-string "image.repository=$EcrRegistry/shopops/orders" `
  --set-string "image.tag=$ImageTag" `
  --set app.persistence.provider=postgres `
  --set app.messaging.provider=rabbitmq `
  --set postgresql.create=true `
  --set rabbitmq.create=true
Check "orders"

# Checkout
helm upgrade --install checkout src\checkout\chart -n retail `
  --set-string "image.repository=$EcrRegistry/shopops/checkout" `
  --set-string "image.tag=$ImageTag" `
  --set app.persistence.provider=redis `
  --set app.endpoints.orders=http://orders:80 `
  --set redis.create=true
Check "checkout"

# UI
helm upgrade --install ui src\ui\chart -n retail `
  --set-string "image.repository=$EcrRegistry/shopops/ui" `
  --set-string "image.tag=$ImageTag" `
  --set app.endpoints.catalog=http://catalog `
  --set app.endpoints.carts=http://carts `
  --set app.endpoints.checkout=http://checkout `
  --set app.endpoints.orders=http://orders `
  --set service.type=LoadBalancer
Check "ui"

Write-Host "All five services installed successfully." -ForegroundColor Green
