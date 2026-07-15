const express = require('express');
const multer = require('multer');
const router = express.Router();
const transcribeController = require('../controllers/transcribe.controller');

// Store audio in memory — no temp files, works cross-platform
const upload = multer({ storage: multer.memoryStorage() });

// POST /api/v1/transcribe
// Accepts: multipart/form-data with field name "file"
router.post('/', upload.single('file'), transcribeController.transcribeAudio);

module.exports = router;
