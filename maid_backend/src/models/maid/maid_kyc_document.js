const { DataTypes } = require('sequelize');
const sequelize = require('../../config/db');

const MaidKycDocument = sequelize.define(
  'maid_kyc_documents',
  {
    document_id: {
      type: DataTypes.UUID,
      primaryKey: true,
      defaultValue: DataTypes.UUIDV4,
    },
    maid_id: {
      type: DataTypes.UUID,
      allowNull: false,
    },
    document_type: {
      type: DataTypes.STRING(50),
      allowNull: false,
    },
    document_url: {
      type: DataTypes.TEXT,
      allowNull: false,
    },
    status: {
      type: DataTypes.STRING(20),
      defaultValue: 'pending',
    },
    uploaded_at: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: 'maid_kyc_documents',
    timestamps: false,
  }
);

module.exports = MaidKycDocument;