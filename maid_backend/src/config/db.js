const { Sequelize } = require('sequelize');

const {
  DATABASE_URL,      // e.g. postgres://user:pass@localhost:5432/maid_app
  DB_HOST,           // e.g. localhost
  DB_PORT,           // e.g. 5432
  DB_NAME,           // e.g. maid_app
  DB_USER,           // e.g. postgres
  DB_PASSWORD,       // e.g. yourpassword
  NODE_ENV,          // development | production
  PGSSL,             // true|false → enable SSL for cloud Postgres
  PGSSL_REJECT_UNAUTHORIZED, // true|false
} = process.env;

const useUrl = Boolean(DATABASE_URL);

// SSL options (useful for cloud providers)
const dialectOptions =
  (PGSSL === 'true')
    ? {
        ssl: {
          require: true,
          rejectUnauthorized: PGSSL_REJECT_UNAUTHORIZED !== 'false',
        },
      }
    : {};

const sequelize = useUrl
  ? new Sequelize(DATABASE_URL, {
      dialect: 'postgres',
      logging: NODE_ENV === 'development' ? console.log : false,
      dialectOptions,
    })
  : new Sequelize(DB_NAME || 'maid_app', DB_USER || 'postgres', DB_PASSWORD || '', {
      host: DB_HOST || 'localhost',
      port: DB_PORT ? Number(DB_PORT) : 5432,
      dialect: 'postgres',
      logging: NODE_ENV === 'development' ? console.log : false,
      dialectOptions,
    });

async function testConnection() {
  console.log('🔄 Testing database connection...');
  await sequelize.authenticate();
  console.log('✅ PostgreSQL connection established successfully.');
}

async function syncDatabase() {
  try {
    // During development you can use { alter: true }.
    // In production prefer migrations.
    await sequelize.sync({ alter: true });
    console.log('✅ Database synchronized successfully.');
  } catch (err) {
    console.error('❌ Error synchronizing database:', err.message);
    throw err;
  }
}

module.exports = sequelize;
module.exports.testConnection = testConnection;
module.exports.syncDatabase = syncDatabase;