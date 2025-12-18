const sequelize = require('../config/db');

// ================= AUTH =================
const Account = require('./auth/accounts');

// ================= USER =================
const UserProfile = require('./user/user_profiles');
const UserAddress = require('./user/user_addresses');
const UserAddressImage = require('./user/user_address_image');

// ================= LOCATION =================
const Province = require('./location/province');
const Dristic = require('./location/dristic');
const Village = require('./location/village');

// ================= MAID =================
const MaidProfile = require('./maid/maid_profiles');
const MaidLocation = require('./maid/maid_locations');
const MaidKycDocument = require('./maid/maid_kyc_document');
const MaidWorkDay = require('./maid/maid_work_days');
const MaidWorkHour = require('./maid/maid_work_hours');
const MaidWorkType = require('./maid/maid_work_types');
const MaidServiceCategory = require('./maid/maid_service_categories');

// ================= RELATIONS =================

// ---- Account ↔️ Profiles ----
Account.hasOne(UserProfile, {
  foreignKey: 'account_id',
  as: 'user_profile',
});
UserProfile.belongsTo(Account, {
  foreignKey: 'account_id',
});

Account.hasOne(MaidProfile, {
  foreignKey: 'account_id',
  as: 'maid_profile',
});
MaidProfile.belongsTo(Account, {
  foreignKey: 'account_id',
});

// ---- User ----
Account.hasMany(UserAddress, {
  foreignKey: 'account_id',
  as: 'addresses',
});
UserAddress.belongsTo(Account, {
  foreignKey: 'account_id',
});

UserAddress.hasMany(UserAddressImage, {
  foreignKey: 'address_id',
  as: 'images',
});
UserAddressImage.belongsTo(UserAddress, {
  foreignKey: 'address_id',
});

// ---- Maid ----
MaidProfile.hasMany(MaidLocation, {
  foreignKey: 'maid_id',
  as: 'locations',
});
MaidLocation.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});

MaidProfile.hasMany(MaidKycDocument, {
  foreignKey: 'maid_id',
  as: 'kyc_documents',
});
MaidKycDocument.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});

MaidProfile.hasMany(MaidWorkDay, {
  foreignKey: 'maid_id',
  as: 'work_days',
});
MaidWorkDay.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});

MaidProfile.hasMany(MaidWorkHour, {
  foreignKey: 'maid_id',
  as: 'work_hours',
});
MaidWorkHour.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});

MaidProfile.hasMany(MaidWorkType, {
  foreignKey: 'maid_id',
  as: 'work_types',
});
MaidWorkType.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});

MaidProfile.hasMany(MaidServiceCategory, {
  foreignKey: 'maid_id',
  as: 'service_categories',
});
MaidServiceCategory.belongsTo(MaidProfile, {
  foreignKey: 'maid_id',
});


// ================= LOCATION RELATIONS =================

// Province -> Dristic
Province.hasMany(Dristic, {
  foreignKey: 'pr_id',
  as: 'dristics',   // ✅ ตัวเล็ก สม่ำเสมอ
});
Dristic.belongsTo(Province, {
  foreignKey: 'pr_id',
  as: 'province',
});

// Dristic -> Village
Dristic.hasMany(Village, {
  foreignKey: 'dr_id',
  as: 'villages',
});
Village.belongsTo(Dristic, {
  foreignKey: 'dr_id',
  as: 'dristic',
});

// ================= USER ADDRESS ↔️ LOCATION =================
UserAddress.belongsTo(Province, {
  foreignKey: 'province_id',
  as: 'province_ref',
});

UserAddress.belongsTo(Dristic, {
  foreignKey: 'dristic_id',
  as: 'dristic_ref',
});

UserAddress.belongsTo(Village, {
  foreignKey: 'village_id',
  as: 'village_ref',
});

// ================= EXPORT =================
module.exports = {
  sequelize,

  Account,
  UserProfile,
  UserAddress,
  UserAddressImage,

  MaidProfile,
  MaidLocation,
  MaidKycDocument,
  MaidWorkDay,
  MaidWorkHour,
  MaidWorkType,
  MaidServiceCategory,

  Province,
  Dristic,
  Village,
};