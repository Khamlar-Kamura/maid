const addressController = require('../../../controllers/user/adress/address_controller');
const { authMiddleware } = require('../../../controllers/auth/auth.controller');

module.exports = async function (fastify) {

  fastify.post(
    '/addresses/:id/images',
    { preHandler: authMiddleware('user') },
    addressController.addAddressImage
  );

  /**
   * =====================================================
   * DELETE /user/address-images/:imageId
   * ลบรูปที่อยู่
   * =====================================================
   */
  fastify.delete(
    '/address-images/:imageId',
    { preHandler: authMiddleware('user') },
    addressController.deleteAddressImage
  );
};