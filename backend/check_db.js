const mysql = require('mysql2/promise');
require('dotenv').config();

async function check() {
  try {
    console.log('Connecting with host:', process.env.DB_HOST, 'user:', process.env.DB_USER);
    const connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASS || '',
    });
    console.log('Success!');
    await connection.end();
  } catch (err) {
    console.error('Error connecting to MySQL:', err);
  }
}
check();
