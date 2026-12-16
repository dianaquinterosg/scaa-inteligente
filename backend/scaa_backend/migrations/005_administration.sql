CREATE TABLE administrator (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    password_hash BLOB NOT NULL,
    salt BLOB NOT NULL,
    failures INTEGER NOT NULL DEFAULT 0 CHECK (failures BETWEEN 0 AND 5),
    attempt_deadline REAL NOT NULL DEFAULT 0,
    token_digest BLOB,
    session_expires_at REAL,
    CHECK ((token_digest IS NULL) = (session_expires_at IS NULL))
);
