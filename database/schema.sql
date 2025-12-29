-- database/schema.sql
-- Film Overview Database (SQLite)
-- ERD'ye göre tablolar + PK/FK + constraint + index


PRAGMA foreign_keys = ON;

-- Reproducible schema: drop in db-reset.sh, so we only create here.

-- =====================
-- USERS
-- =====================
CREATE TABLE IF NOT EXISTS users (
  user_id        INTEGER PRIMARY KEY AUTOINCREMENT,
  username       TEXT NOT NULL,
  email          TEXT NOT NULL,
  password_hash  TEXT NOT NULL,
  bio            TEXT,
  avatar_url     TEXT,
  created_at     TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT users_username_unique UNIQUE (username),
  CONSTRAINT users_email_unique UNIQUE (email)
);

CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at);

-- =====================
-- TITLES
-- =====================
CREATE TABLE IF NOT EXISTS titles (
  title_id         INTEGER PRIMARY KEY AUTOINCREMENT,
  type             TEXT NOT NULL,
  title_name       TEXT NOT NULL,
  release_year     INT,
  description      TEXT,
  poster_url       TEXT,
  runtime_minutes  INT,
  seasons_count    INT,
  created_at       TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT titles_type_chk CHECK (type IN ('movie', 'series')),
  CONSTRAINT titles_release_year_chk CHECK (release_year IS NULL OR (release_year BETWEEN 1888 AND 2100)),
  CONSTRAINT titles_runtime_minutes_chk CHECK (runtime_minutes IS NULL OR runtime_minutes > 0),
  CONSTRAINT titles_seasons_count_chk CHECK (seasons_count IS NULL OR seasons_count >= 0)
);

CREATE INDEX IF NOT EXISTS idx_titles_type ON titles(type);
CREATE INDEX IF NOT EXISTS idx_titles_release_year ON titles(release_year);
CREATE INDEX IF NOT EXISTS idx_titles_created_at ON titles(created_at);

-- =====================
-- GENRES
-- =====================
CREATE TABLE IF NOT EXISTS genres (
  genre_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  genre_name  TEXT NOT NULL,
  CONSTRAINT genres_genre_name_unique UNIQUE (genre_name)
);

-- =====================
-- TITLE_GENRES (N:N bridge)
-- =====================
CREATE TABLE IF NOT EXISTS title_genres (
  title_id  INTEGER NOT NULL,
  genre_id  INTEGER NOT NULL,
  PRIMARY KEY (title_id, genre_id),
  CONSTRAINT fk_title_genres_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE,
  CONSTRAINT fk_title_genres_genre FOREIGN KEY (genre_id) REFERENCES genres(genre_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_title_genres_genre_id ON title_genres(genre_id);

-- =====================
-- RATINGS
-- =====================
CREATE TABLE IF NOT EXISTS ratings (
  rating_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id      INTEGER NOT NULL,
  title_id     INTEGER NOT NULL,
  rating_value DOUBLE PRECISION NOT NULL,
  review_text  TEXT,
  created_at   TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_ratings_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_ratings_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE,
  CONSTRAINT ratings_rating_value_chk CHECK (rating_value BETWEEN 0 AND 10),
  CONSTRAINT ratings_user_title_unique UNIQUE (user_id, title_id)
);

CREATE INDEX IF NOT EXISTS idx_ratings_user_id ON ratings(user_id);
CREATE INDEX IF NOT EXISTS idx_ratings_title_id ON ratings(title_id);
CREATE INDEX IF NOT EXISTS idx_ratings_created_at ON ratings(created_at);

-- =====================
-- REVIEWS
-- =====================
CREATE TABLE IF NOT EXISTS reviews (
  review_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id      INTEGER NOT NULL,
  title_id     INTEGER NOT NULL,
  review_text  TEXT NOT NULL,
  likes_count  INT NOT NULL DEFAULT 0,
  spoiler      BOOLEAN NOT NULL DEFAULT FALSE,
  created_at   TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_reviews_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE,
  CONSTRAINT reviews_likes_count_chk CHECK (likes_count >= 0)
);

CREATE INDEX IF NOT EXISTS idx_reviews_user_id ON reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_title_id ON reviews(title_id);
CREATE INDEX IF NOT EXISTS idx_reviews_created_at ON reviews(created_at);

-- =====================
-- WATCHLIST
-- =====================
CREATE TABLE IF NOT EXISTS watchlist (
  user_id   INTEGER NOT NULL,
  title_id  INTEGER NOT NULL,
  added_at  TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, title_id),
  CONSTRAINT fk_watchlist_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_watchlist_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_watchlist_title_id ON watchlist(title_id);
CREATE INDEX IF NOT EXISTS idx_watchlist_added_at ON watchlist(added_at);

-- =====================
-- FAVORITES
-- =====================
CREATE TABLE IF NOT EXISTS favorites (
  user_id   INTEGER NOT NULL,
  title_id  INTEGER NOT NULL,
  added_at  TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, title_id),
  CONSTRAINT fk_favorites_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_favorites_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_favorites_title_id ON favorites(title_id);
CREATE INDEX IF NOT EXISTS idx_favorites_added_at ON favorites(added_at);

-- =====================
-- WATCHED
-- =====================
CREATE TABLE IF NOT EXISTS watched (
  watched_id  INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  title_id    INTEGER NOT NULL,
  watched_at  TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_watched_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_watched_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_watched_user_id ON watched(user_id);
CREATE INDEX IF NOT EXISTS idx_watched_title_id ON watched(title_id);
CREATE INDEX IF NOT EXISTS idx_watched_watched_at ON watched(watched_at);

-- =====================
-- LISTS
-- =====================
CREATE TABLE IF NOT EXISTS lists (
  list_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  list_name   TEXT NOT NULL,
  description TEXT,
  is_public   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_lists_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_lists_user_id ON lists(user_id);
CREATE INDEX IF NOT EXISTS idx_lists_is_public ON lists(is_public);
CREATE INDEX IF NOT EXISTS idx_lists_created_at ON lists(created_at);

-- =====================
-- LIST_ITEMS
-- =====================
CREATE TABLE IF NOT EXISTS list_items (
  list_id     INTEGER NOT NULL,
  title_id    INTEGER NOT NULL,
  sort_order  INT,
  PRIMARY KEY (list_id, title_id),
  CONSTRAINT fk_list_items_list FOREIGN KEY (list_id) REFERENCES lists(list_id) ON DELETE CASCADE,
  CONSTRAINT fk_list_items_title FOREIGN KEY (title_id) REFERENCES titles(title_id) ON DELETE CASCADE,
  CONSTRAINT list_items_sort_order_chk CHECK (sort_order IS NULL OR sort_order >= 0)
);

CREATE INDEX IF NOT EXISTS idx_list_items_title_id ON list_items(title_id);

-- =====================
-- FOLLOWS (user -> user)
-- =====================
CREATE TABLE IF NOT EXISTS follows (
  follow_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  follower_id   INTEGER NOT NULL,
  following_id  INTEGER NOT NULL,
  created_at    TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_follows_follower FOREIGN KEY (follower_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_follows_following FOREIGN KEY (following_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT follows_no_self_follow_chk CHECK (follower_id <> following_id),
  CONSTRAINT follows_unique_pair UNIQUE (follower_id, following_id)
);

CREATE INDEX IF NOT EXISTS idx_follows_follower_id ON follows(follower_id);
CREATE INDEX IF NOT EXISTS idx_follows_following_id ON follows(following_id);
CREATE INDEX IF NOT EXISTS idx_follows_created_at ON follows(created_at);

-- =====================
-- LIKES
-- =====================
CREATE TABLE IF NOT EXISTS likes (
  like_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL,
  review_id  INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  CONSTRAINT fk_likes_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_likes_review FOREIGN KEY (review_id) REFERENCES reviews(review_id) ON DELETE CASCADE,
  CONSTRAINT likes_unique_user_review UNIQUE (user_id, review_id)
);

CREATE INDEX IF NOT EXISTS idx_likes_user_id ON likes(user_id);
CREATE INDEX IF NOT EXISTS idx_likes_review_id ON likes(review_id);
CREATE INDEX IF NOT EXISTS idx_likes_created_at ON likes(created_at);


