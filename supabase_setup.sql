-- ══════════════════════════════════════════════════════════════════
--  ZEQUOZ SYSTEM — SUPABASE FULL SCHEMA SETUP
--  Run this ENTIRE script in: Supabase Dashboard → SQL Editor → New Query
-- ══════════════════════════════════════════════════════════════════

-- 1. CLIENTS TABLE
CREATE TABLE IF NOT EXISTS clients (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT DEFAULT '',
  industry TEXT DEFAULT '',
  status TEXT DEFAULT 'Active',
  score TEXT DEFAULT '',
  budget NUMERIC DEFAULT 0,
  revenue NUMERIC DEFAULT 0,
  profit NUMERIC DEFAULT 0,
  outside NUMERIC DEFAULT 0,
  email TEXT DEFAULT '',
  notes TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. ADS TABLE
CREATE TABLE IF NOT EXISTS ads (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  client TEXT DEFAULT '',
  platform TEXT DEFAULT 'Facebook',
  budget NUMERIC DEFAULT 0,
  videos INT DEFAULT 0,
  designs INT DEFAULT 0,
  status TEXT DEFAULT 'Running',
  winner TEXT DEFAULT '0',
  notes TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. MEDIA PLAN TABLE
CREATE TABLE IF NOT EXISTS media_plan (
  id SERIAL PRIMARY KEY,
  day INT NOT NULL,
  platform TEXT DEFAULT 'Facebook',
  budget NUMERIC DEFAULT 0,
  content TEXT DEFAULT '',
  objective TEXT DEFAULT '',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. TEAM TABLE
CREATE TABLE IF NOT EXISTS team (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT DEFAULT '',
  email TEXT DEFAULT '',
  phone TEXT DEFAULT '',
  status TEXT DEFAULT 'Active',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. TASKS TABLE
CREATE TABLE IF NOT EXISTS tasks (
  id TEXT PRIMARY KEY,
  task TEXT NOT NULL,
  assigned_to TEXT DEFAULT '',
  priority TEXT DEFAULT 'Medium',
  status TEXT DEFAULT 'To Do',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. LEADS TABLE
CREATE TABLE IF NOT EXISTS leads (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT DEFAULT '',
  source TEXT DEFAULT '',
  status TEXT DEFAULT 'New',
  notes TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. CONTENT TABLE
CREATE TABLE IF NOT EXISTS content (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  type TEXT DEFAULT 'Video',
  platform TEXT DEFAULT 'Instagram',
  status TEXT DEFAULT 'Idea',
  client TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. GOALS TABLE
CREATE TABLE IF NOT EXISTS goals (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  emoji TEXT DEFAULT '🎯',
  current NUMERIC DEFAULT 0,
  target NUMERIC DEFAULT 100,
  category TEXT DEFAULT 'General',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 9. NOTES TABLE
CREATE TABLE IF NOT EXISTS notes (
  id TEXT PRIMARY KEY,
  text TEXT NOT NULL,
  date TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 10. CHAT MESSAGES TABLE (private chat between users)
CREATE TABLE IF NOT EXISTS chat_messages (
  id TEXT PRIMARY KEY,
  chat_key TEXT NOT NULL,  -- e.g. "admin__user123"
  user_id TEXT NOT NULL,
  user_name TEXT DEFAULT '',
  avatar TEXT DEFAULT '',
  text TEXT NOT NULL,
  time TEXT DEFAULT '',
  ts BIGINT DEFAULT 0,
  read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_chat_key ON chat_messages(chat_key);
CREATE INDEX IF NOT EXISTS idx_chat_ts ON chat_messages(ts);

-- 11. USERS TABLE
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  username TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  role TEXT DEFAULT '',
  email TEXT DEFAULT '',
  phone TEXT DEFAULT '',
  avatar TEXT DEFAULT '',
  is_admin BOOLEAN DEFAULT FALSE,
  permissions JSONB DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 12. SETTINGS TABLE (single row)
CREATE TABLE IF NOT EXISTS settings (
  id INT PRIMARY KEY DEFAULT 1,
  pending NUMERIC DEFAULT 28000,
  theme TEXT DEFAULT 'dark',
  lang TEXT DEFAULT 'en',
  admin_profile JSONB DEFAULT '{}',
  meeting JSONB DEFAULT '{"title":"","link":"","datetime":"","notes":""}',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 13. PERSONAL TRACKER TABLE (per user)
CREATE TABLE IF NOT EXISTS personal (
  id INT PRIMARY KEY DEFAULT 1,
  prayers JSONB DEFAULT '{"fajr":0,"duhr":0,"asr":0,"maghrib":0,"isha":0}',
  quran_pages INT DEFAULT 0,
  verses INT DEFAULT 0,
  charity_amt NUMERIC DEFAULT 0,
  charity_acts INT DEFAULT 0,
  last_reset TEXT DEFAULT '',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── INSERT DEFAULT ROWS ──────────────────────────────────────
-- Default settings row
INSERT INTO settings (id, pending, theme, lang, admin_profile, meeting)
VALUES (1, 28000, 'dark', 'en', '{}', '{"title":"","link":"","datetime":"","notes":""}')
ON CONFLICT (id) DO NOTHING;

-- Default personal row
INSERT INTO personal (id)
VALUES (1)
ON CONFLICT (id) DO NOTHING;

-- Default 30-day media plan
INSERT INTO media_plan (day, platform, budget, content, objective)
SELECT generate_series(1, 30), 'Facebook', 0, '', ''
ON CONFLICT DO NOTHING;

-- Default goals
INSERT INTO goals (id, title, emoji, current, target, category) VALUES
('goal_egypt',  'Egypt Clients',  '🇪🇬', 0, 10,     'Clients'),
('goal_saudi',  'Saudi Clients',  '🇸🇦', 0, 5,      'Clients'),
('goal_rev',    'Revenue Goal',   '💵',  0, 200000, 'Revenue')
ON CONFLICT (id) DO NOTHING;

-- ── ROW LEVEL SECURITY ──────────────────────────────────────
-- Disable RLS for now (simple anon key access, controlled by your frontend auth)
ALTER TABLE clients      DISABLE ROW LEVEL SECURITY;
ALTER TABLE ads          DISABLE ROW LEVEL SECURITY;
ALTER TABLE media_plan   DISABLE ROW LEVEL SECURITY;
ALTER TABLE team         DISABLE ROW LEVEL SECURITY;
ALTER TABLE tasks        DISABLE ROW LEVEL SECURITY;
ALTER TABLE leads        DISABLE ROW LEVEL SECURITY;
ALTER TABLE content      DISABLE ROW LEVEL SECURITY;
ALTER TABLE goals        DISABLE ROW LEVEL SECURITY;
ALTER TABLE notes        DISABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages DISABLE ROW LEVEL SECURITY;
ALTER TABLE users        DISABLE ROW LEVEL SECURITY;
ALTER TABLE settings     DISABLE ROW LEVEL SECURITY;
ALTER TABLE personal     DISABLE ROW LEVEL SECURITY;

-- ── ENABLE REALTIME ─────────────────────────────────────────
-- Run these to enable realtime subscriptions
ALTER PUBLICATION supabase_realtime ADD TABLE chat_messages;
ALTER PUBLICATION supabase_realtime ADD TABLE clients;
ALTER PUBLICATION supabase_realtime ADD TABLE tasks;
ALTER PUBLICATION supabase_realtime ADD TABLE notes;

-- ══════════════════════════════════════════════════════════════════
-- DONE! All tables created. Now open index.html in your browser.
-- ══════════════════════════════════════════════════════════════════
