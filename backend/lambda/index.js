const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, PutCommand, GetCommand, QueryCommand, UpdateCommand, DeleteCommand, ScanCommand } = require('@aws-sdk/lib-dynamodb');
const { S3Client } = require('@aws-sdk/client-s3');
const { v4: uuidv4 } = require('uuid');

const client = new DynamoDBClient({});
const dynamodb = DynamoDBDocumentClient.from(client);
const s3 = new S3Client({});

const DYNAMODB_TABLE = process.env.DYNAMODB_TABLE;
const RATES_TABLE = process.env.RATES_TABLE;
const S3_BUCKET = process.env.S3_BUCKET;

exports.handler = async (event) => {
    const { httpMethod, path, pathParameters, body, headers } = event;
    
    try {
        const userId = getUserIdFromToken(headers.authorization);
        const response = await routeRequest(httpMethod, path, pathParameters, body, userId);
        
        return {
            statusCode: response.statusCode || 200,
            headers: {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*',
                'Access-Control-Allow-Headers': 'Content-Type,Authorization',
                'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS'
            },
            body: JSON.stringify(response.body)
        };
    } catch (error) {
        console.error('Error:', error);
        return {
            statusCode: 500,
            headers: {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            body: JSON.stringify({ error: 'Internal server error' })
        };
    }
};

function getUserIdFromToken(authHeader) {
    if (!authHeader) throw new Error('No authorization header');
    
    const token = authHeader.replace('Bearer ', '');
    const payload = JSON.parse(Buffer.from(token.split('.')[1], 'base64').toString());
    return payload.sub;
}

async function routeRequest(method, path, pathParams, body, userId) {
    const parsedBody = body ? JSON.parse(body) : {};
    
    if (path.startsWith('/transactions')) {
        return await handleTransactions(method, pathParams, parsedBody, userId);
    } else if (path.startsWith('/categories')) {
        return await handleCategories(method, pathParams, parsedBody, userId);
    } else if (path.startsWith('/currency-rates')) {
        return await handleCurrencyRates(method, pathParams, parsedBody);
    } else if (path.startsWith('/dashboard')) {
        return await handleDashboard(method, pathParams, parsedBody, userId);
    }
    
    return { statusCode: 404, body: { error: 'Not found' } };
}

async function handleTransactions(method, pathParams, body, userId) {
    switch (method) {
        case 'GET':
            if (pathParams && pathParams.id) {
                return await getTransaction(userId, pathParams.id);
            }
            return await getTransactions(userId, body);
            
        case 'POST':
            return await createTransaction(userId, body);
            
        case 'PUT':
            return await updateTransaction(userId, pathParams.id, body);
            
        case 'DELETE':
            return await deleteTransaction(userId, pathParams.id);
            
        default:
            return { statusCode: 405, body: { error: 'Method not allowed' } };
    }
}

async function createTransaction(userId, transaction) {
    const transactionId = uuidv4();
    const timestamp = new Date().toISOString();
    
    const item = {
        PK: `USER#${userId}`,
        SK: `TRANSACTION#${transactionId}`,
        GSI1PK: `USER#${userId}#TRANSACTIONS`,
        GSI1SK: timestamp,
        id: transactionId,
        userId,
        amount: transaction.amount,
        currency: transaction.currency,
        originalAmount: transaction.originalAmount || transaction.amount,
        originalCurrency: transaction.originalCurrency || transaction.currency,
        exchangeRate: transaction.exchangeRate || 1,
        category: transaction.category,
        description: transaction.description,
        date: transaction.date,
        type: transaction.type,
        createdAt: timestamp,
        updatedAt: timestamp
    };
    
    await dynamodb.send(new PutCommand({
        TableName: DYNAMODB_TABLE,
        Item: item
    }));
    
    return { body: item };
}

async function getTransactions(userId, filters = {}) {
    const params = {
        TableName: DYNAMODB_TABLE,
        IndexName: 'GSI1',
        KeyConditionExpression: 'GSI1PK = :pk',
        ExpressionAttributeValues: {
            ':pk': `USER#${userId}#TRANSACTIONS`
        },
        ScanIndexForward: false,
        Limit: filters.limit || 50
    };
    
    if (filters.startDate) {
        params.KeyConditionExpression += ' AND GSI1SK >= :startDate';
        params.ExpressionAttributeValues[':startDate'] = filters.startDate;
    }
    
    const result = await dynamodb.send(new QueryCommand(params));
    
    return { body: { transactions: result.Items } };
}

async function getTransaction(userId, transactionId) {
    const result = await dynamodb.send(new GetCommand({
        TableName: DYNAMODB_TABLE,
        Key: {
            PK: `USER#${userId}`,
            SK: `TRANSACTION#${transactionId}`
        }
    }));
    
    if (!result.Item) {
        return { statusCode: 404, body: { error: 'Transaction not found' } };
    }
    
    return { body: result.Item };
}

async function updateTransaction(userId, transactionId, updates) {
    const timestamp = new Date().toISOString();
    
    const params = {
        TableName: DYNAMODB_TABLE,
        Key: {
            PK: `USER#${userId}`,
            SK: `TRANSACTION#${transactionId}`
        },
        UpdateExpression: 'SET updatedAt = :timestamp',
        ExpressionAttributeValues: {
            ':timestamp': timestamp
        },
        ReturnValues: 'ALL_NEW'
    };
    
    const updateFields = ['amount', 'currency', 'category', 'description', 'date', 'type'];
    updateFields.forEach(field => {
        if (updates[field] !== undefined) {
            params.UpdateExpression += `, ${field} = :${field}`;
            params.ExpressionAttributeValues[`:${field}`] = updates[field];
        }
    });
    
    const result = await dynamodb.send(new UpdateCommand(params));
    
    return { body: result.Attributes };
}

async function deleteTransaction(userId, transactionId) {
    await dynamodb.send(new DeleteCommand({
        TableName: DYNAMODB_TABLE,
        Key: {
            PK: `USER#${userId}`,
            SK: `TRANSACTION#${transactionId}`
        }
    }));
    
    return { body: { message: 'Transaction deleted successfully' } };
}

async function handleCategories(method, pathParams, body, userId) {
    switch (method) {
        case 'GET':
            return await getCategories(userId);
        case 'POST':
            return await createCategory(userId, body);
        default:
            return { statusCode: 405, body: { error: 'Method not allowed' } };
    }
}

async function getCategories(userId) {
    const result = await dynamodb.send(new QueryCommand({
        TableName: DYNAMODB_TABLE,
        KeyConditionExpression: 'PK = :pk AND begins_with(SK, :sk)',
        ExpressionAttributeValues: {
            ':pk': `USER#${userId}`,
            ':sk': 'CATEGORY#'
        }
    }));
    
    return { body: { categories: result.Items } };
}

async function createCategory(userId, category) {
    const categoryId = uuidv4();
    const timestamp = new Date().toISOString();
    
    const item = {
        PK: `USER#${userId}`,
        SK: `CATEGORY#${categoryId}`,
        id: categoryId,
        name: category.name,
        type: category.type,
        color: category.color,
        createdAt: timestamp
    };
    
    await dynamodb.send(new PutCommand({
        TableName: DYNAMODB_TABLE,
        Item: item
    }));
    
    return { body: item };
}

async function handleCurrencyRates(method, pathParams, body) {
    if (method === 'GET') {
        const { from, to } = pathParams || {};
        
        if (from && to) {
            return await getCurrencyRate(from, to);
        }
        
        return await getAllCurrencyRates();
    }
    
    return { statusCode: 405, body: { error: 'Method not allowed' } };
}

async function getCurrencyRate(from, to) {
    const currencyPair = `${from}_${to}`;
    
    const result = await dynamodb.send(new GetCommand({
        TableName: RATES_TABLE,
        Key: { currency_pair: currencyPair }
    }));
    
    if (!result.Item) {
        return { statusCode: 404, body: { error: 'Currency rate not found' } };
    }
    
    return { body: result.Item };
}

async function getAllCurrencyRates() {
    const result = await dynamodb.send(new ScanCommand({
        TableName: RATES_TABLE
    }));
    
    return { body: { rates: result.Items } };
}

async function handleDashboard(method, pathParams, body, userId) {
    if (method === 'GET') {
        return await getDashboardData(userId, body);
    }
    
    return { statusCode: 405, body: { error: 'Method not allowed' } };
}

async function getDashboardData(userId, filters = {}) {
    const startDate = filters.startDate || new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
    const endDate = filters.endDate || new Date().toISOString();
    
    const result = await dynamodb.send(new QueryCommand({
        TableName: DYNAMODB_TABLE,
        IndexName: 'GSI1',
        KeyConditionExpression: 'GSI1PK = :pk AND GSI1SK BETWEEN :startDate AND :endDate',
        ExpressionAttributeValues: {
            ':pk': `USER#${userId}#TRANSACTIONS`,
            ':startDate': startDate,
            ':endDate': endDate
        }
    }));
    
    const transactions = result.Items;
    
    const totalIncome = transactions
        .filter(t => t.type === 'income')
        .reduce((sum, t) => sum + t.amount, 0);
    
    const totalExpenses = transactions
        .filter(t => t.type === 'expense')
        .reduce((sum, t) => sum + t.amount, 0);
    
    const categoryBreakdown = transactions.reduce((acc, t) => {
        if (!acc[t.category]) {
            acc[t.category] = { income: 0, expense: 0 };
        }
        acc[t.category][t.type] += t.amount;
        return acc;
    }, {});
    
    return {
        body: {
            summary: {
                totalIncome,
                totalExpenses,
                netIncome: totalIncome - totalExpenses,
                transactionCount: transactions.length
            },
            categoryBreakdown,
            recentTransactions: transactions.slice(0, 10)
        }
    };
}