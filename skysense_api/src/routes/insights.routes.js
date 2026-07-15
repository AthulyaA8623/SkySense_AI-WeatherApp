const express = require('express');
const router = express.Router();

// POST /api/v1/insights
// Proxies to Python AI microservice to generate 4 forecast insight cards
router.post('/', async (req, res, next) => {
  try {
    const response = await fetch('http://127.0.0.1:8000/ai/forecast-insights', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(req.body),
    });

    if (!response.ok) {
      throw new Error(`Python AI service returned status: ${response.status}`);
    }

    const data = await response.json();
    res.json(data);
  } catch (error) {
    next(error);
  }
});

module.exports = router;
