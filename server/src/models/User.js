const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    username: { type: String, required: true, unique: true, trim: true },
    email: { type: String, sparse: true, unique: true, lowercase: true, trim: true },
    phone: { type: String, sparse: true, unique: true, trim: true },
    passwordHash: { type: String },

    githubId: { type: String, sparse: true, unique: true },
    avatarUrl: { type: String, default: '' },
    bio: { type: String, default: '' },
    githubUrl: { type: String, default: '' },
    techStack: {
      type: [String],
      default: [],
      index: true,
    },
    collabStatus: {
      type: String,
      enum: ['OPEN_TO_COLLAB', 'HACKATHON_READY', 'MENTORING', 'BUSY'],
      default: 'OPEN_TO_COLLAB',
    },
    topRepos: [
      {
        name: String,
        language: String,
        stars: Number,
        url: String,
      },
    ],
    followers: [
      { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    ],
    following: [
      { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    ],
    notifications: [
      {
        type: { type: String, default: 'follow' },
        fromUserId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
        message: { type: String, default: '' },
        createdAt: { type: Date, default: Date.now },
      },
    ],
    snaps: [
      {
        id: String,
        authorName: String,
        authorHandle: String,
        caption: { type: String, default: '' },
        canvasColor: Number,
        textColor: Number,
        imageBase64: { type: String, default: null },
        createdAt: { type: Date, default: Date.now },
        viewers: [
          {
            userId: String,
            name: String,
            username: String,
            viewedAt: { type: Date, default: Date.now },
          },
        ],
      },
    ],
  },
  { timestamps: true }
);

module.exports = mongoose.model('User', userSchema);