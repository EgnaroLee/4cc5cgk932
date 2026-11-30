-- Cloudflare D1 스키마 (새로 설치할 때: wrangler d1 execute planbook --remote --file=schema.sql)
-- 이미 운영 중인 DB 는 migrations/ 의 파일을 번호 순서대로 실행하세요.
CREATE TABLE IF NOT EXISTS users(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  provider TEXT NOT NULL,
  pid TEXT NOT NULL,
  name TEXT NOT NULL DEFAULT '',
  created INTEGER NOT NULL,
  UNIQUE(provider,pid)
);
CREATE TABLE IF NOT EXISTS sessions(
  hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  exp INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS logins(      -- 소셜 로그인 직후 1회용 코드 (60초, 요청한 브라우저만 사용 가능)
  hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  exp INTEGER NOT NULL,
  cc TEXT                               -- 코드 검증값 (브라우저가 가진 비밀의 해시)
);
CREATE TABLE IF NOT EXISTS identities(  -- 계정에 연결된 로그인 수단 (한 계정에 여러 개)
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  provider TEXT NOT NULL,
  pid TEXT NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT '',
  created INTEGER NOT NULL,
  UNIQUE(provider,pid)
);
CREATE INDEX IF NOT EXISTS identities_user ON identities(user_id);
CREATE TABLE IF NOT EXISTS plans(
  id TEXT PRIMARY KEY,                  -- [a-z0-9]{12}
  owner_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
  data TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  sub TEXT NOT NULL DEFAULT '',
  start TEXT NOT NULL DEFAULT '',
  cover TEXT NOT NULL DEFAULT '',       -- 사용 안 함 (외부 이미지 제거)
  tpl INTEGER NOT NULL DEFAULT 0,
  share TEXT,                           -- 링크 공유 토큰
  updated INTEGER NOT NULL,
  access TEXT NOT NULL DEFAULT 'private', -- 일반 액세스: private(제한) | view(링크가 있는 모든 사용자, 보기)
  rev INTEGER NOT NULL DEFAULT 1          -- 저장할 때마다 +1, 동시 편집 충돌 감지
);
CREATE INDEX IF NOT EXISTS plans_owner ON plans(owner_id,updated DESC);
CREATE TABLE IF NOT EXISTS plan_members(  -- 초대 링크로 들어온 사람
  plan_id TEXT NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL,                     -- viewer | editor
  added INTEGER NOT NULL,
  PRIMARY KEY(plan_id,user_id)
);
CREATE INDEX IF NOT EXISTS members_user ON plan_members(user_id);
CREATE TABLE IF NOT EXISTS plan_requests( -- 액세스 권한 요청 (로그인한 사람이 링크로 들어와 요청, 소유자가 승인/거절)
  plan_id TEXT NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created INTEGER NOT NULL,
  PRIMARY KEY(plan_id,user_id)
);
CREATE INDEX IF NOT EXISTS requests_plan ON plan_requests(plan_id,created);
CREATE TABLE IF NOT EXISTS oauth_codes(  -- 제공자 인가 코드 처리 기록 (콜백이 두 번 불려도 한 번만 처리, 120초)
  hash TEXT PRIMARY KEY,
  user_id INTEGER,
  exp INTEGER NOT NULL
);
