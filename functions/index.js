const admin = require('firebase-admin');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');

admin.initializeApp();

async function notifyUsers(userIds, title, body, data, groupId) {
  const tokens = [];
  for (const uid of [...new Set(userIds)]) {
    if (!uid) continue;
    const userSnap = await admin.firestore().collection('users').doc(uid).get();
    if (!userSnap.exists) continue;
    const user = userSnap.data() || {};
    if (groupId && (user.mutedGroups || []).includes(groupId)) continue;
    for (const token of (user.fcmTokens || [])) {
      if (typeof token === 'string' && token.length > 20) tokens.push(token);
    }
  }
  if (!tokens.length) return;
  const result = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: { title, body: (body || 'رسالة جديدة').toString().slice(0, 180) },
    data,
    android: {
      priority: 'high',
      notification: { channelId: 'ghorba_messages', sound: 'default' },
    },
  });
  const invalid = [];
  result.responses.forEach((response, index) => {
    const code = response.error && response.error.code;
    if (code === 'messaging/invalid-registration-token' ||
        code === 'messaging/registration-token-not-registered') invalid.push(tokens[index]);
  });
  if (invalid.length) {
    const batch = admin.firestore().batch();
    for (const uid of [...new Set(userIds)]) {
      const ref = admin.firestore().collection('users').doc(uid);
      batch.set(ref, { fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalid) }, { merge: true });
    }
    await batch.commit();
  }
}

exports.notifyPrivateMessage = onDocumentCreated('chats/{chatId}/messages/{messageId}', async (event) => {
  const message = event.data && event.data.data();
  if (!message || !message.from) return;
  const chatSnap = await event.data.ref.parent.parent.get();
  if (!chatSnap.exists) return;
  const chat = chatSnap.data() || {};
  const recipients = (chat.members || []).filter((uid) => uid !== message.from);
  const senderSnap = await admin.firestore().collection('users').doc(message.from).get();
  const sender = (senderSnap.data() || {}).name || 'رسالة جديدة';
  await notifyUsers(
    recipients,
    sender,
    message.text || 'أرسل لك رسالة',
    { type: 'private', chatId: event.params.chatId, senderId: message.from },
  );
});

exports.notifyGroupMessage = onDocumentCreated('groups/{groupId}/messages/{messageId}', async (event) => {
  const message = event.data && event.data.data();
  if (!message || !message.from) return;
  const groupSnap = await admin.firestore().collection('groups').doc(event.params.groupId).get();
  if (!groupSnap.exists) return;
  const group = groupSnap.data() || {};
  const recipients = (group.members || []).filter((uid) => uid !== message.from);
  const senderSnap = await admin.firestore().collection('users').doc(message.from).get();
  const sender = (senderSnap.data() || {}).name || 'عضو';
  await notifyUsers(
    recipients,
    group.name || 'كروب غربة',
    sender + ': ' + (message.text || 'رسالة جديدة'),
    { type: 'group', groupId: event.params.groupId, senderId: message.from },
    event.params.groupId,
  );
});
