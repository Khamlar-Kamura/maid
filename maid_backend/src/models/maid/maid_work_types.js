const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidWorkType = sequelize.define(
  'MaidWorkType',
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
    work_type_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },
  },
  {
    tableName: 'maid_work_types',
    timestamps: false,
    freezeTableName: true,
    indexes: [
      { fields: ['maid_id'] },
      { fields: ['work_type_id'] },
      { unique: true, fields: ['maid_id', 'work_type_id'] }, // ป้องกันซ้ำ
    ],
  }
);

module.exports = MaidWorkType;