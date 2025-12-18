const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidLocation = sequelize.define(
  'MaidLocation',
  {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true,
    },

    maid_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },

    latitude: {
      type: DataTypes.DECIMAL(10, 7),
      allowNull: false,
    },

    longitude: {
      type: DataTypes.DECIMAL(10, 7),
      allowNull: false,
    },

    is_active: {
      type: DataTypes.BOOLEAN,
      defaultValue: true,
    },

    last_updated_at: {
      type: DataTypes.DATE,
      allowNull: true,
    },
  },
  {
    tableName: 'maid_locations',
    underscored: true,
    timestamps: true, // created_at, updated_at
  }
);

module.exports = MaidLocation;