#!/bin/bash

# Finance Tracker Backend Deployment Script

set -e

echo "🚀 Starting Finance Tracker Backend Deployment..."

# Check if AWS CLI is configured
if ! aws sts get-caller-identity > /dev/null 2>&1; then
    echo "❌ AWS CLI not configured. Please run 'aws configure' first."
    exit 1
fi

# Set variables
ENVIRONMENT=${1:-dev}
AWS_REGION=${2:-us-east-1}

echo "📋 Deployment Configuration:"
echo "   Environment: $ENVIRONMENT"
echo "   AWS Region: $AWS_REGION"

# Navigate to infrastructure directory
cd infra

# Initialize Terraform if needed
if [ ! -d ".terraform" ]; then
    echo "🔧 Initializing Terraform..."
    terraform init
fi

# Install Lambda dependencies
echo "📦 Installing Lambda dependencies..."
cd ../lambda
npm install --production

# Return to infra directory
cd ../infra

# Plan Terraform deployment
echo "📋 Planning Terraform deployment..."
terraform plan \
    -var="environment=$ENVIRONMENT" \
    -var="aws_region=$AWS_REGION" \
    -out=tfplan

# Apply Terraform deployment
echo "🚀 Applying Terraform deployment..."
terraform apply tfplan

# Get outputs
echo "📄 Deployment completed! Here are your endpoints:"
echo ""
echo "API Endpoint: $(terraform output -raw api_endpoint)"
echo "Cognito User Pool ID: $(terraform output -raw cognito_user_pool_id)"
echo "Cognito User Pool Client ID: $(terraform output -raw cognito_user_pool_client_id)"
echo "Cognito Identity Pool ID: $(terraform output -raw cognito_identity_pool_id)"
echo "S3 Bucket: $(terraform output -raw s3_bucket_name)"

echo ""
echo "✅ Backend deployment completed successfully!"
echo "💡 Save these values for your Flutter app configuration."