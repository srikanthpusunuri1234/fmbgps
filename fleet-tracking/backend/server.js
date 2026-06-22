const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const Redis = require('ioredis');

const app = express();
const server = http.createServer(app);

// Allow your custom map domain to connect to this socket
const io = new Server(server, { 
    cors: { 
        origin: "*", // You can restrict this to "https://your-app-domain.com" later for security
        methods: ["GET", "POST"]
    } 
});

const redis = new Redis({ host: 'redis', port: 6379 });

app.use(express.json());

// Traccar hits this endpoint silently
app.post('/webhook', async (req, res) => {
    try {
        const data = req.body;
        if (data && data.position && data.device) {
            const payload = {
                deviceId: data.device.id,
                imei: data.device.uniqueId,
                name: data.device.name,
                lat: data.position.latitude,
                lng: data.position.longitude,
                speed: Math.round(data.position.speed * 1.852), // Convert knots to km/h
                time: data.position.deviceTime
            };

            await redis.hset('latest_positions', payload.deviceId, JSON.stringify(payload));
            io.emit('position_update', payload); // Push to your frontend
        }
        res.sendStatus(200);
    } catch (err) {
        console.error('Webhook error:', err);
        res.sendStatus(500);
    }
});

// Your frontend calls this once when the map loads to get the current state
app.get('/api/latest', async (req, res) => {
    // Add CORS headers so your frontend app can fetch this
    res.setHeader('Access-Control-Allow-Origin', '*'); 
    try {
        const data = await redis.hgetall('latest_positions');
        const positions = Object.values(data).map(val => JSON.parse(val));
        res.json(positions);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

server.listen(3000, () => console.log('Headless API & WebSockets running on port 3000'));