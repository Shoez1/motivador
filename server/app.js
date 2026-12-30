const { start } = require('./index.js');

start().catch((error) => {
  console.error('Error starting motivador-server:', error);
  process.exit(1);
});
