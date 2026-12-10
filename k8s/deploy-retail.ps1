function Check($step) {
  if ($LASTEXITCODE -ne 0) {
    Write-Host "FAILED at: $step" -ForegroundColor Red
    exit 1
  }
  Write-Host "OK: $step" -ForegroundColor Green
}

helm upgrade --install catalog src\catalog\chart -n retail --create-namespace `
  --set app.persistence.provider=mysql `
  --set mysql.create=true
Check "catalog"

helm upgrade --install carts src\cart\chart -n retail `
  --set app.persistence.provider=dynamodb `
  --set app.persistence.dynamodb.tableName=shopops-carts `
  --set dynamodb.create=false
Check "carts"

helm upgrade --install orders src\orders\chart -n retail `
  --set app.persistence.provider=postgres `
  --set app.messaging.provider=rabbitmq `
  --set postgresql.create=true `
  --set rabbitmq.create=true
Check "orders"

helm upgrade --install checkout src\checkout\chart -n retail `
  --set app.persistence.provider=redis `
  --set app.endpoints.orders=http://orders:80 `
  --set redis.create=true
Check "checkout"

helm upgrade --install ui src\ui\chart -n retail `
  --set app.endpoints.catalog=http://catalog `
  --set app.endpoints.carts=http://carts `
  --set app.endpoints.checkout=http://checkout `
  --set app.endpoints.orders=http://orders `
  --set service.type=LoadBalancer
Check "ui"

Write-Host "All five services installed." -ForegroundColor Green
