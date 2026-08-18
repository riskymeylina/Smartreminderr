const express = require('express');
const cors = require('cors');
const os = require('os');
const fs = require('fs');
const path = require('path');
const { initializeDatabase, getSequelize } = require('./config/db');
const models = require('./models');
const seedDatabase = require('./config/seed');
require('dotenv').config({ path: path.join(__dirname, '../.env') });

const authRoutes = require('./routes/authRoutes');
const bookRoutes = require('./routes/bookRoutes');
const reminderRoutes = require('./routes/reminderRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const geofenceRoutes = require('./routes/geofenceRoutes');
const smartReminderRoutes = require('./routes/smartReminderRoutes');
const peminjamanRoutes = require('./routes/peminjamanRoutes');

const app = express();
const PORT = process.env.PORT || 3000;
const USE_TUNNEL = process.env.USE_TUNNEL === 'true';

// Allow all origins for physical device demo
app.use(cors({ origin: '*' }));
app.use(express.json());

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/books', bookRoutes);
app.use('/api/reminders', reminderRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/geofence', geofenceRoutes);
app.use('/api/smart-reminder', smartReminderRoutes);
app.use('/api/peminjaman', peminjamanRoutes);

app.get('/', (req, res) => {
  res.json({ message: 'Welcome to SmartReminder API Server!' });
});

// Helper: get local network IP
function getLocalIp() {
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  return 'localhost';
}

// Helper: save tunnel URL to file so Flutter can read it
function saveTunnelUrl(url) {
  const envPath = path.join(__dirname, '../.env');
  let envContent = fs.readFileSync(envPath, 'utf-8');
  if (envContent.includes('TUNNEL_URL=')) {
    envContent = envContent.replace(/TUNNEL_URL=.*/g, `TUNNEL_URL=${url}`);
  } else {
    envContent += `\nTUNNEL_URL=${url}`;
  }
  fs.writeFileSync(envPath, envContent);

  // Also write to a simple url.txt for easy copy-paste
  fs.writeFileSync(path.join(__dirname, '../tunnel_url.txt'), url);
  console.log(`\n📄 Tunnel URL saved to: backend/tunnel_url.txt`);
}

async function startServer() {
  // 1. Initialize database and ensure it exists
  await initializeDatabase();
  const sequelize = getSequelize();

  // 2. Sync database models
  await sequelize.sync({ alter: true });
  console.log('Database synchronized successfully.');

  // 3. Seed data if needed
  await seedDatabase();

  const localIp = getLocalIp();

  // 4. Start listening on ALL interfaces (0.0.0.0) so physical devices on same WiFi can connect
  app.listen(PORT, '0.0.0.0', async () => {
    console.log('\n========================================');
    console.log('   🚀  SmartReminder API Server');
    console.log('========================================');
    console.log(`\n✅ Server running on port ${PORT}`);
    console.log(`\n📱 Untuk HP di JARINGAN YANG SAMA (WiFi):`);
    console.log(`   http://${localIp}:${PORT}/api`);
    console.log(`\n🖥️  Untuk Emulator Android:`);
    console.log(`   http://10.0.2.2:${PORT}/api`);
    console.log(`\n🌐 Untuk Browser / iOS Simulator:`);
    console.log(`   http://localhost:${PORT}/api`);

    if (USE_TUNNEL) {
      console.log('\n🔄 Memulai tunnel internet...');
      try {
        const localtunnel = require('localtunnel');
        const tunnel = await localtunnel({ port: PORT, subdomain: 'smartreminder-demo' });

        const tunnelUrl = tunnel.url;
        console.log('\n========================================');
        console.log('🌍 TUNNEL AKTIF - Bisa diakses dari MANA SAJA:');
        console.log(`   ${tunnelUrl}/api`);
        console.log('========================================');
        console.log('\n⚠️  PENTING: Update BASE_URL di Flutter ke:');
        console.log(`   ${tunnelUrl}/api`);
        console.log('\n💡 URL tunnel sudah disimpan ke: backend/tunnel_url.txt');

        saveTunnelUrl(tunnelUrl);

        tunnel.on('close', () => {
          console.log('\n⚠️  Tunnel ditutup. Jalankan ulang server jika perlu.');
        });

        tunnel.on('error', (err) => {
          console.error('Tunnel error:', err);
        });
      } catch (err) {
        console.error('\n❌ Gagal membuat tunnel:', err.message);
        console.log('💡 Coba install: npm install localtunnel --save-dev');
      }
    } else {
      console.log('\n💡 Untuk HP di jaringan BERBEDA (internet), jalankan:');
      console.log('   USE_TUNNEL=true npm run dev');
      console.log('   atau set USE_TUNNEL=true di file .env\n');
    }

    console.log('========================================\n');
  });
}

startServer().catch((error) => {
  console.error('Failed to start server:', error);
});
