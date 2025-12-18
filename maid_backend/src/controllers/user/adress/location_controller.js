const {
  Province,
  Dristic,
  Village,
} = require('../../../models');

/**
 * GET /locations/provinces
 */
exports.getProvinces = async (request, reply) => {
  try {
    const provinces = await Province.findAll({
      attributes: ['pr_id', 'pr_name', 'pr_name_en'],
      order: [['pr_name', 'ASC']],
    });

    reply.send({ provinces });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Failed to load provinces' });
  }
};

/**
 * GET /locations/dristics?province_id=1
 */
exports.getDristics = async (request, reply) => {
  try {
    const { province_id } = request.query;

    if (!province_id) {
      return reply.code(400).send({
        message: 'province_id is required',
      });
    }

    const dristics = await Dristic.findAll({
      where: { pr_id: province_id },
      attributes: ['dr_id', 'dr_name', 'dr_name_en', 'pr_id'],
      order: [['dr_name', 'ASC']],
    });

    reply.send({ dristics });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Failed to load dristics' });
  }
};

/**
 * GET /locations/villages?dristic_id=101
 */
exports.getVillages = async (request, reply) => {
  try {
    const { dristic_id } = request.query;

    if (!dristic_id) {
      return reply.code(400).send({
        message: 'dristic_id is required',
      });
    }

    const villages = await Village.findAll({
      where: { dr_id: dristic_id },
      attributes: ['vill_id', 'vill_name', 'vill_name_en', 'dr_id'],
      order: [['vill_name', 'ASC']],
    });

    reply.send({ villages });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Failed to load villages' });
  }
};