-- =====================================================================
-- MailPilot AI - MySQL 8.0 Database Schema (11 Relational Tables)
-- Run in MySQL Workbench or CLI before starting backend in MySQL mode:
--   CREATE DATABASE IF NOT EXISTS mailpilot_ai CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--   USE mailpilot_ai;
-- Note: SQLAlchemy Base.metadata.create_all() also auto-creates tables.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS mailpilot_ai
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE mailpilot_ai;

-- 1. users
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  is_demo_user BOOLEAN NOT NULL DEFAULT FALSE,
  preferred_ai_provider VARCHAR(32) NOT NULL DEFAULT 'gemini',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. connected_accounts
CREATE TABLE IF NOT EXISTS connected_accounts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  provider VARCHAR(32) NOT NULL DEFAULT 'gmail',
  account_email VARCHAR(255) NOT NULL,
  encrypted_access_token TEXT NOT NULL,
  encrypted_refresh_token TEXT NULL,
  scopes TEXT NOT NULL,
  token_expiry DATETIME NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  last_synced_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_connected_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. email_categories
CREATE TABLE IF NOT EXISTS email_categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(64) NOT NULL UNIQUE,
  description VARCHAR(255) NOT NULL,
  color_hex VARCHAR(16) NOT NULL DEFAULT '#0D9488'
);

-- 4. emails
CREATE TABLE IF NOT EXISTS emails (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  external_message_id VARCHAR(255) NULL,
  thread_id VARCHAR(255) NULL,
  source_type VARCHAR(32) NOT NULL DEFAULT 'demo',
  sender_name VARCHAR(180) NOT NULL,
  sender_email VARCHAR(255) NOT NULL,
  recipient_email VARCHAR(255) NULL,
  subject VARCHAR(500) NOT NULL,
  body_text TEXT NOT NULL,
  body_html_sanitized TEXT NULL,
  has_attachment BOOLEAN NOT NULL DEFAULT FALSE,
  attachment_names JSON NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  is_saved_for_later BOOLEAN NOT NULL DEFAULT FALSE,
  received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  embedding_vector JSON NULL,
  embedding_model VARCHAR(120) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_external_email (user_id, external_message_id),
  CONSTRAINT fk_emails_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. ai_analysis
CREATE TABLE IF NOT EXISTS ai_analysis (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email_id INT NOT NULL UNIQUE,
  category_id INT NULL,
  predicted_category VARCHAR(64) NOT NULL,
  category_explanation TEXT NOT NULL,
  priority_level VARCHAR(32) NOT NULL,
  priority_score INT NOT NULL,
  priority_reasoning TEXT NOT NULL,
  sentiment VARCHAR(32) NOT NULL,
  ai_reasoning_summary TEXT NOT NULL,
  important_information JSON NULL,
  extracted_dates JSON NULL,
  required_actions JSON NULL,
  recommended_actions JSON NULL,
  heuristic_signals JSON NULL,
  confidence_note VARCHAR(255) NOT NULL,
  model_used VARCHAR(120) NOT NULL,
  analyzed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_analysis_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE CASCADE,
  CONSTRAINT fk_analysis_category FOREIGN KEY (category_id) REFERENCES email_categories(id) ON DELETE SET NULL
);

-- 6. email_summaries
CREATE TABLE IF NOT EXISTS email_summaries (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email_id INT NOT NULL UNIQUE,
  short_summary TEXT NOT NULL,
  detailed_summary TEXT NOT NULL,
  key_points JSON NULL,
  important_dates JSON NULL,
  deadlines JSON NULL,
  required_actions JSON NULL,
  model_used VARCHAR(120) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_summary_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE CASCADE
);

-- 7. smart_replies
CREATE TABLE IF NOT EXISTS smart_replies (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email_id INT NOT NULL,
  tone VARCHAR(32) NOT NULL,
  subject VARCHAR(500) NOT NULL,
  reply_body TEXT NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'generated',
  gmail_draft_id VARCHAR(255) NULL,
  model_used VARCHAR(120) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_reply_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE CASCADE
);

-- 8. extracted_tasks
CREATE TABLE IF NOT EXISTS extracted_tasks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  email_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  task_type VARCHAR(64) NOT NULL DEFAULT 'Follow-up',
  due_date_text VARCHAR(120) NULL,
  due_at DATETIME NULL,
  priority VARCHAR(32) NOT NULL DEFAULT 'Medium',
  status VARCHAR(32) NOT NULL DEFAULT 'pending',
  source_type VARCHAR(32) NOT NULL DEFAULT 'llm',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_task_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_task_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE CASCADE
);

-- 9. reminders
CREATE TABLE IF NOT EXISTS reminders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  email_id INT NULL,
  task_id INT NULL,
  title VARCHAR(255) NOT NULL,
  remind_at DATETIME NOT NULL,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reminder_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_reminder_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE SET NULL,
  CONSTRAINT fk_reminder_task FOREIGN KEY (task_id) REFERENCES extracted_tasks(id) ON DELETE SET NULL
);

-- 10. chat_history
CREATE TABLE IF NOT EXISTS chat_history (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  role VARCHAR(32) NOT NULL,
  message TEXT NOT NULL,
  referenced_email_ids JSON NULL,
  retrieval_method VARCHAR(64) NOT NULL DEFAULT 'semantic_search',
  model_used VARCHAR(120) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_chat_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 11. activity_logs
CREATE TABLE IF NOT EXISTS activity_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  email_id INT NULL,
  action_type VARCHAR(64) NOT NULL,
  description TEXT NOT NULL,
  details JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_log_email FOREIGN KEY (email_id) REFERENCES emails(id) ON DELETE SET NULL
);
