const controller = require('../../controllers/user/user_profiles_controller');
const { authMiddleware } = require('../../controllers/auth/auth.controller');

module.exports = async function (fastify) {
  fastify.get(
    '/profile',
    { preHandler: authMiddleware('user') },
    controller.getProfile
  );
  fastify.post(
    '/profile/avatar',
    { preHandler: authMiddleware('user') },
    controller.uploadAvatar
  );

  fastify.put(
    '/profile',
    { preHandler: authMiddleware('user') },
    controller.updateProfile
  );

  
};