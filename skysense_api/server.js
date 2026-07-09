require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');

const config = require('./src/config/env');
const logger = require('./src/utils/logger');
const routes = require('./src/routes');
const errorHandler = require('./src/middlewares/error.middleware');

const app = express();

// Middlewares
app.use(cors());
app.use(express.json()); // Parse JSON payloads
app.use(morgan('dev')); // Logging HTTP requests

// API Routes
app.use('/api/v1', routes);

// Global Error Handler
app.use(errorHandler);

// Start Server
const PORT = config.port || 3000;
const server = app.listen(PORT, () => {
  logger.info(`SkySense API Backend running on http://localhost:${PORT}`);
});

// Handle port already in use error gracefully
server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    logger.error(`Port ${PORT} is already in use. Please stop the other process and restart.`);
  } else {
    logger.error('Server error:', err);
  }
  process.exit(1);
});

// Keep the server alive — log unhandled rejections/exceptions instead of crashing
process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Promise Rejection:', reason);
});

process.on('uncaughtException', (err) => {
  logger.error('Uncaught Exception:', err);
});
