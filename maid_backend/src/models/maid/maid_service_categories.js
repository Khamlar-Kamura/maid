const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidServiceCategory = sequelize.define('maid_service_categories', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },

  maid_id: {
    type: DataTypes.UUID,
    allowNull: false
  },

  category_id: {   // 🔴 ชื่อนี้ต้องตรงกับ DB
    type: DataTypes.UUID,
    allowNull: false
  }

}, {
  timestamps: true,
  underscored: true,
  indexes: [
    {
      unique: true,
      fields: ['maid_id', 'category_id']
    }
  ]
});

module.exports = MaidServiceCategory;