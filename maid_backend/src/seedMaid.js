const mongoose = require('mongoose');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') }); // แก้ path ให้ชี้ไปที่ .env
const Maid = require('./models/Maid');

async function seedMaid() {
  try {
    console.log('MONGODB_URI:', process.env.MONGODB_URI); // เพิ่มบรรทัดนี้เพื่อ debug
    
    if (!process.env.MONGODB_URI) {
      throw new Error('MONGODB_URI is not defined in .env file');
    }

    await mongoose.connect(process.env.MONGODB_URI);
    console.log('Connected to MongoDB');

    // ลบข้อมูลเก่า
    await Maid.deleteMany({});

    // สร้างข้อมูลแม่บ้านตัวอย่าง
    const sampleMaid = new Maid({
      maid_id: 'MAID001',
      full_name: 'สมใจ ทำความสะอาด',
      phone_number: '020000001',
      email: 'somjai@example.com',
      address: 'เวียงจันทน์, ลาว',
      gender: 'หญิง',
      age: 35,
      skills: ['ทำความสะอาดบ้าน', 'ซักรีด', 'ทำอาหาร'],
      experience_years: 5,
      status: 'ว่าง'
    });

    await sampleMaid.save();
    console.log('Sample maid created:', sampleMaid.maid_id);

    await mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('Error seeding maid:', error);
    process.exit(1);
  }
}

seedMaid();