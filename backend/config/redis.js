const { createClient } = require('redis');

let redisClient;

const connectRedis = async () => {
  redisClient = createClient({
    url: process.env.REDIS_URL,
    disableOfflineQueue: true,
    socket: {
      reconnectStrategy: (retries) => Math.min(retries * 500, 5000)
    }
  });

  redisClient.on('error', (err) => console.error('Redis Client Error', err));
  redisClient.on('connect', () => console.log('Redis Client Connected'));

  try {
    await redisClient.connect();
  } catch (err) {
    console.error('Could not connect to Redis:', err);
  }
};

const getRedisClient = () => redisClient;

module.exports = { connectRedis, getRedisClient };
