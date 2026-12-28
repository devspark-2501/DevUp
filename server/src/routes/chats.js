const Message = require('../models/Message');
const Conversation = require('../models/Conversation');

module.exports = function registerChatHandlers(io) {
  io.on('connection', (socket) => {
    console.log('Socket connected:', socket.userId);

    socket.on('join_conversation', (conversationId) => {
      if (conversationId) {
        socket.join(String(conversationId));
      }
    });

    socket.on('mark_seen', async ({ conversationId }) => {
      if (!conversationId) return;
      try {
        await Message.updateMany(
          {
            conversationId,
            senderId: { $ne: socket.userId },
            seen: { $ne: true },
          },
          { $set: { seen: true } }
        );
        io.to(String(conversationId)).emit('messages_seen', {
          conversationId: String(conversationId),
          readerId: String(socket.userId),
        });
      } catch (err) {
        console.error('mark_seen error:', err.message);
      }
    });

    socket.on('send_message', async ({ conversationId, text }) => {
      const cleanText = String(text || '').trim();
      if (!conversationId || !cleanText) return;

      try {
        const message = await Message.create({
          conversationId,
          senderId: socket.userId,
          text: cleanText,
          seen: false,
        });

        await Conversation.findByIdAndUpdate(conversationId, {
          lastMessage: cleanText,
          updatedAt: new Date(),
        });

        io.to(String(conversationId)).emit('new_message', {
          _id: message._id,
          conversationId: String(conversationId),
          senderId: String(socket.userId),
          text: message.text,
          seen: false,
          createdAt: message.createdAt,
        });
      } catch (err) {
        console.error('send_message error:', err.message);
      }
    });

    socket.on('disconnect', () => {
      console.log('Socket disconnected:', socket.userId);
    });
  });
};