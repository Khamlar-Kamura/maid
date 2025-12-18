const admin = require('firebase-admin');
const serviceAccount = require('../firebase/firebase-key.json'); // project_id ต้องตรงกับ app

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
}

module.exports = admin;