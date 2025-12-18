const authController = require('../../controllers/auth/auth.controller');

module.exports = async function (fastify) {
  // Step 1: ตรวจข้อมูลสมัคร เบื้องต้น (ยังไม่สร้างบัญชี)
  fastify.post('/auth/register-start', authController.registerStart);

  // Step 2: ยืนยัน OTP แล้วค่อยสร้างบัญชี
  fastify.post('/auth/register-confirm', authController.registerConfirm);

  // สำหรับ debug ตรวจ OTP token โดยตรง
  fastify.post('/auth/verify-otp', authController.verifyOtp);

  // Login
  fastify.post('/auth/login', authController.login);
};