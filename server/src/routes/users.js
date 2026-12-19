const express = require('express');
const User = require('../models/User');

const router = express.Router();

// GET /api/users (Explore feed)
router.get('/', async (req, res) => {
  try {
    const users = await User.find().select('-passwordHash').limit(50);
    res.json({ users });
  } catch (err) {
    console.error('GET /api/users error:', err.message);
    res.status(500).json({ error: 'Failed to fetch users' });
  }
});

module.exports = router;