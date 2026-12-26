const express = require('express');
const jwt = require('jsonwebtoken');
const Conversation = require('../models/Conversation');
const Message = require('../models/Message');

const router = express.Router();

// Simple inline auth check (or use your existing authMiddleware)
function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Unauthorized' });

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.userId = decoded.userId;
    next();
  } catch {
    res.status(401).json({ error: 'Invalid token' });
  }
}

// POST /api/chats/open  { targetUserId }
router.post('/open', requireAuth, async (req, res) => {
  try {
    const { targetUserId } = req.body;
    if (!targetUserId) {
      return res.status(400).json({ error: 'targetUserId is required' });
    }

    let conversation = await Conversation.findOne({
      participants: { $all: [req.userId, targetUserId] },
    });

    if (!conversation) {
      conversation = await Conversation.create({
        participants: [req.userId, targetUserId],
      });
    }

    const messages = await Message.find({ conversationId: conversation._id })
      .sort({ createdAt: 1 })
      .limit(100)
      .lean();

    res.json({ conversationId: conversation._id, messages });
  } catch (err) {
    console.error('Open chat error:', err.message);
    res.status(500).json({ error: 'Failed to open chat' });
  }
});

module.exports = router;