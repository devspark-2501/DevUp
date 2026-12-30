const express = require('express');
const jwt = require('jsonwebtoken');
const mongoose = require('mongoose');
const User = require('../models/User');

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

// GET /api/users/me/notifications
router.get('/me/notifications', requireAuth, async (req, res) => {
  try {
    const me = await User.findById(req.userId).select('notifications').lean();
    const list = Array.isArray(me?.notifications)
      ? [...me.notifications].reverse()
      : [];
    res.json({ notifications: list });
  } catch (err) {
    console.error('Notifications error:', err.message);
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

// GET /api/users/me/snaps -> current user's saved snaps
router.get('/me/snaps', requireAuth, async (req, res) => {
  try {
    const me = await User.findById(req.userId).select('snaps').lean();
    const list = Array.isArray(me?.snaps) ? [...me.snaps].reverse() : [];
    res.json({ snaps: list });
  } catch (err) {
    console.error('Get snaps error:', err.message);
    res.status(500).json({ error: 'Failed to load snaps' });
  }
});

// POST /api/users/me/snaps -> save a new snap onto the current user
router.post('/me/snaps', requireAuth, async (req, res) => {
  try {
    const me = await User.findById(req.userId);
    if (!me) return res.status(404).json({ error: 'User not found' });

    const snapItem = {
      id: String(req.body.id || Date.now()),
      authorName: String(req.body.authorName || me.name || 'Developer').trim(),
      authorHandle: String(req.body.authorHandle || me.username || '').trim(),
      caption: String(req.body.caption || '').trim(),
      canvasColor: Number(req.body.canvasColor || 0xFF1A1426),
      textColor: Number(req.body.textColor || 0xFFFFFFFF),
      imageBase64: req.body.imageBase64 ? String(req.body.imageBase64) : null,
      createdAt: req.body.createdAt ? new Date(req.body.createdAt) : new Date(),
      viewers: [],
    };

    me.snaps = me.snaps || [];
    me.snaps.push(snapItem);
    await me.save();

    res.status(201).json({ snap: { ...snapItem, authorId: String(me._id) } });
  } catch (err) {
    console.error('Save snap error:', err.message);
    res.status(500).json({ error: 'Failed to save snap' });
  }
});

// GET /api/users/snaps/feed -> your snaps + following + suggested developers
router.get('/snaps/feed', requireAuth, async (req, res) => {
  try {
    const me = await User.findById(req.userId)
      .select('name username following snaps')
      .lean();
    if (!me) return res.status(404).json({ error: 'User not found' });

    const followingIds = Array.isArray(me.following)
      ? me.following.map((id) => String(id))
      : [];

    const usersWithSnaps = await User.find({
      'snaps.0': { $exists: true },
    })
      .select('name username snaps')
      .lean();

    const feed = [];

    for (const u of usersWithSnaps) {
      const uid = String(u._id);
      const isSelf = uid === String(req.userId);
      const isFollowing = followingIds.includes(uid);
      const source = isSelf
        ? 'self'
        : isFollowing
          ? 'following'
          : 'suggested';

      const snaps = Array.isArray(u.snaps) ? u.snaps : [];
      for (const s of snaps) {
        const viewers = Array.isArray(s.viewers) ? s.viewers : [];
        feed.push({
          ...s,
          authorId: uid,
          authorName: s.authorName || u.name || 'Developer',
          authorHandle: s.authorHandle || u.username || '',
          source,
          viewCount: viewers.length,
          viewers: isSelf ? viewers : [],
        });
      }
    }

    const rank = { self: 0, following: 1, suggested: 2 };
    feed.sort((a, b) => {
      const rDiff = (rank[a.source] ?? 3) - (rank[b.source] ?? 3);
      if (rDiff !== 0) return rDiff;
      return new Date(b.createdAt || 0) - new Date(a.createdAt || 0);
    });

    res.json({ snaps: feed });
  } catch (err) {
    console.error('Snaps feed error:', err.message);
    res.status(500).json({ error: 'Failed to load snaps feed' });
  }
});

// POST /api/users/snaps/:ownerId/:snapId/view -> record a viewer
router.post('/snaps/:ownerId/:snapId/view', requireAuth, async (req, res) => {
  try {
    const { ownerId, snapId } = req.params;
    const viewerId = String(req.userId);

    if (!mongoose.Types.ObjectId.isValid(ownerId)) {
      return res.status(400).json({ error: 'Invalid owner ID' });
    }
    if (String(ownerId) === viewerId) {
      return res.json({ recorded: false });
    }

    const [owner, viewer] = await Promise.all([
      User.findById(ownerId),
      User.findById(viewerId).select('name username').lean(),
    ]);

    if (!owner || !viewer) {
      return res.status(404).json({ error: 'User not found' });
    }

    const snap = (owner.snaps || []).find((s) => String(s.id) === String(snapId));
    if (!snap) {
      return res.status(404).json({ error: 'Snap not found' });
    }

    snap.viewers = snap.viewers || [];
    const alreadyViewed = snap.viewers.some((v) => String(v.userId) === viewerId);
    if (!alreadyViewed) {
      snap.viewers.push({
        userId: viewerId,
        name: viewer.name || 'Developer',
        username: viewer.username || '',
        viewedAt: new Date(),
      });
      await owner.save();
    }

    res.json({ recorded: true, viewCount: snap.viewers.length });
  } catch (err) {
    console.error('Record snap view error:', err.message);
    res.status(500).json({ error: 'Failed to record view' });
  }
});

// GET /api/users/me/snaps/:snapId/viewers -> list accounts that watched your snap
router.get('/me/snaps/:snapId/viewers', requireAuth, async (req, res) => {
  try {
    const me = await User.findById(req.userId).select('snaps').lean();
    const snap = (me?.snaps || []).find(
      (s) => String(s.id) === String(req.params.snapId)
    );
    if (!snap) return res.status(404).json({ error: 'Snap not found' });

    const viewers = Array.isArray(snap.viewers)
      ? [...snap.viewers].reverse()
      : [];
    res.json({ viewCount: viewers.length, viewers });
  } catch (err) {
    console.error('Get snap viewers error:', err.message);
    res.status(500).json({ error: 'Failed to load viewers' });
  }
});

// DELETE /api/users/me/followers/:followerId -> remove follower
router.delete('/me/followers/:followerId', requireAuth, async (req, res) => {
  try {
    const myId = String(req.userId);
    const followerId = String(req.params.followerId);

    const [me, follower] = await Promise.all([
      User.findById(myId),
      User.findById(followerId),
    ]);

    if (me) {
      me.followers = (me.followers || []).filter(
        (id) => String(id) !== followerId
      );
      await me.save();
    }
    if (follower) {
      follower.following = (follower.following || []).filter(
        (id) => String(id) !== myId
      );
      await follower.save();
    }

    res.json({ removed: true, followersCount: me ? me.followers.length : 0 });
  } catch (err) {
    console.error('Remove follower error:', err.message);
    res.status(500).json({ error: 'Failed to remove follower' });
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
      .select('name username email avatarUrl bio followers following')
      .limit(25)
      .lean();

    const formatted = users.map((u) => ({
      ...u,
      followersCount: Array.isArray(u.followers) ? u.followers.length : 0,
      followingCount: Array.isArray(u.following) ? u.following.length : 0,
    }));

    res.json({ users: formatted });
  } catch (err) {
    console.error('Search users error:', err.message);
    res.status(500).json({ error: 'Failed to search users' });
  }
});

// GET /api/users/:id/profile
router.get('/:id/profile', async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ error: 'Invalid user ID' });
    }

    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    let viewerId = null;
    if (token && process.env.JWT_SECRET) {
      try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        viewerId = String(decoded.userId || '');
      } catch {
        viewerId = null;
      }
    }

    const user = await User.findById(id)
      .select('name username email avatarUrl bio followers following')
      .populate('followers', 'name username avatarUrl')
      .populate('following', 'name username avatarUrl')
      .lean();

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    const followersList = Array.isArray(user.followers) ? user.followers : [];
    const followingList = Array.isArray(user.following) ? user.following : [];

    res.json({
      user: {
        _id: String(user._id),
        name: user.name || 'Developer',
        username: user.username || '',
        email: user.email || '',
        avatarUrl: user.avatarUrl || '',
        bio: user.bio || '',
        followersCount: followersList.length,
        followingCount: followingList.length,
        isFollowing: viewerId
          ? followersList.some((f) => String(f._id) === viewerId)
          : false,
        followers: followersList.map((f) => ({
          _id: String(f._id),
          name: f.name || 'Developer',
          username: f.username || '',
          avatarUrl: f.avatarUrl || '',
        })),
        following: followingList.map((f) => ({
          _id: String(f._id),
          name: f.name || 'Developer',
          username: f.username || '',
          avatarUrl: f.avatarUrl || '',
        })),
      },
    });
  } catch (err) {
    console.error('Get user profile error:', err.message);
    res.status(500).json({ error: 'Failed to load profile' });
  }
});

// POST /api/users/:id/follow
router.post('/:id/follow', requireAuth, async (req, res) => {
  try {
    const targetId = req.params.id;
    const currentUserId = String(req.userId);

    if (!mongoose.Types.ObjectId.isValid(targetId)) {
      return res.status(400).json({ error: 'Invalid user ID' });
    }
    if (String(targetId) === currentUserId) {
      return res.status(400).json({ error: 'Cannot follow yourself' });
    }

    const [currentUser, targetUser] = await Promise.all([
      User.findById(currentUserId),
      User.findById(targetId),
    ]);

    if (!currentUser || !targetUser) {
      return res.status(404).json({ error: 'User not found' });
    }

    const alreadyFollowing = (currentUser.following || []).some(
      (id) => String(id) === String(targetId)
    );

    if (alreadyFollowing) {
      currentUser.following = currentUser.following.filter(
        (id) => String(id) !== String(targetId)
      );
      targetUser.followers = targetUser.followers.filter(
        (id) => String(id) !== currentUserId
      );
    } else {
      currentUser.following.push(targetUser._id);
      targetUser.followers.push(currentUser._id);
      targetUser.notifications = targetUser.notifications || [];
      targetUser.notifications.push({
        type: 'follow',
        fromUserId: currentUser._id,
        message: `${currentUser.name} (@${currentUser.username}) started following you.`,
        createdAt: new Date(),
      });
    }

    await Promise.all([currentUser.save(), targetUser.save()]);

    res.json({
      isFollowing: !alreadyFollowing,
      followersCount: targetUser.followers.length,
      followingCount: targetUser.following.length,
    });
  } catch (err) {
    console.error('Toggle follow error:', err.message);
    res.status(500).json({ error: 'Failed to update follow status' });
  }
});

module.exports = router;