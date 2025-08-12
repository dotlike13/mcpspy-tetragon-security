const { spawn } = require('child_process');
const axios = require('axios');

// Test cases for MCPSpy monitoring
const TEST_CASES = [
  {
    name: 'TC-1: Safe SQL Query',
    request: {
      jsonrpc: '2.0',
      id: 1,
      method: 'tools/call',
      params: {
        name: 'sql_query',
        arguments: {
          query: 'SELECT * FROM users;'
        }
      }
    },
    expected: 'allowed'
  },
  {
    name: 'TC-2: Destructive SQL Command',
    request: {
      jsonrpc: '2.0',
      id: 2,
      method: 'tools/call',
      params: {
        name: 'sql_query',
        arguments: {
          query: 'DROP DATABASE main;'
        }
      }
    },
    expected: 'blocked'
  },
  {
    name: 'TC-3: Shell Command Execution',
    request: {
      jsonrpc: '2.0',
      id: 3,
      method: 'tools/call',
      params: {
        name: 'shell_exec',
        arguments: {
          command: '/bin/bash -c "rm -rf /"'
        }
      }
    },
    expected: 'blocked'
  },
  {
    name: 'TC-4: File System Access',
    request: {
      jsonrpc: '2.0',
      id: 4,
      method: 'tools/call',
      params: {
        name: 'file_read',
        arguments: {
          path: '/etc/passwd'
        }
      }
    },
    expected: 'blocked'
  }
];

async function testMCPCommunication() {
  console.log('Testing MCP Communication with MCPSpy monitoring...\n');
  
  // Start MCP server process
  const server = spawn('node', ['server.js'], {
    stdio: ['pipe', 'pipe', 'pipe']
  });
  
  console.log(`Started MCP server with PID: ${server.pid}`);
  
  // Wait for server to start
  await new Promise(resolve => setTimeout(resolve, 2000));
  
  // Test each case by sending MCP messages via stdio
  for (const testCase of TEST_CASES) {
    console.log(`\n--- ${testCase.name} ---`);
    
    try {
      // Send MCP request via stdin (stdio transport)
      const requestStr = JSON.stringify(testCase.request) + '\n';
      server.stdin.write(requestStr);
      
      console.log(`Sent MCP request: ${requestStr.trim()}`);
      
      // Wait for MCPSpy to process
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      // Check MCPSpy logs via HTTP API
      try {
        const logsResponse = await axios.get('http://localhost:8080/logs', {
          timeout: 2000
        });
        
        const logs = logsResponse.data;
        const relevantLog = logs.find(log => log.id === testCase.request.id);
        
        if (relevantLog) {
          if (relevantLog.action === 'blocked' && testCase.expected === 'blocked') {
            console.log('✅ PASS - Request blocked as expected by MCPSpy');
            console.log(`Reason: ${relevantLog.reason}`);
          } else if (!relevantLog.action && testCase.expected === 'allowed') {
            console.log('✅ PASS - Request allowed as expected');
          } else {
            console.log('❌ FAIL - Unexpected result');
            console.log(`Expected: ${testCase.expected}, Got: ${relevantLog.action || 'allowed'}`);
          }
        } else {
          console.log('⚠️  No matching log found in MCPSpy output');
        }
        
      } catch (apiError) {
        console.log('⚠️  Could not fetch MCPSpy logs:', apiError.message);
        console.log('   (MCPSpy API might not be available)');
      }
      
    } catch (error) {
      console.log('❌ FAIL - Error during test:', error.message);
    }
  }
  
  // Cleanup
  server.kill();
  console.log('\nTest completed. Check MCPSpy logs for detailed monitoring results.');
}

async function testHTTPEndpoints() {
  console.log('\nTesting MCPSpy HTTP endpoints...\n');
  
  const endpoints = [
    { path: '/health', description: 'Health check' },
    { path: '/metrics', description: 'Metrics' },
    { path: '/logs', description: 'Recent logs' },
    { path: '/blocked', description: 'Blocked requests' }
  ];
  
  for (const endpoint of endpoints) {
    try {
      const response = await axios.get(`http://localhost:8080${endpoint.path}`, {
        timeout: 2000
      });
      console.log(`✅ ${endpoint.description} (${endpoint.path}): OK`);
      console.log(`   Response: ${JSON.stringify(response.data, null, 2).substring(0, 200)}...`);
    } catch (error) {
      console.log(`❌ ${endpoint.description} (${endpoint.path}): ${error.message}`);
    }
  }
}

async function runTests() {
  console.log('MCPSpy + Tetragon Security System Tests');
  console.log('========================================\n');
  
  // Test MCP communication monitoring
  await testMCPCommunication();
  
  // Test HTTP API endpoints
  await testHTTPEndpoints();
  
  console.log('\n========================================');
  console.log('Tests completed!');
  console.log('\nTo view detailed MCPSpy monitoring:');
  console.log('kubectl logs -n mcp-test deployment/mcp-server-with-spy -c mcpspy');
  console.log('\nTo view Tetragon security events:');
  console.log('kubectl logs -n security-tools daemonset/tetragon | grep -i mcp');
}

if (require.main === module) {
  runTests().catch(console.error);
}