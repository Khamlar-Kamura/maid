const addressController = require('../../../controllers/user/adress/address_controller');
const { authMiddleware } = require('../../../controllers/auth/auth.controller');

module.exports = async function (fastify) {
  /**
   * =====================================================
   * GET /user/addresses
   * ดึงที่อยู่ทั้งหมดของผู้ใช้
   * =====================================================
   */
  fastify.get(
    '/addresses',
    { preHandler: authMiddleware('user') },
    addressController.getAddresses
  );

  /**
   * =====================================================
   * POST /user/addresses
   * เพิ่มที่อยู่ใหม่
   * =====================================================
   */
  fastify.post(
    '/addresses',
    { preHandler: authMiddleware('user') },
    addressController.createAddress
  );

  /**
   * =====================================================
   * PUT /user/addresses/:id
   * แก้ไขที่อยู่
   * =====================================================
   */
  fastify.put(
    '/addresses/:id',
    { preHandler: authMiddleware('user') },
    addressController.updateAddress
  );

  /**
   * =====================================================
   * DELETE /user/addresses/:id
   * ลบที่อยู่
   * =====================================================
   */
  fastify.delete(
    '/addresses/:id',
    { preHandler: authMiddleware('user') },
    addressController.deleteAddress
  );

  /**
   * =====================================================
   * POST /user/addresses/:id/images
   * เพิ่มรูปให้ที่อยู่
   * =====================================================
   */
 
};