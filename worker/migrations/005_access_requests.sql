-- 공유 단순화 (이미 운영 중인 DB 에 한 번만 실행)
--  · 일반 액세스는 "제한"과 "링크가 있는 모든 사용자(보기)" 두 가지뿐. 초대 링크는 없어지고 "액세스 권한 요청"으로 대체.
CREATE TABLE IF NOT EXISTS plan_requests(plan_id TEXT NOT NULL REFERENCES plans(id) ON DELETE CASCADE, user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE, created INTEGER NOT NULL, PRIMARY KEY(plan_id,user_id));
CREATE INDEX IF NOT EXISTS requests_plan ON plan_requests(plan_id,created);
-- 링크 편집이 켜져 있던 플랜북: 지금 구성원은 모두 편집자로 올려 실제 권한을 유지하고, 링크는 보기 전용으로 바꾼다.
UPDATE plan_members SET role='editor' WHERE plan_id IN (SELECT id FROM plans WHERE access='edit');
UPDATE plans SET access='view' WHERE access='edit';
-- plan_invites 표는 더 이상 쓰지 않는다 (지우지는 않음).
