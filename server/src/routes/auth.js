const express = require('express');
const axios = require('axios');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');

const router = express.Router();

function signToken(userId) {
  return jwt.sign({ userId }, process.env.JWT_SECRET, { expiresIn: '30d' });
}

function sanitizeUser(userDoc) {
  const obj = userDoc.toObject();
  delete obj.passwordHash;
  return obj;
}

function normalizeContact(raw) {
  const trimmed = String(raw || '').trim();
  if (!trimmed) return {};
  if (trimmed.includes('@')) {
    return { email: trimmed.toLowerCase() };
  }
  const normalizedPhone = trimmed.replace(/\s+/g, '');
  return { phone: normalizedPhone };
}

function makeBaseUsername(name, contact) {
  const cleanName = String(name || 'dev')
    .toLowerCase()
    .replace(/[^a-z0-9_]/g, '')
    .slice(0, 14);
  if (cleanName) return cleanName;
  if (contact.email) return contact.email.split('@')[0].replace(/[^a-z0-9_]/g, '').slice(0, 14) || 'dev';
  if (contact.phone) return `dev_${contact.phone.replace(/\D/g, '').slice(-6)}`;
  return 'dev';
}

async function generateUniqueUsername(base) {
  let candidate = base || 'dev';
  let exists = await User.exists({ username: candidate });
  while (exists) {
    const suffix = Math.floor(1000 + Math.random() * 9000);
    candidate = `${base}_${suffix}`;
    exists = await User.exists({ username: candidate });
  }
  return candidate;
}

// POST /api/auth/register
router.post('/register', async (req, res) => {
  try {
    const { name, emailOrPhone, password } = req.body || {};

    if (!name || !String(name).trim()) {
      return res.status(400).json({ error: 'Name is required' });
    }
    if (!emailOrPhone || !String(emailOrPhone).trim()) {
      return res.status(400).json({ error: 'Email or phone is required' });
    }
    if (!password || String(password).length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters' });
    }

    const contact = normalizeContact(emailOrPhone);
    if (!contact.email && !contact.phone) {
      return res.status(400).json({ error: 'Valid email or phone is required' });
    }

    const duplicateQuery = [];
    if (contact.email) duplicateQuery.push({ email: contact.email });
    if (contact.phone) duplicateQuery.push({ phone: contact.phone });

    const existingUser = await User.findOne({ $or: duplicateQuery });
    if (existingUser) {
      return res.status(409).json({ error: 'An account with this email or phone already exists' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const username = await generateUniqueUsername(makeBaseUsername(name, contact));

    const user = await User.create({
      name: String(name).trim(),
      username,
      ...contact,
      passwordHash,
    });

    const token = signToken(user._id);
    return res.status(201).json({ token, user: sanitizeUser(user) });
  } catch (err) {
    console.error('Register error:', err.message);
    return res.status(500).json({ error: 'Failed to create account' });
  }
});

// POST /api/auth/login
router.post('/login', async (req, res) => {
  try {
    const rawIdentifier = req.body?.emailOrPhone ?? req.body?.phone ?? req.body?.email ?? '';
    const { password } = req.body || {};

    if (!String(rawIdentifier).trim() || !password) {
      return res.status(400).json({ error: 'Credentials and password are required' });
    }

    const contact = normalizeContact(rawIdentifier);
    const lookup = [];
    if (contact.email) lookup.push({ email: contact.email });
    if (contact.phone) lookup.push({ phone: contact.phone });
    lookup.push({ username: String(rawIdentifier).trim() });

    const user = await User.findOne({ $or: lookup });
    if (!user || !user.passwordHash) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = signToken(user._id);
    return res.json({ token, user: sanitizeUser(user) });
  } catch (err) {
    console.error('Login error:', err.message);
    return res.status(500).json({ error: 'Login failed' });
  }
});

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
        $set: {
          name: login,
          avatarUrl: avatar_url || '',
          bio: bio || '',
          githubUrl: html_url || '',
        },
        $setOnInsert: {
          username: login,
        },
      },
      { upsert: true, new: true }
    );

    const token = signToken(user._id);
    return res.json({ token, user: sanitizeUser(user) });
  } catch (err) {
    console.error('GitHub OAuth error:', err.message);
    return res.status(500).json({ error: 'GitHub OAuth authentication failed' });
  }
});

module.exports = router;