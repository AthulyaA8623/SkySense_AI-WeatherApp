const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chat.controller');
const { validateMessage } = require('../middlewares/validate.middleware');

// POST /api/v1/chat
router.post('/', validateMessage, chatController.sendMessage);

module.exports = router;
