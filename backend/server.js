require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const connectDB = require('./config/db');
const { connectRedis, getRedisClient } = require('./config/redis');
const recommendationRoutes = require('./routes/recommendationRoutes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Connect to databases
connectDB();
connectRedis();

// Health check endpoint for Nagios and monitoring
app.get(['/health', '/api/health'], (req, res) => {
  const mongoStatus = mongoose.connection.readyState === 1 ? 'connected' : 'disconnected';
  const redisClient = getRedisClient();
  const redisStatus = (redisClient && redisClient.isReady) ? 'connected' : 'disconnected';

  const isHealthy = true; // Service is running and responding
  res.status(200).json({
    status: isHealthy ? 'UP' : 'DOWN',
    service: 'game-recommendation-backend',
    uptime: Math.floor(process.uptime()),
    timestamp: new Date().toISOString(),
    databases: {
      mongodb: mongoStatus,
      redis: redisStatus
    }
  });
});

// Routes
app.use('/api', recommendationRoutes);

// Root route
app.get('/', (req, res) => {
    res.send("Backend is running")
})

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
