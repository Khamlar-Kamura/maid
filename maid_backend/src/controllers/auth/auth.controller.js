const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { Op } = require('sequelize');
const Account = require('../../models/auth/accounts');
const admin = require('../../utils/firebase');

const JWT_SECRET = process.env.JWT_SECRET || 'secret';
const ALLOWED_ROLES = new Set(['user', 'maid']);

/**
 * =====================================================
 * AUTH MIDDLEWARE
 * ตรวจ JWT + บังคับ role (ถ้าระบุ)
 * =====================================================
 */
exports.authMiddleware = (requiredRole) => async (request, reply) => {
  try {
    const auth = request.headers.authorization || '';
    const token = auth.startsWith('Bearer ') ? auth.slice(7) : null;

    if (!token) {
      return reply.code(401).send({ message: 'Unauthorized' });
    }

    const payload = jwt.verify(token, JWT_SECRET);

    if (requiredRole && payload.role !== requiredRole) {
      return reply.code(403).send({ message: 'Forbidden: role mismatch' });
    }

    // payload = { account_id, role }
    request.user = payload;
  } catch (err) {
    return reply.code(401).send({ message: 'Invalid token' });
  }
};

/**
 * =====================================================
 * REGISTER STEP 1
 * ตรวจ email / phone ซ้ำ (ยังไม่สร้างบัญชี)
 * =====================================================
 */
exports.registerStart = async (request, reply) => {
  try {
    const { email, phone, role } = request.body;

    if (!role || !ALLOWED_ROLES.has(role)) {
      return reply.code(400).send({ message: 'Invalid or missing role' });
    }

    if (!email && !phone) {
      return reply.code(400).send({ message: 'email or phone required' });
    }

    const exists = await Account.findOne({
      where: {
        [Op.or]: [
          email ? { email } : null,
          phone ? { phone } : null,
        ].filter(Boolean),
      },
    });

    if (exists) {
      return reply.code(409).send({ message: 'Account already exists' });
    }

    // ✅ ให้ client ไป verify OTP ด้วย Firebase ต่อ
    return reply.send({
      ok: true,
      next: 'otp_verification_required',
    });
  } catch (err) {
    return reply.code(500).send({ error: err.message });
  }
};

/**
 * =====================================================
 * REGISTER STEP 2
 * Verify OTP (Firebase) + Create Account
 * =====================================================
 */
exports.registerConfirm = async (request, reply) => {
  try {
    const {
      full_name,
      email,
      phone,
      password,
      role,
      idToken,
    } = request.body;

    // ===== Validate =====
    if (!full_name) {
      return reply.code(400).send({ message: 'full_name required' });
    }

    if (!role || !ALLOWED_ROLES.has(role)) {
      return reply.code(400).send({ message: 'Invalid or missing role' });
    }

    if (!password) {
      return reply.code(400).send({ message: 'password required' });
    }

    if (!idToken) {
      return reply.code(401).send({ message: 'OTP required' });
    }

    // ===== Verify Firebase OTP =====
    let decoded;
    try {
      decoded = await admin.auth().verifyIdToken(idToken, true);

      const expectedIssuer = `https://securetoken.google.com/${decoded.aud}`;
      if (decoded.iss !== expectedIssuer) {
        return reply.code(401).send({ message: 'Invalid Firebase token' });
      }
    } catch (e) {
      return reply.code(401).send({ message: 'Invalid Firebase token' });
    }

    const verifiedPhone = decoded.phone_number || phone || null;
    const verifiedEmail = decoded.email || email || null;

    if (!verifiedPhone && !verifiedEmail) {
      return reply
        .code(400)
        .send({ message: 'Verified phone or email required' });
    }

    // ===== Check duplicate =====
    const exists = await Account.findOne({
      where: {
        [Op.or]: [
          verifiedEmail ? { email: verifiedEmail } : null,
          verifiedPhone ? { phone: verifiedPhone } : null,
        ].filter(Boolean),
      },
    });

    if (exists) {
      return reply.code(409).send({ message: 'Account already exists' });
    }

    // ===== Create Account =====
    const password_hash = await bcrypt.hash(password, 10);

    const account = await Account.create({
      email: verifiedEmail,
      phone: verifiedPhone,
      full_name,
      password_hash,
      role,
      status: 'active',
      is_verified: true,
    });

    // ===== Issue JWT =====
    const token = jwt.sign(
      {
        account_id: account.account_id,
        role: account.role,
      },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    return reply.send({
      message: 'Register success',
      account_id: account.account_id,
      role: account.role,
      full_name: account.full_name,
      token,
    });
  } catch (err) {
    return reply.code(500).send({ error: err.message });
  }
};

/**
 * =====================================================
 * LOGIN
 * =====================================================
 */
exports.login = async (request, reply) => {
  try {
    const { identifier, password } = request.body;

    if (!identifier || !password) {
      return reply
        .code(400)
        .send({ message: 'identifier and password required' });
    }

    const account = await Account.findOne({
      where: {
        [Op.or]: [
          { email: identifier },
          { phone: identifier },
        ],
      },
    });

    if (!account) {
      return reply.code(404).send({ message: 'Account not found' });
    }

    const ok = await account.comparePassword(password);
    if (!ok) {
      return reply.code(401).send({ message: 'Wrong password' });
    }

    const token = jwt.sign(
      {
        account_id: account.account_id,
        role: account.role,
      },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    account.last_login_at = new Date();
    await account.save();

    return reply.send({
      token,
      role: account.role,
      account_id: account.account_id,
      full_name: account.full_name,
    });
  } catch (err) {
    return reply.code(500).send({ error: err.message });
  }
};

/**
 * =====================================================
 * VERIFY OTP (OPTIONAL / DEBUG)
 * =====================================================
 */
exports.verifyOtp = async (request, reply) => {
  try {
    const { idToken } = request.body;
    if (!idToken) {
      return reply.code(400).send({ message: 'Missing Firebase token' });
    }

    const decoded = await admin.auth().verifyIdToken(idToken, true);

    return reply.send({
      success: true,
      phone: decoded.phone_number || null,
      email: decoded.email || null,
    });
  } catch (err) {
    return reply.code(401).send({ message: 'Invalid Firebase token' });
  }
};