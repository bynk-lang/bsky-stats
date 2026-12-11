CREATE TABLE posts (
	uri TEXT PRIMARY KEY,
	rkey TEXT NOT NULL,
	text TEXT NOT NULL,
	createdAt INTEGER NOT NULL,
	firstSeen INTEGER NOT NULL,
	lastSeen INTEGER NOT NULL
);

CREATE INDEX posts_rkey ON posts (rkey);
CREATE INDEX posts_created ON posts (createdAt);

-- One row each time a post's counts change.
CREATE TABLE snapshots (
	uri TEXT NOT NULL REFERENCES posts (uri),
	takenAt INTEGER NOT NULL,
	likes INTEGER NOT NULL,
	reposts INTEGER NOT NULL,
	replies INTEGER NOT NULL,
	quotes INTEGER NOT NULL,
	PRIMARY KEY (uri, takenAt)
);
