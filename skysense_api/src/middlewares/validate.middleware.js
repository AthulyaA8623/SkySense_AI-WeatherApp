const { errorResponse } = require('../utils/apiResponse');

/**
 * Validates that the incoming request has a non-empty message field.
 */
const validateMessage = (req, res, next) => {
  const { message } = req.body;
  
  if (!message || typeof message !== 'string' || message.trim() === '') {
    return errorResponse(res, 'A non-empty message string is required in the request body', 'Validation Error', 400);
  }
  
  next();
};

module.exports = {
  validateMessage,
};
