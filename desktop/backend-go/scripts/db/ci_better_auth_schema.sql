-- Minimal Better Auth tables for disposable CI databases.
-- The production auth service owns these tables; the canonical application
-- schema intentionally does not create them. FounderOS migrations compile
-- SECURITY DEFINER helpers against session/account, so CI must provide their
-- stable Better Auth column contract before applying module migrations.

CREATE TABLE IF NOT EXISTS session (
    id text PRIMARY KEY,
    "userId" varchar(255) NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    token text NOT NULL UNIQUE,
    "expiresAt" timestamptz NOT NULL,
    "ipAddress" text,
    "userAgent" text,
    "createdAt" timestamptz NOT NULL DEFAULT now(),
    "updatedAt" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_session_user_id ON session("userId");
CREATE INDEX IF NOT EXISTS idx_session_expires_at ON session("expiresAt");

CREATE TABLE IF NOT EXISTS account (
    id text PRIMARY KEY,
    "accountId" text NOT NULL,
    "providerId" text NOT NULL,
    "userId" varchar(255) NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    "accessToken" text,
    "refreshToken" text,
    "idToken" text,
    "accessTokenExpiresAt" timestamptz,
    "refreshTokenExpiresAt" timestamptz,
    scope text,
    password text,
    "createdAt" timestamptz NOT NULL DEFAULT now(),
    "updatedAt" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_account_user_id ON account("userId");
CREATE UNIQUE INDEX IF NOT EXISTS idx_account_provider_account
    ON account("providerId", "accountId");

-- Better Auth email/OTP verification records are also transformed by
-- migration 224. Keep this disposable CI fixture aligned with Better Auth's
-- verification model; production continues to own the real table.
CREATE TABLE IF NOT EXISTS verification (
    id text PRIMARY KEY,
    identifier text NOT NULL,
    value text NOT NULL,
    "expiresAt" timestamptz NOT NULL,
    "createdAt" timestamptz NOT NULL DEFAULT now(),
    "updatedAt" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_verification_identifier ON verification(identifier);
CREATE INDEX IF NOT EXISTS idx_verification_expires_at ON verification("expiresAt");
