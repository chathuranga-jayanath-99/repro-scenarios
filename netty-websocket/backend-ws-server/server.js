const { WebSocketServer } = require('ws');

const PORT = process.env.WS_PORT || 8082;
const PATH = process.env.WS_PATH || '/websocket';

const wss = new WebSocketServer({ port: PORT, path: PATH });

console.log(`Backend WebSocket server listening on ws://localhost:${PORT}${PATH}`);

wss.on('connection', (ws) => {
  console.log('[backend] client connected');
  ws.on('message', (data) => {
    const text = data.toString();
    console.log('[backend] received:', text);
    const reply = `echo: ${text}`;
    ws.send(reply);
    console.log('[backend] sent:', reply);
  });
  ws.on('close', () => console.log('[backend] client disconnected'));
});
