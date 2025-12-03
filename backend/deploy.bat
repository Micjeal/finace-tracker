@echo off
REM Finance Tracker Backend Deployment Script for Windows

echo 🚀 Starting Finance Tracker Backend Deployment...

REM Check if AWS CLI is configured
aws sts get-caller-identity >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ AWS CLI not configured. Please run 'aws configure' first.
    exit /b 1
)

REM Set variables
set ENVIRONMENT=%1
if "%ENVIRONMENT%"=="" set ENVIRONMENT=dev

set AWS_REGION=%2
if "%AWS_REGION%"=="" set AWS_REGION=us-east-1

echo 📋 Deployment Configuration:
echo    Environment: %ENVIRONMENT%
echo    AWS Region: %AWS_REGION%

REM Navigate to infrastructure directory
cd infra

REM Initialize Terraform if needed
if not exist ".terraform" (
    echo 🔧 Initializing Terraform...
    terraform init
)

REM Install Lambda dependencies
echo 📦 Installing Lambda dependencies...
cd ..\lambda
npm install --production

REM Return to infra directory
cd ..\infra

REM Plan Terraform deployment
echo 📋 Planning Terraform deployment...
terraform plan -var="environment=%ENVIRONMENT%" -var="aws_region=%AWS_REGION%" -out=tfplan

REM Apply Terraform deployment
echo 🚀 Applying Terraform deployment...
terraform apply tfplan

REM Get outputs
echo 📄 Deployment completed! Here are your endpoints:
echo.
for /f "tokens=*" %%i in ('terraform output -raw api_endpoint') do echo API Endpoint: %%i
for /f "tokens=*" %%i in ('terraform output -raw cognito_user_pool_id') do echo Cognito User Pool ID: %%i
for /f "tokens=*" %%i in ('terraform output -raw cognito_user_pool_client_id') do echo Cognito User Pool Client ID: %%i
for /f "tokens=*" %%i in ('terraform output -raw cognito_identity_pool_id') do echo Cognito Identity Pool ID: %%i
for /f "tokens=*" %%i in ('terraform output -raw s3_bucket_name') do echo S3 Bucket: %%i

echo.
echo ✅ Backend deployment completed successfully!
echo 💡 Save these values for your Flutter app configuration.