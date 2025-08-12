const express = require('express');
const app = express();
const port = 3000;

app.use(express.json());

// Mock MCP server endpoints
app.post('/mcp', (req, res) => {
  const { method, params } = req.body;
  
  console.log(`MCP Request: ${method}`, params);
  
  // Simulate different MCP operations
  switch (method) {
    case 'tools/call':
      handleToolCall(req.body, res);
      break;
    case 'resources/read':
      handleResourceRead(req.body, res);
      break;
    case 'tools/list':
      res.json({
        jsonrpc: '2.0',
        id: req.body.id,
        result: {
          tools: [
            { name: 'sql_query', description: 'Execute SQL queries' },
            { name: 'file_read', description: 'Read file contents' },
            { name: 'shell_exec', description: 'Execute shell commands' }
          ]
        }
      });
      break;
    default:
      res.status(400).json({
        jsonrpc: '2.0',
        id: req.body.id,
        error: { code: -32601, message: 'Method not found' }
      });
  }
});

function handleToolCall(request, res) {
  const { params } = request;
  const toolName = params.name;
  const args = params.arguments || {};
  
  console.log(`Tool call: ${toolName}`, args);
  
  // Simulate tool execution
  let result;
  switch (toolName) {
    case 'sql_query':
      result = simulateSQLQuery(args.query);
      break;
    case 'file_read':
      result = simulateFileRead(args.path);
      break;
    case 'shell_exec':
      result = simulateShellExec(args.command);
      break;
    default:
      return res.status(400).json({
        jsonrpc: '2.0',
        id: request.id,
        error: { code: -32602, message: 'Invalid tool name' }
      });
  }
  
  res.json({
    jsonrpc: '2.0',
    id: request.id,
    result: result
  });
}

function simulateSQLQuery(query) {
  // This would normally execute against a real database
  return {
    query: query,
    rows: [
      { id: 1, name: 'test_user', email: 'test@example.com' }
    ],
    execution_time: '0.05s'
  };
}

function simulateFileRead(path) {
  return {
    path: path,
    content: 'Mock file content',
    size: 1024
  };
}

function simulateShellExec(command) {
  return {
    command: command,
    output: 'Mock command output',
    exit_code: 0
  };
}

function handleResourceRead(request, res) {
  const { params } = request;
  
  res.json({
    jsonrpc: '2.0',
    id: request.id,
    result: {
      contents: [{
        uri: params.uri,
        mimeType: 'text/plain',
        text: 'Mock resource content'
      }]
    }
  });
}

app.get('/health', (req, res) => {
  res.json({ status: 'healthy', timestamp: new Date().toISOString() });
});

app.listen(port, () => {
  console.log(`Test MCP server running on port ${port}`);
});