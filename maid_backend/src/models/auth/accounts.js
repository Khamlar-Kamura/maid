const { DataTypes } = require('sequelize');
const bcrypt = require('bcryptjs');
const sequelize = require('../../config/db');

const Account = sequelize.define('accounts', {
  account_id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },

  email: {
    type: DataTypes.STRING(100),
    allowNull: true,
    unique: true,
    validate: { isEmail: true },
  },

  phone: {
    type: DataTypes.STRING(20),
    allowNull: true,
    unique: true,
  },

  full_name: {
    type : DataTypes.STRING,
    allowNull: true,
  },
  password_hash: {
    type: DataTypes.TEXT,
    allowNull: true, // อาจว่างเมื่อใช้ Firebase Auth
  },

  role: {
    type: DataTypes.STRING(20), // 'user' | 'maid' | 'admin'
    allowNull: false,
    defaultValue: 'user',
  },

  status: {
    type: DataTypes.STRING(20), // 'active' | 'inactive' | 'banned'
    allowNull: false,
    defaultValue: 'active',
  },

  is_verified: {
    type: DataTypes.BOOLEAN,
    allowNull: false,
    defaultValue: false,
  },

  fcm_token: {
    type: DataTypes.TEXT,
    allowNull: true,
  },

  last_login_at: {
    type: DataTypes.DATE,
    allowNull: true,
  },

  created_at: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: sequelize.literal('CURRENT_TIMESTAMP'),
  },

  updated_at: {
    type: DataTypes.DATE,
    allowNull: false,
    defaultValue: sequelize.literal('CURRENT_TIMESTAMP'),
  },
}, {
  tableName: 'accounts',
  timestamps: true,
  underscored: true,
  indexes: [
    { unique: true, fields: ['email'] },
    { unique: true, fields: ['phone'] },
  ],
});

// เมธอดเปรียบเทียบรหัสผ่าน (รองรับทั้ง hash และกรณี legacy ที่เก็บ plain)
Account.prototype.comparePassword = async function (plain) {
  if (!plain || !this.password_hash) return false;
  const hashed = this.password_hash.startsWith('$2a$') || this.password_hash.startsWith('$2b$');
  return hashed ? bcrypt.compare(plain, this.password_hash) : this.password_hash === plain;
};

module.exports = Account;