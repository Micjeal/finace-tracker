# Finance Tracker Backend

This directory contains the serverless backend infrastructure and Lambda functions for the Finance Tracker application.

## Architecture

- **API Gateway**: HTTP API with Cognito JWT authorization
- **Lambda Functions**: Node.js functions for business logic
- **DynamoDB**: NoSQL database with single-table design
- **Cognito**: User authentication and authorization
- **S3**: Receipt and document storage
- **CloudWatch Events**: Scheduled currency rate updates

## Prerequisites

1. **AWS CLI** configured with appropriate permissions
2. **Terraform** >= 1.0
3. **Node.js** >= 18.x
4. **npm** for Lambda dependencies

## Quick Start

### Windows
```cmd
cd backend
deploy.bat dev us-east-1
```

### Linux/macOS
```bash
cd backend
chmod +x deploy.sh
./deploy.sh dev us-east-1
```

## Manual Deployment

1. **Install Lambda dependencies**:
   ```bash
   cd lambda
   npm install --production
   ```

2. **Deploy infrastructure**:
   ```bash
   cd infra
   terraform init
   terraform plan -var="environment=dev"
   terraform apply
   ```

3. **Get deployment outputs**:
   ```bash
   terraform output
   ```

## API Endpoints

### Authentication
- Uses Cognito JWT tokens in `Authorization: Bearer <token>` header

### Transactions
- `GET /transactions` - List user transactions
- `GET /transactions/{id}` - Get specific transaction
- `POST /transactions` - Create new transaction
- `PUT /transactions/{id}` - Update transaction
- `DELETE /transactions/{id}` - Delete transaction

### Categories
- `GET /categories` - List user categories
- `POST /categories` - Create new category

### Currency Rates
- `GET /currency-rates` - Get all currency rates
- `GET /currency-rates/{from}/{to}` - Get specific rate

### Dashboard
- `GET /dashboard` - Get dashboard summary data

## Data Models

### Transaction
```json
{
  "id": "uuid",
  "amount": 100.50,
  "currency": "USD",
  "originalAmount": 85.30,
  "originalCurrency": "EUR",
  "exchangeRate": 1.18,
  "category": "Food",
  "description": "Lunch",
  "date": "2024-01-15",
  "type": "expense",
  "createdAt": "2024-01-15T12:00:00Z"
}
```

### Category
```json
{
  "id": "uuid",
  "name": "Food",
  "type": "expense",
  "color": "#FF5722"
}
```

## Environment Variables

Lambda functions use these environment variables:
- `DYNAMODB_TABLE`: Main data table name
- `RATES_TABLE`: Currency rates table name
- `S3_BUCKET`: Receipts storage bucket
- `ENVIRONMENT`: Deployment environment

## Currency Rate Updates

- Scheduled every hour via CloudWatch Events
- Uses free tier exchange rate API
- Falls back to hardcoded rates if API unavailable
- Rates cached with 2-hour TTL in DynamoDB

## Security

- All API endpoints require Cognito JWT authentication
- IAM roles follow least privilege principle
- S3 bucket blocks public access
- DynamoDB uses fine-grained access control

## Monitoring

- CloudWatch Logs for all Lambda functions
- API Gateway access logs
- DynamoDB metrics
- Custom metrics for business logic

## Cost Optimization

- Pay-per-request DynamoDB billing
- Lambda functions with appropriate memory/timeout
- S3 Intelligent Tiering for receipts
- CloudWatch log retention policies

## Cleanup

To destroy all resources:
```bash
cd infra
terraform destroy
```

## Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure AWS CLI has sufficient permissions
2. **Lambda Timeout**: Increase timeout in `compute.tf`
3. **DynamoDB Throttling**: Switch to provisioned capacity if needed
4. **CORS Issues**: Check API Gateway CORS configuration

### Logs

View Lambda logs:
```bash
aws logs tail /aws/lambda/finance-tracker-api-dev --follow
```

### Testing

Test API endpoints:
```bash
# Get Cognito token first, then:
curl -H "Authorization: Bearer <token>" \
     https://your-api-id.execute-api.region.amazonaws.com/dev/transactions
```