const express = require('express');
const cors = require('cors');
const { initializeDatabase, getSequelize } = require('./config/db');
const models = require('./models');
const seedDatabase = require('./config/seed');
require('dotenv').config();

const authRoutes = require('./routes/authRoutes');
const bookRoutes = require('./routes/bookRoutes');
const reminderRoutes = require('./routes/reminderRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const geofenceRoutes = require('./routes/geofenceRoutes');
const smartReminderRoutes = require('./routes/smartReminderRoutes');
const peminjamanRoutes = require('./routes/peminjamanRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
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

async function startServer() {
  // 1. Initialize database and ensure it exists
  await initializeDatabase();
  const sequelize = getSequelize();

  // 2. Sync database models
  await sequelize.sync({ alter: true });
  console.log('Database synchronized successfully.');

  // 3. Seed data if needed
  await seedDatabase();

  // 4. Start listening
  app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
  });
}

startServer().catch((error) => {
  console.error('Failed to start server:', error);
});
