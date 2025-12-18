const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidWorkDay = sequelize.define(
  'MaidWorkDay',
  {
    id: {
      type: DataTypes.UUID,
      primaryKey: true,
      defaultValue: DataTypes.UUIDV4,
    },

    account_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },

    day_of_week: {
      type: DataTypes.INTEGER,
      allowNull: false,
      comment: '0=Sun, 1=Mon, ... 6=Sat',
    },

    is_working: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: false,
    },
  },
  {
    tableName: 'maid_work_days',
    timestamps: false, // ❗ DB ไม่มี created_at / updated_at
    underscored: true,
  }
);

module.exports = MaidWorkDay; 