const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidWorkHour = sequelize.define(
  'MaidWorkHour',
  {
    work_hour_id: {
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

    start_time: {
      type: DataTypes.TIME,
      allowNull: false,
    },

    end_time: {
      type: DataTypes.TIME,
      allowNull: false,
    },
  },
  {
    tableName: 'maid_work_hours',
    timestamps: false, // ✅ DB ไม่มี created_at / updated_at
    underscored: true,
  }
);

module.exports = MaidWorkHour;