const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const Dristic = sequelize.define(
  'Dristic',
  {
    dr_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      allowNull: false,
    },
    dr_name: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
    dr_name_en: {
      type: DataTypes.STRING(200),
      allowNull: false,
    },
    pr_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
  },
  {
    tableName: 'dristric', // ❗ ต้องตรงกับชื่อ table จริงใน DB
    timestamps: false,
  }
);

module.exports = Dristic; // ✅ แค่นี้พอ