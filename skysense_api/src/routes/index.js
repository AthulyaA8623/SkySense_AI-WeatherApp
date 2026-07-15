const express = require('express');
const router = express.Router();
const chatRoutes = require('./chat.routes');
const insightsRoutes = require('./insights.routes');
const transcribeRoutes = require('./transcribe.routes');

// Mount chat routes
router.use('/chat', chatRoutes);

// Mount insights routes
router.use('/insights', insightsRoutes);

// Mount voice transcription route
router.use('/transcribe', transcribeRoutes);

module.exports = router;
