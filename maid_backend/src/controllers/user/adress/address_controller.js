const fs = require('fs');
const path = require('path');
const pump = require('pump');

const {
  UserAddress,
  UserAddressImage,
  Province,
  Dristic,
  Village,
} = require('../../../models');

function getAccountId(request, reply) {
  if (!request.user || !request.user.account_id) {
    reply.code(401).send({ message: 'Unauthorized' });
    return null;
  }
  return request.user.account_id;
}

/**
 * GET /user/addresses
 * ดึงที่อยู่ + จังหวัด/เมือง/บ้าน
 */
exports.getAddresses = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const addresses = await UserAddress.findAll({
    where: { account_id: accountId },
    order: [['created_at', 'DESC']],
    include: [
      {
        model: UserAddressImage,
        as: 'images',
        attributes: ['image_id', 'image_url'],
      },
      {
        model: Province,
        as: 'province_ref',
        attributes: ['pr_id', 'pr_name'],
      },
      {
        model: Dristic,
        as: 'dristic_ref',
        attributes: ['dr_id', 'dr_name'],
      },
      {
        model: Village,
        as: 'village_ref',
        attributes: ['vill_id', 'vill_name'],
      },
    ],
  });

  reply.send({ addresses });
};

/**
 * POST /user/addresses
 * รับ province_id / dristic_id / village_id จาก frontend
 */
exports.createAddress = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const {
    label,
    province_id,
    dristic_id,
    village_id,
    address_text,
    latitude,
    longitude,
  } = request.body;

  const address = await UserAddress.create({
    account_id: accountId,
    label,
    province_id,
    dristic_id,
    village_id,
    address_text,
    latitude,
    longitude,
  });

  reply.code(201).send(address);
};

/**
 * PUT /user/addresses/:id
 */
exports.updateAddress = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const { id } = request.params;

  const [updated] = await UserAddress.update(
    request.body,
    { where: { address_id: id, account_id: accountId } }
  );

  if (!updated) {
    return reply.code(404).send({ message: 'Address not found' });
  }

  reply.send({ message: 'Address updated' });
};

/**
 * DELETE /user/addresses/:id
 */
exports.deleteAddress = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const { id } = request.params;

  await UserAddressImage.destroy({ where: { address_id: id } });
  await UserAddress.destroy({
    where: { address_id: id, account_id: accountId },
  });

  reply.send({ message: 'Address deleted' });
};

/**
 * POST /user/addresses/:id/images
 */
exports.addAddressImage = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const { id: addressId } = request.params;

  const address = await UserAddress.findOne({
    where: { address_id: addressId, account_id: accountId },
  });

  if (!address) {
    return reply.code(404).send({ message: 'Address not found' });
  }

  const file = await request.file();
  if (!file) {
    return reply.code(400).send({ message: 'File required' });
  }

  const uploadDir = path.join(process.cwd(), 'uploads/addresses');
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }

  const ext = path.extname(file.filename);
  const filename = `addr_${addressId}_${Date.now()}${ext}`;
  const filepath = path.join(uploadDir, filename);

  await pump(file.file, fs.createWriteStream(filepath));

  const baseUrl =
    process.env.BASE_URL ||
    `${request.protocol}://${request.headers.host}`;

  const image = await UserAddressImage.create({
    address_id: addressId,
    image_url: `${baseUrl}/uploads/addresses/${filename}`,
  });

  reply.code(201).send(image);
};

/**
 * DELETE /user/address-images/:imageId
 */
exports.deleteAddressImage = async (request, reply) => {
  const accountId = getAccountId(request, reply);
  if (!accountId) return;

  const { imageId } = request.params;

  const image = await UserAddressImage.findOne({
    where: { image_id: imageId },
    include: [{
      model: UserAddress,
      where: { account_id: accountId },
    }],
  });

  if (!image) {
    return reply.code(404).send({ message: 'Image not found' });
  }

  await image.destroy();
  reply.send({ message: 'Image deleted' });
};