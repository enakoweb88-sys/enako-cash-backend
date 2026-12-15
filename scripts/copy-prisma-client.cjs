const fs = require('node:fs');
const path = require('node:path');

const source = path.join(__dirname, '..', 'src', 'generated', 'cash-client');
const destination = path.join(__dirname, '..', 'dist', 'generated', 'cash-client');
fs.rmSync(destination, { recursive: true, force: true });
fs.cpSync(source, destination, { recursive: true });
