const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const Village = sequelize.define(
  'Village',
  {
    vill_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      allowNull: false,
    },
    vill_name: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
    vill_name_en: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
    dr_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
  },
  {
    tableName: 'village',
    timestamps: false,
  }
);

module.exports = Village; // ✅ ถูกต้อง