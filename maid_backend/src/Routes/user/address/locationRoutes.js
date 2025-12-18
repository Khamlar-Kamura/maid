const locationController = require('../../../controllers/user/adress/location_controller');

module.exports = async function (fastify) {

  /**
   * ======================================
   * GET /locations/provinces
   * ดึงรายชื่อแขวงทั้งหมด
   * ======================================
   */
  fastify.get(
    '/locations/provinces',
    locationController.getProvinces
  );

  /**
   * ======================================
   * GET /locations/dristics
   * query: province_id
   * ดึงเมืองตามแขวง
   * ======================================
   */
  fastify.get(
    '/locations/dristics',
    locationController.getDristics
  );

  /**
   * ======================================
   * GET /locations/villages
   * query: dristic_id
   * ดึงบ้านตามเมือง
   * ======================================
   */
  fastify.get(
    '/locations/villages',
    locationController.getVillages
  );

};