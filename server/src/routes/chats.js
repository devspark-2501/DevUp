const express = require('express');
const jwt = require('jsonwebtoken');
const Conversation = require('../models/Conversation');
const Message = require('../models/Message');

const router = express.Router();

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

// GET /api/chats -> list saved conversations + unread count for current user
router.get('/', requireAuth, async (req, res) => {
  try {
    const conversations = await Conversation.find({
      participants: req.userId,
    })
      .sort({ updatedAt: -1 })
      .populate('participants', 'name username email')
      .lean();

    const formatted = await Promise.all(
      conversations.map(async (conv) => {
        const otherUser = (conv.participants || []).find(
          (p) => String(p._id) !== String(req.userId)
        );
        const unreadCount = await Message.countDocuments({
          conversationId: conv._id,
          senderId: { $ne: req.userId },
          seen: { $ne: true },
        });
        return {
          conversationId: String(conv._id),
          lastMessage: conv.lastMessage || '',
          unreadCount,
          updatedAt: conv.updatedAt,
          targetUser: otherUser
            ? {
                _id: String(otherUser._id),
                name: otherUser.name || 'Developer',
                username: otherUser.username || '',
                email: otherUser.email || '',
              }
            : null,
        };
      })
    );

    res.json({ conversations: formatted });
  } catch (err) {
    console.error('List chats error:', err.message);
    res.status(500).json({ error: 'Failed to load chats' });
  }
});

// POST /api/chats/open -> { targetUserId }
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

    await Message.updateMany(
      {
        conversationId: conversation._id,
        senderId: { $ne: req.userId },
        seen: { $ne: true },
      },
      { $set: { seen: true } }
    );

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