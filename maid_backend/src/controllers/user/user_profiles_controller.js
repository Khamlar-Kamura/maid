
const fs = require('fs');
const path = require('path');
const pump = require('pump');

const {
  Account,
  UserProfile,
  UserAddress,
  UserAddressImage,
} = require('../../models');

/**
 * helper: ดึง account_id อย่างปลอดภัย
 */
function getAccountId(request, reply) {
  if (!request.user || !request.user.account_id) {
    reply.code(401).send({ message: 'Unauthorized' });
    return null;
  }
  return request.user.account_id;
}

/**
 * =========================
 * helper: calculate age
 * =========================
 */
function calculateAge(dateOfBirth) {
  if (!dateOfBirth) return null;
  const dob = new Date(dateOfBirth);
  const diff = Date.now() - dob.getTime();
  const ageDate = new Date(diff);
  return Math.abs(ageDate.getUTCFullYear() - 1970);
}

/**
 * =====================================================
 * GET /user/profile
 * =====================================================
 */
exports.getProfile = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const account = await Account.findOne({
      where: { account_id: accountId },
      attributes: ['full_name', 'email', 'phone'],
    });

    const profile = await UserProfile.findOne({
      where: { account_id: accountId },
      attributes: ['date_of_birth', 'avatar_url'],
    });

    const dateOfBirth = profile?.date_of_birth ?? null;

    reply.send({
      profile: {
        full_name: account?.full_name ?? null,
        email: account?.email ?? null,
        phone: account?.phone ?? null,
        avatar_url: profile?.avatar_url ?? null,
        date_of_birth: dateOfBirth,
        age: calculateAge(dateOfBirth),
      },
    });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Failed to load profile' });
  }
};

/**
 * =====================================================
 * PUT /user/profile
 * =====================================================
 */
exports.updateProfile = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const { full_name, date_of_birth, avatar_url } = request.body;

    // update accounts
    if (full_name !== undefined) {
      await Account.update(
        { full_name },
        { where: { account_id: accountId } }
      );
    }

    // update / create user_profiles
    const profilePayload = {};
    if (date_of_birth !== undefined) profilePayload.date_of_birth = date_of_birth;
    if (avatar_url !== undefined) profilePayload.avatar_url = avatar_url;

    if (Object.keys(profilePayload).length > 0) {
      const [_, created] = await UserProfile.findOrCreate({
        where: { account_id: accountId },
        defaults: profilePayload,
      });

      if (!created) {
        await UserProfile.update(profilePayload, {
          where: { account_id: accountId },
        });
      }
    }

    reply.send({ message: 'Profile updated successfully' });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Update profile failed' });
  }
};

/**
 * =====================================================
 * POST /user/profile/avatar
 * =====================================================
 */
exports.uploadAvatar = async (request, reply) => {
  try {
    const accountId = request.user.account_id;

    const data = await request.file();
    if (!data) {
      return reply.code(400).send({ message: 'No file uploaded' });
    }

    const ext = path.extname(data.filename);
    const filename = `avatar_${accountId}_${Date.now()}${ext}`;

    const uploadDir = path.join(process.cwd(), 'uploads/avatars');
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }

    const filepath = path.join(uploadDir, filename);
    await pump(data.file, fs.createWriteStream(filepath));

    // ✅ FIX ตรงนี้ (สำคัญมาก)
    const baseUrl =
      process.env.BASE_URL ||
      `${request.protocol}://${request.headers.host}`;

    const avatarUrl = `${baseUrl}/uploads/avatars/${filename}`;

    await UserProfile.upsert({
      account_id: accountId,
      avatar_url: avatarUrl,
    });

    reply.send({
      avatar_url: avatarUrl,
    });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Upload avatar failed' });
  }
};
/**
 * =====================================================
 * POST /user/addresses
 * =====================================================
 */
exports.createAddress = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const address = await UserAddress.create({
      ...request.body,
      account_id: accountId,
    });

    reply.code(201).send(address);
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Create address failed' });
  }
};

/**
 * =====================================================
 * PUT /user/addresses/:id
 * =====================================================
 */
exports.updateAddress = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const { id } = request.params;

    const [updated] = await UserAddress.update(request.body, {
      where: { address_id: id, account_id: accountId },
    });

    if (!updated) {
      return reply.code(404).send({ message: 'Address not found' });
    }

    reply.send({ message: 'Address updated' });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Update address failed' });
  }
};

/**
 * =====================================================
 * DELETE /user/addresses/:id
 * =====================================================
 */
exports.deleteAddress = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const { id } = request.params;

    const deleted = await UserAddress.destroy({
      where: { address_id: id, account_id: accountId },
    });

    if (!deleted) {
      return reply.code(404).send({ message: 'Address not found' });
    }

    reply.send({ message: 'Address deleted' });
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Delete address failed' });
  }
};

/**
 * =====================================================
 * DELETE /user/address-images/:imageId
 * =====================================================
 */
// ...existing code...

/**
 * =====================================================
 * POST /user/addresses/:id/images
 * =====================================================
 */
exports.addAddressImage = async (request, reply) => {
  try {
    const accountId = getAccountId(request, reply);
    if (!accountId) return;

    const { id } = request.params;            // address_id
    const { image_url } = request.body || {};

    if (!image_url || typeof image_url !== 'string') {
      return reply.code(400).send({ message: 'image_url is required' });
    }

    // ยืนยันว่า address นี้เป็นของผู้ใช้คนนี้
    const address = await UserAddress.findOne({
      where: { address_id: id, account_id: accountId },
    });
    if (!address) {
      return reply.code(404).send({ message: 'Address not found' });
    }

    const image = await UserAddressImage.create({
      address_id: id,
      image_url,
    });

    return reply.code(201).send(image);
  } catch (err) {
    console.error(err);
    return reply.code(500).send({ message: 'Add image failed' });
  }
};

// ...existing code...
exports.deleteAddressImage = async (request, reply) => {
  try {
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
  } catch (err) {
    console.error(err);
    reply.code(500).send({ message: 'Delete image failed' });
  }
};

// ...existing code...
