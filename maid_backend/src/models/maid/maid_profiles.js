const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidProfile = sequelize.define(
  'MaidProfile',
  {
    account_id: {
      type: DataTypes.UUID,
      primaryKey: true,
      allowNull: false,
    },

    bio: {
      type: DataTypes.TEXT,
      allowNull: true,
    },

    kyc_status: {
      type: DataTypes.STRING,
      allowNull: false,
      defaultValue: 'pending',
    },

    rating_avg: {
      type: DataTypes.DECIMAL(3, 2),
      allowNull: false,
      defaultValue: 0.0,
    },

    is_available: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: false,
    },

    last_latitude: {
      type: DataTypes.DECIMAL(10, 6),
      allowNull: true,
    },

    last_longitude: {
      type: DataTypes.DECIMAL(10, 6),
      allowNull: true,
    },

    location_updated_at: {
      type: DataTypes.DATE,
      allowNull: true,
    },
  },
  {
    tableName: 'maid_profiles',
    underscored: true,
    timestamps: true, // created_at, updated_at
  }
);

module.exports = MaidProfile;