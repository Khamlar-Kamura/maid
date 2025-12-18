const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
const sequelize = require('./config/db');
const Admin = require('./models/Admin');

async function seedAdmin() {
  try {
    await sequelize.authenticate();
    console.log('Connected to PostgreSQL');

    // ลบ admin เก่าทั้งหมด
    await Admin.destroy({ where: {} });
    console.log('Deleted existing admins');

    // สร้าง admin ใหม่ (password จะถูก hash อัตโนมัติจาก beforeCreate hook)
    const admin = await Admin.create({
      username: 'admin',
      password: 'secret123', // รหัสเดิมที่คุณต้องการ
      email: 'admin@maid.com',
      full_name: 'System Administrator',
      role: 'admin',
      is_active: true
    });

    console.log('✅ Admin created successfully:');
    console.log('  Username:', admin.username);
    console.log('  Email:', admin.email);
    console.log('  Role:', admin.role);
    console.log('  Password: secret123'); // แสดงรหัสจริงเพื่อจำ

    await sequelize.close();
    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding admin:', error);
    process.exit(1);
  }
}

seedAdmin();