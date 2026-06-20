// MovieLens Latest Small import script

// Clear existing graph data before importing
MATCH (n)
DETACH DELETE n;

// Constraints
CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User)
REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT movie_id_unique IF NOT EXISTS
FOR (m:Movie)
REQUIRE m.movieId IS UNIQUE;

CREATE CONSTRAINT genre_name_unique IF NOT EXISTS
FOR (g:Genre)
REQUIRE g.name IS UNIQUE;

// Import Movie nodes
LOAD CSV WITH HEADERS
FROM 'file:///movies.csv'
AS row
MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = row.title, m.genresRaw = row.genres;

// Import Genre nodes and Movie-to-Genre relationships
LOAD CSV WITH HEADERS
FROM 'file:///movies.csv'
AS row
MATCH (m:Movie {movieId: toInteger(row.movieId)})
WITH m, split(row.genres, '|') AS genres
UNWIND genres AS genreName
WITH m, genreName
WHERE genreName <> '(no genres listed)'
MERGE (g:Genre {name: genreName})
MERGE (m)-[:IN_GENRE]->(g);

// Import User nodes
LOAD CSV WITH HEADERS
FROM 'file:///ratings.csv'
AS row
MERGE (u:User {userId: toInteger(row.userId)});

// Import RATED relationships
LOAD CSV WITH HEADERS
FROM 'file:///ratings.csv'
AS row
MATCH (u:User {userId: toInteger(row.userId)})
MATCH (m:Movie {movieId: toInteger(row.movieId)})
MERGE (u)-[r:RATED]->(m)
SET r.rating = toFloat(row.rating), r.timestamp = toInteger(row.timestamp);