@echo off
echo Installing Terraform...
powershell -Command "Invoke-WebRequest -Uri 'https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_windows_amd64.zip' -OutFile 'terraform.zip'"
powershell -Command "Expand-Archive -Path 'terraform.zip' -DestinationPath '.'"
del terraform.zip

echo Checking AWS CLI...
aws --version
if %errorlevel% neq 0 (
    echo Please install AWS CLI first: https://aws.amazon.com/cli/
    pause
    exit /b 1
)

echo Deploying backend...
cd infra
..\terraform.exe init
..\terraform.exe plan -var="environment=dev" -var="aws_region=us-east-1" -out=tfplan
..\terraform.exe apply tfplan

echo Getting outputs...
..\terraform.exe output