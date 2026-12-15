const Message = require('../models/Message');
const Conversation = require('../models/Conversation');

module.exports = function registerChatHandlers(io) {
  io.on('connection', (socket) => {
    const myId = socket.userId;

    // Personal room so messages hit all active devices for this user
    socket.join(myId);
    socket.broadcast.emit('user_online', { userId: myId });

    // 1-to-1 message (TEXT, CODE, AUDIO, VIDEO)
    socket.on('send_message', async (payload, ack) => {
      try {
        const { recipientId, type, content, codeMetadata, mediaUrl } = payload || {};
        if (!recipientId) {
          if (ack) ack({ status: 'error', error: 'recipientId is required' });
          return;
        }

        let convo = await Conversation.findOne({
          participants: { $all: [myId, recipientId] },
        });

        if (!convo) {
          convo = await Conversation.create({
            participants: [myId, recipientId],
          });
        }

        const message = await Message.create({
          conversationId: convo._id,
          senderId: myId,
          recipientId,
          type: type || 'TEXT',
          content: content || '',
          codeMetadata: codeMetadata || undefined,
          mediaUrl: mediaUrl || null,
          status: 'SENT',
        });

        convo.lastMessage = message._id;
        await convo.save();

        io.to(recipientId).emit('receive_message', message);

        if (ack) {
          ack({ status: 'ok', message });
        }
      } catch (err) {
        console.error('send_message error:', err.message);
        if (ack) ack({ status: 'error', error: 'Failed to send message' });
      }
    });

    // Mark a message as READ and notify sender
    socket.on('mark_read', async ({ messageId, senderId }) => {
      try {
        if (!messageId) return;
        const updated = await Message.findByIdAndUpdate(
          messageId,
          { status: 'READ' },
          { new: true }
        );
        if (updated && senderId) {
          io.to(senderId).emit('message_read', {
            messageId: updated._id,
            conversationId: updated.conversationId,
          });
        }
      } catch (err) {
        console.error('mark_read error:', err.message);
      }
    });

    // Typing indicator
    socket.on('typing', ({ recipientId, isTyping }) => {
      if (!recipientId) return;
      io.to(recipientId).emit('user_typing', {
        senderId: myId,
        isTyping: Boolean(isTyping),
      });
    });

    socket.on('disconnect', () => {
      socket.broadcast.emit('user_offline', { userId: myId });
    });
  });
};