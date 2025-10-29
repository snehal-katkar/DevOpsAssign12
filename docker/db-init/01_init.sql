-- Create login table if not exists
CREATE TABLE IF NOT EXISTS login (
  username VARCHAR(64) PRIMARY KEY,
  password VARCHAR(128) NOT NULL
);
