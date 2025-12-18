const admin = require('./firebase');


async function sendFCM(token, title, body, data = {}) {
  const message = {
    notification: { title, body },
    data,
    token
  };
  try {
    await admin.messaging().send(message);
    console.log('✅ FCM sent:', title, body, token);
  } catch (err) {
    console.error('❌ FCM error:', err);
  }
}

module.exports = sendFCM;