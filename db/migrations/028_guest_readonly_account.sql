-- Migration 028: Built-in Read-Only Guest Account (guest / guest) and Browse Grants

-- 1. Grant BROWSE_PROJECT (and no write permissions) to Guest role in Default Permission Scheme
INSERT OR IGNORE INTO permission_scheme_grants (scheme_id, permission_key, grantee_type, grantee_value)
VALUES (1, 'BROWSE_PROJECT', 'role', 'Guest');

-- 2. Grant Public Issue Security Level (level_id = 1) visibility to Guest role
INSERT OR IGNORE INTO issue_security_level_grants (level_id, grantee_type, grantee_value)
VALUES (1, 'role', 'Guest');

-- 3. Seed guest/guest user on already-initialized databases (preserving empty users table for fresh /setup wizard so admin still receives id = 1)
INSERT OR IGNORE INTO users (username, email, password_hash, display_name, role, avatar_color, user_type)
SELECT 'guest',
       'guest@jiralike.local',
       '7f8e9d6c5b4a3928$22ee3cffca6ae414be98bb43b080e3ae29df6d3ebd9e09015ac0e537bfb64350',
       'Guest',
       'Guest',
       '#6B778C',
       'INTERNAL'
WHERE EXISTS (SELECT 1 FROM users);
