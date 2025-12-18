const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const Province = sequelize.define(
  'Province',
  {
    pr_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
    },
    pr_name: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
    pr_name_en: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
  },
  {
    tableName: 'province',
    timestamps: false,
  }
);

module.exports = Province; // ✅ สำคัญมาก