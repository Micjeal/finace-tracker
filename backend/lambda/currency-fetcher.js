const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, PutCommand } = require('@aws-sdk/lib-dynamodb');
const https = require('https');

const client = new DynamoDBClient({});
const dynamodb = DynamoDBDocumentClient.from(client);
const RATES_TABLE = process.env.RATES_TABLE;

const BASE_URL = 'https://api.exchangerate-api.com/v4/latest';

exports.handler = async (event) => {
    console.log('Starting currency rate fetch...');
    
    try {
        const baseCurrencies = ['UGX','USD', 'EUR', 'GBP', 'JPY', 'CAD', 'AUD'];
        
        for (const baseCurrency of baseCurrencies) {
            await fetchAndStoreCurrencyRates(baseCurrency);
        }
        
        console.log('Currency rates updated successfully');
        
        return {
            statusCode: 200,
            body: JSON.stringify({
                message: 'Currency rates updated successfully',
                timestamp: new Date().toISOString()
            })
        };
    } catch (error) {
        console.error('Error fetching currency rates:', error);
        await storeFallbackRates();
        
        return {
            statusCode: 200,
            body: JSON.stringify({
                message: 'Using fallback currency rates',
                timestamp: new Date().toISOString()
            })
        };
    }
};

async function fetchAndStoreCurrencyRates(baseCurrency) {
    const url = `${BASE_URL}/${baseCurrency}`;
    
    try {
        const data = await makeHttpRequest(url);
        const rates = JSON.parse(data);
        
        if (!rates.rates) {
            throw new Error(`Invalid response format for ${baseCurrency}`);
        }
        
        const promises = Object.entries(rates.rates).map(([targetCurrency, rate]) => {
            const currencyPair = `${baseCurrency}_${targetCurrency}`;
            const expiresAt = Math.floor(Date.now() / 1000) + (2 * 60 * 60);
            
            return dynamodb.send(new PutCommand({
                TableName: RATES_TABLE,
                Item: {
                    currency_pair: currencyPair,
                    base_currency: baseCurrency,
                    target_currency: targetCurrency,
                    rate: rate,
                    last_updated: rates.date || new Date().toISOString().split('T')[0],
                    expires_at: expiresAt,
                    timestamp: new Date().toISOString()
                }
            }));
        });
        
        await Promise.all(promises);
        console.log(`Updated rates for ${baseCurrency}: ${Object.keys(rates.rates).length} pairs`);
        
    } catch (error) {
        console.error(`Error fetching rates for ${baseCurrency}:`, error);
        throw error;
    }
}

function makeHttpRequest(url) {
    return new Promise((resolve, reject) => {
        https.get(url, (response) => {
            let data = '';
            
            response.on('data', (chunk) => {
                data += chunk;
            });
            
            response.on('end', () => {
                if (response.statusCode === 200) {
                    resolve(data);
                } else {
                    reject(new Error(`HTTP ${response.statusCode}: ${data}`));
                }
            });
        }).on('error', (error) => {
            reject(error);
        });
    });
}

const FALLBACK_RATES = {
    USD: { EUR: 0.85, GBP: 0.73, JPY: 110.0, CAD: 1.25, AUD: 1.35 },
    EUR: { USD: 1.18, GBP: 0.86, JPY: 129.5, CAD: 1.47, AUD: 1.59 }
};

async function storeFallbackRates() {
    console.log('Using fallback rates...');
    
    const promises = [];
    const expiresAt = Math.floor(Date.now() / 1000) + (60 * 60);
    
    Object.entries(FALLBACK_RATES).forEach(([baseCurrency, rates]) => {
        Object.entries(rates).forEach(([targetCurrency, rate]) => {
            const currencyPair = `${baseCurrency}_${targetCurrency}`;
            
            promises.push(
                dynamodb.send(new PutCommand({
                    TableName: RATES_TABLE,
                    Item: {
                        currency_pair: currencyPair,
                        base_currency: baseCurrency,
                        target_currency: targetCurrency,
                        rate: rate,
                        last_updated: new Date().toISOString().split('T')[0],
                        expires_at: expiresAt,
                        timestamp: new Date().toISOString(),
                        is_fallback: true
                    }
                }))
            );
        });
    });
    
    await Promise.all(promises);
}