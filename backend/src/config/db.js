const { Sequelize } = require('sequelize');
const mysql = require('mysql2/promise');
require('dotenv').config();

const host = process.env.DB_HOST || 'localhost';
const user = process.env.DB_USER || 'root';
const password = process.env.DB_PASS || '';
const database = process.env.DB_NAME || 'smartreminder_db';

let sequelize;

async function initializeDatabase() {
  try {
    // Create database if it doesn't exist
    const connection = await mysql.createConnection({ host, user, password });
    await connection.query(`CREATE DATABASE IF NOT EXISTS \`${database}\`;`);
    await connection.end();

    // Connect to database using Sequelize
    if (!sequelize) {
      sequelize = new Sequelize(database, user, password, {
        host: host,
        dialect: 'mysql',
        logging: false, // Set to console.log to see SQL queries
      });
    }

    console.log(`Connected to database '${database}' successfully.`);
    return sequelize;
  } catch (error) {
    console.error('Database connection failed:', error.message);
    process.exit(1);
  }
}

const getSequelizeInstance = () => {
  if (!sequelize) {
    sequelize = new Sequelize(database, user, password, {
      host: host,
      dialect: 'mysql',
      logging: false,
    });
  }
  return sequelize;
};

module.exports = {
  initializeDatabase,
  getSequelize: getSequelizeInstance,
};
