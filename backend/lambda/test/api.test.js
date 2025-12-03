// Basic test file for Lambda functions
// Run with: npm test

const { handler } = require('../index');

// Mock AWS SDK
jest.mock('aws-sdk', () => ({
  DynamoDB: {
    DocumentClient: jest.fn(() => ({
      put: jest.fn().mockReturnValue({ promise: () => Promise.resolve({}) }),
      get: jest.fn().mockReturnValue({ promise: () => Promise.resolve({ Item: {} }) }),
      query: jest.fn().mockReturnValue({ promise: () => Promise.resolve({ Items: [] }) }),
      update: jest.fn().mockReturnValue({ promise: () => Promise.resolve({ Attributes: {} }) }),
      delete: jest.fn().mockReturnValue({ promise: () => Promise.resolve({}) })
    }))
  },
  S3: jest.fn(() => ({}))
}));

describe('Lambda API Handler', () => {
  const mockEvent = {
    httpMethod: 'GET',
    path: '/transactions',
    headers: {
      authorization: 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ0ZXN0LXVzZXItaWQifQ.test'
    }
  };

  beforeEach(() => {
    process.env.DYNAMODB_TABLE = 'test-table';
    process.env.RATES_TABLE = 'test-rates-table';
    process.env.S3_BUCKET = 'test-bucket';
  });

  test('should handle GET /transactions', async () => {
    const result = await handler(mockEvent);
    
    expect(result.statusCode).toBe(200);
    expect(result.headers['Content-Type']).toBe('application/json');
  });

  test('should handle CORS headers', async () => {
    const result = await handler(mockEvent);
    
    expect(result.headers['Access-Control-Allow-Origin']).toBe('*');
    expect(result.headers['Access-Control-Allow-Headers']).toBe('Content-Type,Authorization');
  });

  test('should handle missing authorization', async () => {
    const eventWithoutAuth = { ...mockEvent, headers: {} };
    const result = await handler(eventWithoutAuth);
    
    expect(result.statusCode).toBe(500);
  });
});