const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'secret';

/**
 * ตรวจ JWT เฉย ๆ
 * ใส่ user ลง request.user
 */
exports.requireAuth = async (request, reply) => {
  try {
    const authHeader = request.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return reply.code(401).send({ message: 'Unauthorized: no token' });
    }

    const token = authHeader.slice(7);
    const payload = jwt.verify(token, JWT_SECRET);

    if (payload.role !== 'user') {
      return reply.code(403).send({ message: 'User only' });
    } 

    // ⭐ สำคัญที่สุด
    request.user = payload; // { account_id, role }

  } catch (err) {
    console.error('[AuthError]', err.message);
    return reply.code(401).send({ message: 'Invalid token' });
  }
};

/**
 * ตรวจ JWT + role
 */
exports.requireRole = (requiredRole) => {
  return async (request, reply) => {
    try {
      const authHeader = request.headers.authorization;

      if (!authHeader || !authHeader.startsWith('Bearer ')) {
        return reply.code(401).send({ message: 'Unauthorized: no token' });
      }

      const token = authHeader.slice(7);
      const payload = jwt.verify(token, JWT_SECRET);

      if (!payload.role || payload.role !== requiredRole) {
        return reply
          .code(403)
          .send({ message: 'Forbidden: role mismatch' });
      }

      // ⭐ ต้อง set ทุกครั้ง
      request.user = payload;

    } catch (err) {
      console.error('[AuthRoleError]', err.message);
      return reply.code(401).send({ message: 'Invalid token' });
    }
  };
};