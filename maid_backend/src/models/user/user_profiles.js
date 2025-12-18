const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const UserProfile = sequelize.define(
  'UserProfile',
  {
    account_id: {
      type: DataTypes.UUID,
      primaryKey: true,
      allowNull: false,
    },

    date_of_birth: {
      type: DataTypes.DATEONLY,
      allowNull: true,
    },

    avatar_url: {
      type: DataTypes.TEXT,
      allowNull: true,
    },

    created_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW,
    },

    updated_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: 'user_profiles',
    timestamps: true,          // ✅ มี created_at / updated_at
    createdAt: 'created_at',
    updatedAt: 'updated_at',
    underscored: true,
  }
);

module.exports = UserProfile;