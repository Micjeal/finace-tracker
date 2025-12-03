# Finance Tracker Architecture & Infrastructure

This document outlines the technical architecture, AWS infrastructure, and CI/CD pipelines for the Finance Tracker application.

## 1. High-Level Architecture

The system follows a **Serverless** architecture on AWS to ensure scalability, low maintenance, and cost-effectiveness.

### Components

- **Frontend**: Flutter (Mobile/Web/Desktop)
- **API Layer**: Amazon API Gateway + AWS Lambda
- **Auth**: Amazon Cognito (User Pools & Identity Pools)
- **Database**: Amazon DynamoDB (Single Table Design recommended)
- **Caching/State**: Amazon ElastiCache (Redis) or DynamoDB with DAX (optional for high scale)
- **AI/Insights**: Amazon Q (Business) connected to data sources
- **Storage**: Amazon S3 (Receipts, exports)

### Data Flow

1.  **Auth**: App authenticates via Cognito. Receives JWT.
2.  **API Requests**: App sends signed requests to API Gateway.
3.  **Business Logic**: API Gateway triggers Lambda functions (Node.js/Dart runtime).
4.  **Persistence**: Lambda reads/writes to DynamoDB.
5.  **Async Processing**: Heavy tasks (PDF generation, forecasting) are pushed to SQS -> Lambda.
6.  **Currency Rates**: A scheduled CloudWatch Event triggers a "Rate Fetcher" Lambda every hour. It fetches rates from external API (Fixer/Layer) and updates a "Rates" table/cache.

## 2. Infrastructure as Code (Terraform)

We use Terraform to provision resources.

### Directory Structure (`backend/infra`)

- `main.tf`: Provider config.
- `auth.tf`: Cognito User Pool, Client, Identity Pool.
- `api.tf`: API Gateway (HTTP API), Routes, Integrations.
- `compute.tf`: Lambda functions, IAM roles, Layers.
- `database.tf`: DynamoDB tables (Transactions, Rates, UserSettings).
- `storage.tf`: S3 buckets.

### Key Resources

- **DynamoDB Table**: `FinanceTrackerData` (Partition Key: `PK`, Sort Key: `SK`).
- **Cognito**: Standard user/password + Social IdPs (Google/Apple).

## 3. CI/CD Pipeline

We use **GitHub Actions** (or AWS CodePipeline) for automation.

### Workflows

#### `flutter-build.yml` (On Pull Request / Push to main)

1.  **Setup**: Checkout code, install Flutter.
2.  **Lint**: `flutter analyze`.
3.  **Test**: `flutter test`.
4.  **Build**:
    - Android: `flutter build apk`
    - iOS: `flutter build ios` (requires macOS runner)
    - Web: `flutter build web`

#### `backend-deploy.yml` (On Push to main)

1.  **Setup**: Install Terraform / Serverless Framework.
2.  **Test**: Run backend unit tests.
3.  **Deploy**: `terraform apply -auto-approve` (or `sls deploy`).

## 4. Currency Handling Strategy

- **Storage**: Always store `original_amount`, `original_currency`, `converted_amount` (in user's base), and `exchange_rate_used`.
- **Updates**: Rates are cached. Historical transactions are NOT auto-updated when rates change.

## 5. AI Integration (Amazon Q)

- **Setup**: Connect Amazon Q to a read-only view of the DynamoDB data (via Glue/Athena or direct connector if available).
- **Usage**: Backend exposes a proxy endpoint `/api/ask-q` that relays user questions to Amazon Q client, enforcing tenant isolation.
