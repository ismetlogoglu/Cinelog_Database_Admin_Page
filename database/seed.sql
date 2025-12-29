-- database/seed.sql
-- Film Overview Database seed data (Postgres)
-- Hedef: her tablo için ~100-150 satır, FK tutarlı.
-- Not: IDs BIGSERIAL olduğu için (user_id/title_id/...) insert sırası önemli.

-- Note: this seed is written for SQLite.

-- =====================
-- USERS (120)
-- =====================
WITH RECURSIVE gs(n) AS (
	SELECT 1
	UNION ALL
	SELECT n + 1 FROM gs WHERE n < 120
)
INSERT OR IGNORE INTO users (username, email, password_hash, bio, avatar_url, created_at)
SELECT
	'user_' || n AS username,
	'user_' || n || '@example.com' AS email,
	lower(hex(randomblob(16))) AS password_hash,
	CASE WHEN n % 4 = 0 THEN NULL ELSE 'Bio for user ' || n END AS bio,
	CASE WHEN n % 3 = 0 THEN NULL ELSE 'https://picsum.photos/seed/user_' || n || '/200/200' END AS avatar_url,
	datetime('now', '-' || n || ' days') AS created_at
FROM gs;

-- =====================
-- GENRES (20)
-- =====================
WITH genre_values(g) AS (
	SELECT 'Action'
	UNION ALL SELECT 'Adventure'
	UNION ALL SELECT 'Animation'
	UNION ALL SELECT 'Comedy'
	UNION ALL SELECT 'Crime'
	UNION ALL SELECT 'Documentary'
	UNION ALL SELECT 'Drama'
	UNION ALL SELECT 'Family'
	UNION ALL SELECT 'Fantasy'
	UNION ALL SELECT 'History'
	UNION ALL SELECT 'Horror'
	UNION ALL SELECT 'Music'
	UNION ALL SELECT 'Mystery'
	UNION ALL SELECT 'Romance'
	UNION ALL SELECT 'Sci-Fi'
	UNION ALL SELECT 'Sport'
	UNION ALL SELECT 'Thriller'
	UNION ALL SELECT 'War'
	UNION ALL SELECT 'Western'
	UNION ALL SELECT 'Biography'
)
INSERT OR IGNORE INTO genres (genre_name)
SELECT g FROM genre_values;

-- =====================
-- TITLES (120)
-- Real-ish title names (mix of famous movies + synthetic series titles)
-- =====================
WITH base(movie_idx, title_name, release_year, runtime_minutes, poster_seed) AS (
	SELECT 1,'The Shawshank Redemption',1994,142,'shawshank'
	UNION ALL SELECT 2,'The Godfather',1972,175,'godfather'
	UNION ALL SELECT 3,'The Dark Knight',2008,152,'darkknight'
	UNION ALL SELECT 4,'Pulp Fiction',1994,154,'pulpfiction'
	UNION ALL SELECT 5,'Fight Club',1999,139,'fightclub'
	UNION ALL SELECT 6,'Forrest Gump',1994,142,'forrestgump'
	UNION ALL SELECT 7,'Inception',2010,148,'inception'
	UNION ALL SELECT 8,'The Matrix',1999,136,'matrix'
	UNION ALL SELECT 9,'Goodfellas',1990,146,'goodfellas'
	UNION ALL SELECT 10,'Se7en',1995,127,'se7en'
	UNION ALL SELECT 11,'Interstellar',2014,169,'interstellar'
	UNION ALL SELECT 12,'The Silence of the Lambs',1991,118,'silence'
	UNION ALL SELECT 13,'Saving Private Ryan',1998,169,'spr'
	UNION ALL SELECT 14,'Schindler''s List',1993,195,'schindler'
	UNION ALL SELECT 15,'The Green Mile',1999,189,'greenmile'
	UNION ALL SELECT 16,'Gladiator',2000,155,'gladiator'
	UNION ALL SELECT 17,'The Departed',2006,151,'departed'
	UNION ALL SELECT 18,'The Prestige',2006,130,'prestige'
	UNION ALL SELECT 19,'Whiplash',2014,106,'whiplash'
	UNION ALL SELECT 20,'Parasite',2019,132,'parasite'
	UNION ALL SELECT 21,'Spirited Away',2001,125,'spiritedaway'
	UNION ALL SELECT 22,'City of God',2002,130,'cityofgod'
	UNION ALL SELECT 23,'The Lion King',1994,88,'lionking'
	UNION ALL SELECT 24,'Back to the Future',1985,116,'bttf'
	UNION ALL SELECT 25,'The Usual Suspects',1995,106,'usualsuspects'
	UNION ALL SELECT 26,'Leon: The Professional',1994,110,'leon'
	UNION ALL SELECT 27,'The Pianist',2002,150,'pianist'
	UNION ALL SELECT 28,'Terminator 2: Judgment Day',1991,137,'t2'
	UNION ALL SELECT 29,'American History X',1998,119,'ahx'
	UNION ALL SELECT 30,'The Intouchables',2011,112,'intouchables'
	UNION ALL SELECT 31,'The Avengers',2012,143,'avengers'
	UNION ALL SELECT 32,'Titanic',1997,195,'titanic'
	UNION ALL SELECT 33,'Jurassic Park',1993,127,'jurassic'
	UNION ALL SELECT 34,'Star Wars: Episode IV - A New Hope',1977,121,'sw4'
	UNION ALL SELECT 35,'The Empire Strikes Back',1980,124,'sw5'
	UNION ALL SELECT 36,'Return of the Jedi',1983,131,'sw6'
	UNION ALL SELECT 37,'The Lord of the Rings: The Fellowship of the Ring',2001,178,'lotr1'
	UNION ALL SELECT 38,'The Lord of the Rings: The Two Towers',2002,179,'lotr2'
	UNION ALL SELECT 39,'The Lord of the Rings: The Return of the King',2003,201,'lotr3'
	UNION ALL SELECT 40,'Harry Potter and the Sorcerer''s Stone',2001,152,'hp1'
	UNION ALL SELECT 41,'The Shining',1980,146,'shining'
	UNION ALL SELECT 42,'Alien',1979,117,'alien'
	UNION ALL SELECT 43,'Aliens',1986,137,'aliens'
	UNION ALL SELECT 44,'Blade Runner',1982,117,'bladerunner'
	UNION ALL SELECT 45,'Braveheart',1995,178,'braveheart'
	UNION ALL SELECT 46,'Toy Story',1995,81,'toystory'
	UNION ALL SELECT 47,'Finding Nemo',2003,100,'nemo'
	UNION ALL SELECT 48,'Up',2009,96,'up'
	UNION ALL SELECT 49,'WALL-E',2008,98,'walle'
	UNION ALL SELECT 50,'Inside Out',2015,95,'insideout'
	UNION ALL SELECT 51,'Coco',2017,105,'coco'
	UNION ALL SELECT 52,'The Social Network',2010,120,'socialnetwork'
	UNION ALL SELECT 53,'Mad Max: Fury Road',2015,120,'madmax'
	UNION ALL SELECT 54,'La La Land',2016,128,'lalaland'
	UNION ALL SELECT 55,'The Grand Budapest Hotel',2014,99,'budapest'
	UNION ALL SELECT 56,'Django Unchained',2012,165,'django'
	UNION ALL SELECT 57,'Inglourious Basterds',2009,153,'basterds'
	UNION ALL SELECT 58,'The Wolf of Wall Street',2013,180,'wolf'
	UNION ALL SELECT 59,'Black Panther',2018,134,'blackpanther'
	UNION ALL SELECT 60,'Get Out',2017,104,'getout'
),
movies AS (
	SELECT
		'movie' AS type,
		title_name,
		release_year,
		'A synopsis for ' || title_name || '.' AS description,
		'https://picsum.photos/seed/' || poster_seed || '/300/450' AS poster_url,
		runtime_minutes,
		NULL AS seasons_count,
		datetime('now', '-' || movie_idx || ' days') AS created_at
	FROM base
),
series AS (
	WITH RECURSIVE gs(n) AS (
		SELECT 1
		UNION ALL
		SELECT n + 1 FROM gs WHERE n < 60
	)
	SELECT
		'series' AS type,
		'Series ' || n AS title_name,
		(2000 + (n % 25)) AS release_year,
		'A series description for Series ' || n AS description,
		'https://picsum.photos/seed/series_' || n || '/300/450' AS poster_url,
		NULL AS runtime_minutes,
		(1 + (n % 10)) AS seasons_count,
		datetime('now', '-' || (100 + n) || ' days') AS created_at
	FROM gs
),
all_titles AS (
	SELECT * FROM movies
	UNION ALL
	SELECT * FROM series
)
	INSERT OR IGNORE INTO titles (type, title_name, release_year, description, poster_url, runtime_minutes, seasons_count, created_at)
SELECT type, title_name, release_year, description, poster_url, runtime_minutes, seasons_count, created_at
FROM all_titles
	;

-- =====================
-- TITLE_GENRES (150)
-- Assign 1-2 genres to first 100 titles and 2-3 genres to next 20 titles.
-- We'll create 150 unique pairs total.
-- =====================
WITH pairs AS (
	SELECT
		t.title_id,
		((t.title_id + gs) % (SELECT COUNT(*) FROM genres) + 1) AS genre_id
		FROM titles t
		JOIN (
			SELECT 0 AS gs
			UNION ALL
			SELECT 1
		) g
		ON 1=1
	WHERE t.title_id <= 75
	UNION ALL
	SELECT
		t.title_id,
		((t.title_id + gs) % (SELECT COUNT(*) FROM genres) + 1) AS genre_id
	FROM titles t
		JOIN (
			SELECT 0 AS gs
			UNION ALL
			SELECT 1
			UNION ALL
			SELECT 2
		) g
		ON 1=1
	WHERE t.title_id > 75 AND t.title_id <= 100
)
INSERT OR IGNORE INTO title_genres (title_id, genre_id)
SELECT DISTINCT title_id, genre_id
FROM pairs
LIMIT 150
;

-- =====================
-- RATINGS (150)
-- One rating per (user,title). Deterministic pattern.
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		t.title_id,
		row_number() OVER (ORDER BY u.user_id, t.title_id) AS rn
	FROM users u
	JOIN titles t ON ((u.user_id + t.title_id) % 13) = 0
)
INSERT OR IGNORE INTO ratings (user_id, title_id, rating_value, review_text, created_at)
SELECT
	user_id,
	title_id,
		ROUND(((rn % 101) / 10.0), 1) AS rating_value,
		CASE WHEN rn % 3 = 0 THEN NULL ELSE 'Quick rating note #' || rn END AS review_text,
	datetime('now', '-' || (rn % 90) || ' hours') AS created_at
FROM combos
ORDER BY rn
LIMIT 150
;

-- =====================
-- REVIEWS (150)
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		t.title_id,
		row_number() OVER (ORDER BY u.user_id, t.title_id) AS rn
	FROM users u
	JOIN titles t ON ((u.user_id + t.title_id) % 9) = 0
)
INSERT INTO reviews (user_id, title_id, review_text, likes_count, spoiler, created_at)
SELECT
	user_id,
	title_id,
		'Review #' || rn || ': I ' || CASE WHEN rn % 2 = 0 THEN 'liked' ELSE 'did not like' END || ' this title.' AS review_text,
	(rn % 200) AS likes_count,
	(rn % 10 = 0) AS spoiler,
	datetime('now', '-' || (rn % 120) || ' hours') AS created_at
FROM combos
ORDER BY rn
LIMIT 150;

-- =====================
-- WATCHLIST (150)
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		t.title_id,
		row_number() OVER (ORDER BY u.user_id, t.title_id) AS rn
	FROM users u
	JOIN titles t ON ((u.user_id + t.title_id) % 11) = 0
)
INSERT OR IGNORE INTO watchlist (user_id, title_id, added_at)
SELECT
	user_id,
	title_id,
	datetime('now', '-' || (rn % 365) || ' days') AS added_at
FROM combos
ORDER BY rn
LIMIT 150
;

-- =====================
-- FAVORITES (120)
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		t.title_id,
		row_number() OVER (ORDER BY u.user_id, t.title_id) AS rn
	FROM users u
	JOIN titles t ON ((u.user_id * 2 + t.title_id) % 17) = 0
)
INSERT OR IGNORE INTO favorites (user_id, title_id, added_at)
SELECT
	user_id,
	title_id,
	datetime('now', '-' || (rn % 300) || ' days') AS added_at
FROM combos
ORDER BY rn
LIMIT 120
;

-- =====================
-- WATCHED (150)
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		t.title_id,
		row_number() OVER (ORDER BY u.user_id, t.title_id) AS rn
	FROM users u
	JOIN titles t ON ((u.user_id + t.title_id) % 7) = 0
)
INSERT INTO watched (user_id, title_id, watched_at)
SELECT
	user_id,
	title_id,
	datetime('now', '-' || (rn % 1000) || ' hours') AS watched_at
FROM combos
ORDER BY rn
LIMIT 150;

-- =====================
-- LISTS (120)
-- =====================
WITH RECURSIVE gs(n) AS (
	SELECT 1
	UNION ALL
	SELECT n + 1 FROM gs WHERE n < 120
)
INSERT INTO lists (user_id, list_name, description, is_public, created_at)
SELECT
	((n - 1) % (SELECT COUNT(*) FROM users) + 1) AS user_id,
	'List #' || n AS list_name,
	CASE WHEN n % 5 = 0 THEN NULL ELSE 'Description for list #' || n END AS description,
	(n % 4 <> 0) AS is_public,
	datetime('now', '-' || (n % 400) || ' days') AS created_at
FROM gs;

-- =====================
-- LIST_ITEMS (150)
-- Composite PK (list_id, title_id)
-- =====================
WITH combos AS (
	SELECT
		l.list_id,
		t.title_id,
		row_number() OVER (ORDER BY l.list_id, t.title_id) AS rn
	FROM lists l
	JOIN titles t ON ((l.list_id + t.title_id) % 5) = 0
)
INSERT OR IGNORE INTO list_items (list_id, title_id, sort_order)
SELECT
	list_id,
	title_id,
	(rn % 100) AS sort_order
FROM combos
ORDER BY rn
LIMIT 150
;

-- =====================
-- FOLLOWS (150)
-- =====================
WITH pairs AS (
	SELECT
		u.user_id AS follower_id,
		((u.user_id + gs) % (SELECT COUNT(*) FROM users) + 1) AS following_id,
		row_number() OVER (ORDER BY u.user_id, gs) AS rn
	FROM users u
	JOIN (
		SELECT 1 AS gs
		UNION ALL
		SELECT 2
		UNION ALL
		SELECT 3
	) g
	ON 1=1
)
INSERT OR IGNORE INTO follows (follower_id, following_id, created_at)
SELECT
	follower_id,
	following_id,
	datetime('now', '-' || (rn % 500) || ' hours') AS created_at
FROM pairs
WHERE follower_id <> following_id
ORDER BY rn
LIMIT 150
;

-- =====================
-- LIKES (150)
-- =====================
WITH combos AS (
	SELECT
		u.user_id,
		r.review_id,
		row_number() OVER (ORDER BY u.user_id, r.review_id) AS rn
	FROM users u
	JOIN reviews r ON ((u.user_id + r.review_id) % 13) = 0
)
INSERT OR IGNORE INTO likes (user_id, review_id, created_at)
SELECT
	user_id,
	review_id,
	datetime('now', '-' || (rn % 90) || ' hours') AS created_at
FROM combos
ORDER BY rn
LIMIT 150
;
