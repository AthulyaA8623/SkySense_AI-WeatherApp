require('dotenv').config();

const env = {
  port: process.env.PORT || 3000,
  geminiApiKey: process.env.GEMINI_API_KEY,
  weatherApiKey: process.env.WEATHER_API_KEY,

  // PostgreSQL / pgvector
  dbHost: process.env.DB_HOST || 'localhost',
  dbPort: parseInt(process.env.DB_PORT || '5432', 10),
  dbName: process.env.DB_NAME || 'skysense',
  dbUser: process.env.DB_USER || 'postgres',
  dbPassword: process.env.DB_PASSWORD,
  databaseUrl: process.env.DATABASE_URL,
};

// Validate critical env variables
if (!env.geminiApiKey) {
  console.warn('WARNING: GEMINI_API_KEY is not defined in the environment variables.');
}

if (!env.dbPassword && !env.databaseUrl) {
  console.warn('WARNING: No database credentials found. Vector DB features will be disabled.');
}

module.exports = env;
