const express = require('express');
const axios = require('axios');
const jwt = require('jsonwebtoken');
const User = require('../models/User');

const router = express.Router();

// POST /api/auth/github
router.post('/github', async (req, res) => {
  const { code } = req.body;
  if (!code) {
    return res.status(400).json({ error: 'GitHub OAuth code is required' });
  }

  try {
    const tokenRes = await axios.post(
      'https://github.com/login/oauth/access_token',
      {
        client_id: process.env.GITHUB_CLIENT_ID,
        client_secret: process.env.GITHUB_CLIENT_SECRET,
        code,
      },
      { headers: { Accept: 'application/json' } }
    );

    const accessToken = tokenRes.data.access_token;
    if (!accessToken) {
      return res.status(401).json({ error: 'Failed to obtain GitHub access token' });
    }

    const userRes = await axios.get('https://api.github.com/user', {
      headers: { Authorization: `Bearer ${accessToken}` },
    });

    const { id, login, avatar_url, bio, html_url } = userRes.data;

    const user = await User.findOneAndUpdate(
      { githubId: id.toString() },
      {
        username: login,
        avatarUrl: avatar_url || '',
        bio: bio || '',
        githubUrl: html_url || '',
      },
      { upsert: true, new: true }
    );

    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '30d',
    });

    return res.json({ token, user });
  } catch (err) {
    console.error('GitHub OAuth error:', err.message);
    return res.status(500).json({ error: 'GitHub OAuth authentication failed' });
  }
});

module.exports = router;