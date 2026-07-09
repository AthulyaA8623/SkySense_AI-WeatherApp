const { errorResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

/**
 * Global error handler middleware
 */
const errorHandler = (err, req, res, next) => {
  logger.error(err.stack || err.message || err);

  // Default to 500 server error
  const statusCode = err.statusCode || 500;
  const message = err.message || 'Internal Server Error';

  errorResponse(res, err, message, statusCode);
};

module.exports = errorHandler;
