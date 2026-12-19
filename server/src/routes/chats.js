const express = require('express');
const Conversation = require('../models/Conversation');

const router = express.Router();

// GET /api/chats
router.get('/', async (req, res) => {
  try {
    const conversations = await Conversation.find().limit(50);
    res.json({ conversations });
  } catch (err) {
    console.error('GET /api/chats error:', err.message);
    res.status(500).json({ error: 'Failed to fetch conversations' });
  }
});

module.exports = router;