const WebSocket = require('ws');
const http = require('http');

// Create HTTP server
const server = http.createServer();

// Create WebSocket server
const wss = new WebSocket.Server({ server });

// Store connected clients
const clients = new Map();
let messageId = 1;

// WebSocket connection handler
wss.on('connection', (ws) => {
  console.log('New client connected');
  
  // Assign client ID
  const clientId = Date.now().toString();
  ws.clientId = clientId;
  
  // Handle incoming messages
  ws.on('message', (data) => {
    try {
      const message = JSON.parse(data.toString());
      handleMessage(ws, message);
    } catch (error) {
      console.error('Error parsing message:', error);
    }
  });
  
  // Handle client disconnect
  ws.on('close', () => {
    handleDisconnect(ws);
  });
  
  // Handle errors
  ws.on('error', (error) => {
    console.error('WebSocket error:', error);
  });
});

// Handle different message types
function handleMessage(ws, message) {
  const { type } = message;
  
  switch (type) {
    case 'join':
      handleJoin(ws, message);
      break;
    case 'message':
      handleChatMessage(ws, message);
      break;
    case 'ping':
      ws.send(JSON.stringify({ type: 'pong' }));
      break;
    case 'leave':
      handleDisconnect(ws);
      break;
    default:
      console.log('Unknown message type:', type);
  }
}

// Handle user join
function handleJoin(ws, message) {
  const { username } = message;
  
  // Create user object
  const user = {
    id: ws.clientId,
    username: username,
    isOnline: true,
    lastSeen: new Date().toISOString()
  };
  
  // Store client info
  clients.set(ws.clientId, {
    ws: ws,
    user: user
  });
  
  // Send welcome message
  ws.send(JSON.stringify({
    type: 'message',
    id: (messageId++).toString(),
    content: `Welcome to the chat, ${username}!`,
    senderId: 'system',
    senderName: 'System',
    timestamp: new Date().toISOString(),
    status: 'sent'
  }));
  
  // Broadcast user joined to all clients
  broadcastToAll({
    type: 'user_joined',
    user: user,
    timestamp: new Date().toISOString()
  });
  
  // Send current user list to the new client
  const userList = Array.from(clients.values()).map(client => client.user);
  ws.send(JSON.stringify({
    type: 'user_list',
    users: userList,
    timestamp: new Date().toISOString()
  }));
  
  console.log(`User joined: ${username} (${ws.clientId})`);
}

// Handle chat message
function handleChatMessage(ws, message) {
  const client = clients.get(ws.clientId);
  if (!client) return;
  
  const { content, id, replyToMessageId } = message;
  
  // Create message object
  const chatMessage = {
    type: 'message',
    id: id || (messageId++).toString(),
    content: content,
    senderId: ws.clientId,
    senderName: client.user.username,
    timestamp: new Date().toISOString(),
    status: 'sent',
    replyToMessageId: replyToMessageId
  };
  
  // Broadcast message to all clients (including sender)
  broadcastToAll(chatMessage);
  
  console.log(`Message from ${client.user.username}: ${content}`);
}

// Handle user disconnect
function handleDisconnect(ws) {
  const client = clients.get(ws.clientId);
  if (client) {
    // Broadcast user left to all clients
    broadcastToAll({
      type: 'user_left',
      userId: ws.clientId,
      timestamp: new Date().toISOString()
    });
    
    console.log(`User disconnected: ${client.user.username} (${ws.clientId})`);
    clients.delete(ws.clientId);
  }
}

// Broadcast message to all connected clients
function broadcastToAll(message) {
  const messageStr = JSON.stringify(message);
  
  clients.forEach((client) => {
    if (client.ws.readyState === WebSocket.OPEN) {
      client.ws.send(messageStr);
    }
  });
}

// Heartbeat to keep connections alive
setInterval(() => {
  clients.forEach((client) => {
    if (client.ws.readyState === WebSocket.OPEN) {
      try {
        client.ws.ping();
      } catch (error) {
        console.error('Heartbeat error:', error);
      }
    }
  });
}, 30000); // 30 seconds

// Start server
const PORT = 8080;
const HOST = '0.0.0.0';

server.listen(PORT, HOST, () => {
  console.log(`🚀 WebSocket server is running on port ${PORT}`);
  console.log(`📡 WebSocket URL: ws://${HOST}:${PORT}`);
  console.log('🔄 Ready to accept connections...');
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n🛑 Shutting down server...');
  
  // Close all client connections
  clients.forEach((client) => {
    client.ws.close();
  });
  
  // Close WebSocket server
  wss.close(() => {
    console.log('✅ WebSocket server closed');
    
    // Close HTTP server
    server.close(() => {
      console.log('✅ HTTP server closed');
      process.exit(0);
    });
  });
});

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
  console.error('Uncaught Exception:', error);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});
