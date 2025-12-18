const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const UserAddress = sequelize.define(
  'UserAddress',
  {
    address_id: {
      type: DataTypes.UUID,
      primaryKey: true,
      defaultValue: DataTypes.UUIDV4,
    },

    account_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },

    label: {
      type: DataTypes.STRING(50),
      allowNull: true,
      comment: 'เช่น บ้าน, ที่ทำงาน',
    },

    address_text: {
      type: DataTypes.TEXT,
      allowNull: false,
      comment: 'ที่อยู่ละเอียด',
    },

    village: {
      type: DataTypes.STRING(100),
      allowNull: true,
    },

    city: {
      type: DataTypes.STRING(100),
      allowNull: true,
    },

    district: {
      type: DataTypes.STRING(100),
      allowNull: true,
    },

    latitude: {
      type: DataTypes.DECIMAL(10, 7),
      allowNull: true,
    },

    longitude: {
      type: DataTypes.DECIMAL(10, 7),
      allowNull: true,
    },

    created_at: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: 'user_addresses',
    timestamps: false, // ❗ DB ไม่มี updated_at
    underscored: true,
  }
);

module.exports = UserAddress;