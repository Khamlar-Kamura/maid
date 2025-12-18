const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const UserAddressImage = sequelize.define(
  'UserAddressImage',
  {
    image_id: {
      type: DataTypes.UUID,
      primaryKey: true,
      defaultValue: DataTypes.UUIDV4,
    },

    address_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },

    image_url: {
      type: DataTypes.TEXT,
      allowNull: false,
    },

    uploaded_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: 'user_address_images',
    timestamps: false, // DB ใช้ uploaded_at เอง
    underscored: true,
  }
);

module.exports = UserAddressImage;