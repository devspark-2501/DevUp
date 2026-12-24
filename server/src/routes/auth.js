const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');

const router = express.Router();

function normalizeUsername(raw) {
  return String(raw || '')
    .trim()
    .toLowerCase()
    .replace(/^@+/, '');
}

function isValidUsername(username) {
  return /^[a-z0-9._]{3,20}$/.test(username);
}

// POST /api/auth/register
router.post('/register', async (req, res) => {
  try {
    const { name, emailOrPhone, username, password } = req.body;

    if (!name || !emailOrPhone || !username || !password) {
      return res.status(400).json({ error: 'All fields are required.' });
    }
    if (String(password).length < 6) {
      return res
        .status(400)
        .json({ error: 'Password must be at least 6 characters.' });
    }

    const cleanContact = String(emailOrPhone).trim().toLowerCase();
    const isEmail = cleanContact.includes('@');
    const cleanUsername = normalizeUsername(username);

    if (!isValidUsername(cleanUsername)) {
      return res.status(400).json({
        error:
          'Username must be 3–20 characters (letters, numbers, . or _ only).',
      });
    }

    const existingContact = await User.findOne(
      isEmail ? { email: cleanContact } : { phone: cleanContact }
    );
    if (existingContact) {
      return res
        .status(409)
        .json({ error: 'An account with this email or phone already exists.' });
    }

    const existingUsername = await User.findOne({ username: cleanUsername });
    if (existingUsername) {
      return res
        .status(409)
        .json({ error: 'That username is already taken.' });
    }

    const hashedPassword = await bcrypt.hash(String(password), 10);

    const user = await User.create({
      name: String(name).trim(),
      username: cleanUsername,
      email: isEmail ? cleanContact : undefined,
      phone: isEmail ? undefined : cleanContact,
      passwordHash: hashedPassword,
    });

    if (!process.env.JWT_SECRET) {
      return res.status(500).json({ error: 'Server JWT_SECRET is not set.' });
    }

    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '7d',
    });

    res.status(201).json({
      token,
      user: {
        id: user._id,
        name: user.name,
        username: user.username,
        email: user.email,
        phone: user.phone,
      },
    });
  } catch (err) {
    console.error('Register error:', err.message);
    res.status(500).json({ error: 'Failed to create account' });
  }
});

// POST /api/auth/login (accepts email, phone, or username)
router.post('/login', async (req, res) => {
  try {
    const { emailOrPhone, password } = req.body;
    if (!emailOrPhone || !password) {
      return res
        .status(400)
        .json({ error: 'Enter your email/username and password.' });
    }

    const raw = String(emailOrPhone).trim().toLowerCase();
    const cleanHandle = normalizeUsername(raw);

    let query;
    if (raw.includes('@')) {
      query = { email: raw };
    } else if (/^\+?\d{7,}$/.test(raw)) {
      query = { phone: raw };
    } else {
      query = { username: cleanHandle };
    }

    const user = await User.findOne(query);
    if (!user || !user.passwordHash) {
      return res.status(401).json({ error: 'Invalid credentials.' });
    }

    const isMatch = await bcrypt.compare(String(password), user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({ error: 'Invalid credentials.' });
    }

    if (!process.env.JWT_SECRET) {
      return res.status(500).json({ error: 'Server JWT_SECRET is not set.' });
    }

    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '7d',
    });

    res.json({
      token,
      user: {
        id: user._id,
        name: user.name,
        username: user.username,
        email: user.email,
        phone: user.phone,
      },
    });
  } catch (err) {
    console.error('Login error:', err.message);
    res.status(500).json({ error: 'Login failed' });
  }
});

module.exports = router;