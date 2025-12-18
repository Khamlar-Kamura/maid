'use strict';
module.exports = {
  async up(queryInterface) {
    await queryInterface.sequelize.transaction(async (t) => {
      // เพิ่ม index (ถ้าไม่มี)
      await queryInterface.addIndex('users', ['maid_id'], {
        name: 'users_maid_id_idx',
        unique: false
      }, { transaction: t }).catch(()=>{});
      // ลบ constraint เดิมถ้ามี (กันซ้ำ)
      await queryInterface.sequelize.query(`
        DO $$BEGIN
          IF EXISTS (
            SELECT 1 FROM information_schema.table_constraints
            WHERE constraint_name='users_maid_id_fk'
              AND table_name='users'
          ) THEN
            ALTER TABLE users DROP CONSTRAINT users_maid_id_fk;
          END IF;
        END$$;
      `, { transaction: t });
      // สร้าง FK ใหม่ (ปรับ targetKey ตามคอลัมน์ใน maids ที่เป็น maid_id)
      await queryInterface.sequelize.query(`
        ALTER TABLE users
        ADD CONSTRAINT users_maid_id_fk
        FOREIGN KEY (maid_id) REFERENCES maids(maid_id)
        ON UPDATE CASCADE ON DELETE SET NULL;
      `, { transaction: t });
      // ตั้ง role='maid' ถ้ายังเป็น user
      await queryInterface.sequelize.query(`
        UPDATE users SET role='maid'
        WHERE maid_id IS NOT NULL AND role <> 'maid';
      `, { transaction: t });
    });
  },
  async down(queryInterface) {
    await queryInterface.sequelize.transaction(async (t) => {
      await queryInterface.sequelize.query(`
        ALTER TABLE users DROP CONSTRAINT IF EXISTS users_maid_id_fk;
      `, { transaction: t });
      // ไม่ revert role (ปล่อยไว้)
    });
  }
};