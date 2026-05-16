import express from 'express';
import http from 'http';
import { Server } from 'socket.io';
import { Pool } from 'pg';
import * as dotenv from 'dotenv';
import { SocketManager } from './socket/socket.manager';
import { createRequestRoutes } from './routes/request.routes';
import { RequestController } from './controllers/request.controller';
import { CatalogController } from './controllers/catalog.controller';

dotenv.config();

const app = express();
app.use(express.json());

// Initialize HTTP server
const server = http.createServer(app);

// Initialize Socket.io
const io = new Server(server, {
  cors: {
    origin: '*', // For development, allow all origins. Configure properly for production!
  }
});

// Initialize Database connection pool
// Since this is a portfolio app, we will use a placeholder or read from env
const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgres://user:password@localhost:5432/request_db'
});

// Initialize Socket Manager
const socketManager = new SocketManager(io);

// Initialize Controllers
const requestController = new RequestController(pool, socketManager);
const catalogController = new CatalogController(pool);

// Register Routes
app.use('/api/requests', createRequestRoutes(requestController));
app.get('/api/catalog/search', catalogController.searchCatalog);
app.get('/api/catalog/categories', catalogController.getCategories);

// Health check route
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', message: 'Request Backend is running' });
});

const PORT = process.env.PORT || 3000;

server.listen(PORT, () => {
  console.log(`[Server]: Started running on port ${PORT}`);
  console.log(`[Socket]: WebSocket Server is ready`);
});

export default app;
