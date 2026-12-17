-- =============================================================
--  Club de Sambo - Schéma PostgreSQL + données de test
--  Usage : psql -U postgres -d sambo -f schema.sql
--
--  Tous les comptes de test ont le mot de passe : Sambo2026!
--  (hash bcrypt, compatible avec bcrypt / bcryptjs côté Express)
-- =============================================================

-- Repartir d'une base propre (ordre inverse des dépendances)
DROP TABLE IF EXISTS contact_messages CASCADE;
DROP TABLE IF EXISTS comments         CASCADE;
DROP TABLE IF EXISTS articles         CASCADE;
DROP TABLE IF EXISTS categories       CASCADE;
DROP TABLE IF EXISTS reservations     CASCADE;
DROP TABLE IF EXISTS trainings        CASCADE;
DROP TABLE IF EXISTS coaches          CASCADE;
DROP TABLE IF EXISTS users            CASCADE;
DROP TABLE IF EXISTS plans            CASCADE;

-- -------------------------------------------------------------
--  Abonnements
-- -------------------------------------------------------------
CREATE TABLE plans (
    id              SERIAL        PRIMARY KEY,
    name            VARCHAR(50)   NOT NULL,
    price           NUMERIC(6,2)  NOT NULL CHECK (price >= 0),
    duration_months SMALLINT      NOT NULL CHECK (duration_months > 0),
    description     TEXT
);

-- -------------------------------------------------------------
--  Utilisateurs (adhérents + administrateurs)
-- -------------------------------------------------------------
CREATE TABLE users (
    id              SERIAL        PRIMARY KEY,
    lastname        VARCHAR(50)   NOT NULL,
    firstname       VARCHAR(50)   NOT NULL,
    email           VARCHAR(255)  NOT NULL UNIQUE,
    password_hash   VARCHAR(255)  NOT NULL,
    role            VARCHAR(10)   NOT NULL DEFAULT 'member'
                    CHECK (role IN ('member', 'admin')),
    discipline      VARCHAR(10)
                    CHECK (discipline IN ('sportif', 'combat', 'defense')),
    weight_category VARCHAR(10),
    created_at      TIMESTAMP     NOT NULL DEFAULT NOW(),
    plan_id         INT           REFERENCES plans(id) ON DELETE SET NULL
);

-- -------------------------------------------------------------
--  Entraîneurs
-- -------------------------------------------------------------
CREATE TABLE coaches (
    id          SERIAL        PRIMARY KEY,
    lastname    VARCHAR(50)   NOT NULL,
    firstname   VARCHAR(50)   NOT NULL,
    grade       VARCHAR(50),
    speciality  VARCHAR(100),
    bio         TEXT,
    photo_url   VARCHAR(255)
);

-- -------------------------------------------------------------
--  Séances d'entraînement
-- -------------------------------------------------------------
CREATE TABLE trainings (
    id          SERIAL        PRIMARY KEY,
    title       VARCHAR(100)  NOT NULL,
    discipline  VARCHAR(10)   NOT NULL
                CHECK (discipline IN ('sportif', 'combat', 'defense')),
    start_at    TIMESTAMP     NOT NULL,
    end_at      TIMESTAMP     NOT NULL,
    capacity    SMALLINT      NOT NULL CHECK (capacity > 0),
    level       VARCHAR(20),
    coach_id    INT           NOT NULL REFERENCES coaches(id) ON DELETE RESTRICT,
    CHECK (end_at > start_at)
);

-- -------------------------------------------------------------
--  Réservations (table de jointure users <-> trainings)
-- -------------------------------------------------------------
CREATE TABLE reservations (
    id           SERIAL       PRIMARY KEY,
    reserved_at  TIMESTAMP    NOT NULL DEFAULT NOW(),
    status       VARCHAR(10)  NOT NULL DEFAULT 'confirmed'
                 CHECK (status IN ('confirmed', 'cancelled')),
    user_id      INT          NOT NULL REFERENCES users(id)     ON DELETE CASCADE,
    training_id  INT          NOT NULL REFERENCES trainings(id) ON DELETE CASCADE,
    UNIQUE (user_id, training_id)
);

-- -------------------------------------------------------------
--  Blog : catégories, articles, commentaires
-- -------------------------------------------------------------
CREATE TABLE categories (
    id    SERIAL       PRIMARY KEY,
    name  VARCHAR(50)  NOT NULL UNIQUE
);

CREATE TABLE articles (
    id            SERIAL        PRIMARY KEY,
    title         VARCHAR(200)  NOT NULL,
    content       TEXT          NOT NULL,
    image_url     VARCHAR(255),
    published_at  TIMESTAMP,                -- NULL = brouillon
    author_id     INT           NOT NULL REFERENCES users(id)      ON DELETE RESTRICT,
    category_id   INT           NOT NULL REFERENCES categories(id) ON DELETE RESTRICT
);

CREATE TABLE comments (
    id          SERIAL     PRIMARY KEY,
    content     TEXT       NOT NULL CHECK (length(trim(content)) > 0),
    created_at  TIMESTAMP  NOT NULL DEFAULT NOW(),
    user_id     INT        NOT NULL REFERENCES users(id)    ON DELETE CASCADE,
    article_id  INT        NOT NULL REFERENCES articles(id) ON DELETE CASCADE
);

-- -------------------------------------------------------------
--  Messages du formulaire de contact (visiteurs non connectés)
-- -------------------------------------------------------------
CREATE TABLE contact_messages (
    id       SERIAL        PRIMARY KEY,
    name     VARCHAR(100)  NOT NULL,
    email    VARCHAR(255)  NOT NULL,
    subject  VARCHAR(150),
    message  TEXT          NOT NULL,
    sent_at  TIMESTAMP     NOT NULL DEFAULT NOW()
);

-- -------------------------------------------------------------
--  Index sur les clés étrangères (PostgreSQL ne les crée pas seul)
-- -------------------------------------------------------------
CREATE INDEX idx_users_plan            ON users(plan_id);
CREATE INDEX idx_trainings_coach       ON trainings(coach_id);
CREATE INDEX idx_trainings_start       ON trainings(start_at);
CREATE INDEX idx_reservations_training ON reservations(training_id);
CREATE INDEX idx_articles_author       ON articles(author_id);
CREATE INDEX idx_articles_category     ON articles(category_id);
CREATE INDEX idx_comments_article      ON comments(article_id);
CREATE INDEX idx_comments_user         ON comments(user_id);

-- =============================================================
--  DONNÉES DE TEST
-- =============================================================

-- -------------------------------------------------------------
--  Abonnements
-- -------------------------------------------------------------
INSERT INTO plans (name, price, duration_months, description) VALUES
('Mensuel',     35.00,  1, 'Accès illimité aux entraînements pendant 1 mois.'),
('Trimestriel', 95.00,  3, 'Accès illimité pendant 3 mois.'),
('Annuel',     320.00, 12, 'Accès illimité pendant 1 an + licence fédérale incluse.');

-- -------------------------------------------------------------
--  Utilisateurs (1 admin + 4 adhérents)
-- -------------------------------------------------------------
INSERT INTO users (lastname, firstname, email, password_hash, role, discipline, weight_category, plan_id) VALUES
('Admin',    'Club',    'admin@sambo-club.fr',      '$2a$10$We4eW7CXFBNg/K2IlrR5UeJ72mfhDIEKVUKuoKeRArmSnY7bwaL0e', 'admin',  NULL,      NULL,   NULL),
('Martin',   'Lucas',   'lucas.martin@mail.fr',     '$2a$10$We4eW7CXFBNg/K2IlrR5UeJ72mfhDIEKVUKuoKeRArmSnY7bwaL0e', 'member', 'sportif', '-74kg', 3),
('Bernard',  'Inès',    'ines.bernard@mail.fr',     '$2a$10$We4eW7CXFBNg/K2IlrR5UeJ72mfhDIEKVUKuoKeRArmSnY7bwaL0e', 'member', 'sportif', '-59kg', 1),
('Diallo',   'Moussa',  'moussa.diallo@mail.fr',    '$2a$10$We4eW7CXFBNg/K2IlrR5UeJ72mfhDIEKVUKuoKeRArmSnY7bwaL0e', 'member', 'combat',  '-90kg', 2),
('Petit',    'Camille', 'camille.petit@mail.fr',    '$2a$10$We4eW7CXFBNg/K2IlrR5UeJ72mfhDIEKVUKuoKeRArmSnY7bwaL0e', 'member', NULL,      NULL,   NULL);

-- -------------------------------------------------------------
--  Entraîneurs
-- -------------------------------------------------------------
INSERT INTO coaches (lastname, firstname, grade, speciality, bio, photo_url) VALUES
('Volkov',  'Dmitri', 'Maître de sport', 'Sambo combat',
 'Ancien compétiteur international, il encadre le groupe combat depuis 10 ans.', '/images/coaches/volkov.jpg'),
('Moreau',  'Sarah',  'BPJEPS Sports de combat', 'Sambo sportif',
 'Médaillée aux championnats de France, spécialiste des projections et des clés de jambe.', '/images/coaches/moreau.jpg'),
('Lefèvre', 'Karim',  'Ceinture noire judo 3e dan', 'Débutants et enfants',
 'Pédagogue reconnu, il accueille les nouveaux adhérents et les plus jeunes.', '/images/coaches/lefevre.jpg');

-- -------------------------------------------------------------
--  Séances (dates relatives à aujourd'hui pour rester "à venir")
-- -------------------------------------------------------------
INSERT INTO trainings (title, discipline, start_at, end_at, capacity, level, coach_id) VALUES
('Sambo sportif - Projections',   'sportif', date_trunc('day', NOW()) + INTERVAL '1 day 19 hours',  date_trunc('day', NOW()) + INTERVAL '1 day 20 hours 30 minutes', 20, 'tous niveaux', 2),
('Sambo combat - Frappes et sol', 'combat',  date_trunc('day', NOW()) + INTERVAL '2 days 19 hours', date_trunc('day', NOW()) + INTERVAL '2 days 21 hours',            12, 'confirmé',     1),
('Initiation débutants',          'sportif', date_trunc('day', NOW()) + INTERVAL '3 days 18 hours', date_trunc('day', NOW()) + INTERVAL '3 days 19 hours',            15, 'débutant',     3),
('Sambo sportif - Clés de jambe', 'sportif', date_trunc('day', NOW()) + INTERVAL '5 days 10 hours', date_trunc('day', NOW()) + INTERVAL '5 days 11 hours 30 minutes', 20, 'intermédiaire', 2),
('Sambo combat - Sparring',       'combat',  date_trunc('day', NOW()) + INTERVAL '6 days 19 hours', date_trunc('day', NOW()) + INTERVAL '6 days 21 hours',             2, 'confirmé',     1),
-- séance passée (pour tester l'historique et l'interdiction d'annuler)
('Sambo sportif - Projections',   'sportif', date_trunc('day', NOW()) - INTERVAL '6 days' + INTERVAL '19 hours', date_trunc('day', NOW()) - INTERVAL '6 days' + INTERVAL '20 hours 30 minutes', 20, 'tous niveaux', 2);

-- -------------------------------------------------------------
--  Réservations
--  La séance 5 (capacité 2) est complète : utile pour tester US13
-- -------------------------------------------------------------
INSERT INTO reservations (user_id, training_id, status) VALUES
(2, 1, 'confirmed'),
(3, 1, 'confirmed'),
(4, 2, 'confirmed'),
(3, 3, 'cancelled'),
(2, 5, 'confirmed'),
(4, 5, 'confirmed'),
(2, 6, 'confirmed');

-- -------------------------------------------------------------
--  Blog
-- -------------------------------------------------------------
INSERT INTO categories (name) VALUES
('Actualités'),
('Résultats'),
('Conseils débutants'),
('Disciplines');

INSERT INTO articles (title, content, image_url, published_at, author_id, category_id) VALUES
('Reprise des cours de la saison',
 'Les entraînements reprennent avec un nouveau créneau le samedi matin pour le sambo sportif.',
 '/images/articles/reprise.jpg', NOW() - INTERVAL '20 days', 1, 1),
('Trois médailles au championnat régional',
 'Lucas, Inès et Moussa montent sur le podium. Bravo à eux et à leurs entraîneurs !',
 '/images/articles/regional.jpg', NOW() - INTERVAL '10 days', 1, 2),
('Bien préparer sa première séance',
 'Tenue, hydratation, échauffement : tout ce qu''il faut savoir avant de monter sur le tapis.',
 NULL, NOW() - INTERVAL '5 days', 1, 3),
('Sambo sportif ou sambo combat ?',
 'Le sambo sportif se concentre sur les projections et les clés de jambe ; le sambo combat ajoute les frappes.',
 '/images/articles/disciplines.jpg', NOW() - INTERVAL '2 days', 1, 4),
('Stage d''été (brouillon)',
 'Article non publié pour tester l''affichage côté admin.',
 NULL, NULL, 1, 1);

INSERT INTO comments (content, user_id, article_id) VALUES
('Super nouvelle pour le créneau du samedi !', 3, 1),
('Merci aux coachs pour la préparation.',      2, 2),
('Félicitations à tous les trois !',           5, 2),
('Article très utile pour moi qui débute.',    5, 3);

-- -------------------------------------------------------------
--  Messages de contact
-- -------------------------------------------------------------
INSERT INTO contact_messages (name, email, subject, message) VALUES
('Julie Roux',   'julie.roux@mail.fr',   'Cours enfants', 'Bonjour, proposez-vous des cours pour un enfant de 10 ans ?'),
('Thomas Garnier', 'thomas.g@mail.fr',   'Séance d''essai', 'Est-il possible de faire une séance d''essai gratuite ?');