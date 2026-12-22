const express = require('express');
const User = require('../models/User');

const router = express.Router();

// GET /api/users/check-username?username=tanush_dev
router.get('/check-username', async (req, res) => {
  try {
    const raw = String(req.query.username || '')
      .trim()
      .toLowerCase()
      .replace(/^@+/, '');

    if (!/^[a-z0-9._]{3,20}$/.test(raw)) {
      return res.json({
        available: false,
        message: 'Use 3–20 letters, numbers, dots, or underscores.',
      });
    }

    const exists = await User.findOne({ username: raw }).select('_id');
    res.json({
      available: !exists,
      username: raw,
      message: exists ? 'Already taken' : 'Username is available!',
    });
  } catch (err) {
    console.error('Check username error:', err.message);
    res.status(500).json({ available: false, message: 'Server error' });
  }
});

// GET /api/users?search=tanush
router.get('/', async (req, res) => {
  try {
    const search = String(req.query.search || '')
      .trim()
      .replace(/^@+/, '');

    const filter = search
      ? {
          $or: [
            { username: { $regex: search, $options: 'i' } },
            { name: { $regex: search, $options: 'i' } },
          ],
        }
      : {};

    const users = await User.find(filter)
      .select('name username email')
      .limit(25)
      .lean();

    res.json({ users });
  } catch (err) {
    console.error('Search users error:', err.message);
    res.status(500).json({ error: 'Failed to search users' });
  }
});

module.exports = router;