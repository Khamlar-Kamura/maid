require('dotenv').config();
const path = require('path');
const fastify = require('fastify')({ logger: true });

fastify.register(require('@fastify/multipart'), {
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
  },
});

const fastifyCors = require('@fastify/cors');
const fastifyStatic = require('@fastify/static');

const sequelize = require('./config/db');
const { testConnection, syncDatabase } = require('./config/db');

const authRoutes = require('./Routes/auth/authRoutes');
const userRoutes = require('./Routes/user/user_profilesRoutes');
const addressRoutes = require('./Routes/user/address/addressRoutes');
const addressImageRoutes = require('./Routes/user/address/address-imagesRoutes');
const locationRoutes = require('./Routes/user/address/locationRoutes');


const PORT = process.env.PORT || 5001;

fastify.register(authRoutes, { prefix: '/' });
fastify.register(userRoutes, { prefix: '/user' });
fastify.register(addressRoutes, { prefix: '/user' });
fastify.register(addressImageRoutes, { prefix: '/user' });
fastify.register(locationRoutes);

const ALLOWED_ORIGINS = (process.env.CORS_ORIGINS || '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

fastify.register(fastifyCors, {
  origin: (origin, cb) => {
    if (!ALLOWED_ORIGINS.length) return cb(null, true);
    const ok = !origin || ALLOWED_ORIGINS.includes(origin);
    cb(null, ok);
  },
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  exposedHeaders: ['Content-Length'],
  credentials: true,
  maxAge: 600,
});

fastify.addHook('onRequest', async (req) => {
  console.log(`➡️ ${req.method} ${req.url}`);
});

const initializeDatabase = async () => {
  try {
    console.log('📦 Connecting DB...');
    await testConnection();
    await syncDatabase();
    console.log('✅ DB Ready');
    fastify.decorate('sequelize', sequelize);
  } catch (error) {
    console.error('❌ Database Failed:', error.message);
    process.exit(1);
  }
};

async function start() {
  try {
    await initializeDatabase();

    fastify.register(require('@fastify/static'), {
      root: path.join(process.cwd(), 'uploads'),
      prefix: '/uploads/',
    });



    fastify.get('/status', async () => ({
      status: 'Maid App API OK',
      time: new Date().toISOString(),
    }));

    fastify.setNotFoundHandler((request, reply) => {
      request.log.info(`Route ${request.method}:${request.url} not found`);
      reply.code(404).send({ message: 'Route not found' });
    });

    await fastify.listen({ port: PORT, host: '0.0.0.0' });
    console.log(`🚀 API Running → http://localhost:${PORT}`);
    console.log(fastify.printRoutes());
  } catch (err) {
    console.error('❌ Startup Error:', err);
    process.exit(1);
  }
}

process.on('SIGTERM', async () => {
  await fastify.close();
  await sequelize.close();
  process.exit(0);
});

process.on('SIGINT', async () => {
  await fastify.close();
  await sequelize.close();
  process.exit(0);
});

start();