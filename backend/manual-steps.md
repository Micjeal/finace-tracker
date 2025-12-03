# Manual Deployment Steps

Since Terraform is not installed, follow these steps:

## 1. Install Prerequisites

### Install Terraform
```cmd
# Download from: https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_windows_amd64.zip
# Extract terraform.exe to backend folder or add to PATH
```

### Install AWS CLI (if not installed)
```cmd
# Download from: https://aws.amazon.com/cli/
# Run: aws configure
```

## 2. Deploy Backend

```cmd
cd backend\infra
terraform init
terraform plan -var="environment=dev" -var="aws_region=us-east-1"
terraform apply
```

## 3. Alternative: Use AWS Console

### Create DynamoDB Tables:
1. **finance-tracker-data-dev**
   - Partition key: PK (String)
   - Sort key: SK (String)
   - GSI: GSI1PK (String), GSI1SK (String)

2. **finance-tracker-rates-dev**
   - Partition key: currency_pair (String)
   - TTL: expires_at

### Create Lambda Functions:
1. Upload `lambda` folder as ZIP
2. Set runtime: Node.js 18.x
3. Set environment variables:
   - DYNAMODB_TABLE: finance-tracker-data-dev
   - RATES_TABLE: finance-tracker-rates-dev

### Create API Gateway:
1. HTTP API
2. Add routes: ANY /{proxy+}
3. Add Cognito authorizer

### Create Cognito User Pool:
1. Standard configuration
2. Email verification
3. Create app client

## 4. Test Deployment

```cmd
# Test API endpoint
curl https://your-api-id.execute-api.us-east-1.amazonaws.com/dev/transactions
```

## 5. Get Configuration Values

Save these for Flutter app:
- API Endpoint
- Cognito User Pool ID
- Cognito Client ID
- S3 Bucket Name