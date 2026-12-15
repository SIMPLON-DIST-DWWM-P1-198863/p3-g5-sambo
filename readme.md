# ✅ frontoffice

- `npm create vite@latest frontoffice`
- vider les fichiers inutiles

[# backoffice]

# ✅ api

- `git clone git@github.com:LoicBrassart/dwwm-ts-backend-express-template.git api`
- supprimer `api/.git`
- remplacer la route mock par un accès à la bdd
- remplir le fichier `.env`
- mettre en place la bdd

# database

## MCD
 
<img width="836" height="672" alt="MCD" src="https://github.com/user-attachments/assets/b89caf49-d15e-4e32-9f3a-f9fff00d552b" />

 
| Association | Entité A | Card. | Entité B | Card. |
| --- | --- | --- | --- | --- |
| SOUSCRIRE | UTILISATEUR | 0,1 | ABONNEMENT | 0,N |
| RESERVER (`date_reservation`, `statut`) | UTILISATEUR | 0,N | ENTRAINEMENT | 0,N |
| ANIMER | ENTRAINEUR | 0,N | ENTRAINEMENT | 1,1 |
| REDIGER | UTILISATEUR | 0,N | ARTICLE | 1,1 |
| APPARTENIR | ARTICLE | 1,1 | CATEGORIE | 0,N |
| ECRIRE | UTILISATEUR | 0,N | COMMENTAIRE | 1,1 |
| CONCERNER | COMMENTAIRE | 1,1 | ARTICLE | 0,N |
 
`MESSAGE_CONTACT` est une entité indépendante : le formulaire de contact ne demande pas de compte.
 
## MLD
 
<img width="814" height="672" alt="MLD" src="https://github.com/user-attachments/assets/7c5645e2-3865-49d0-a4c2-d7618f0fd366" />
 
Clé primaire : `id` dans chaque table. Clé étrangère : `#`.
 
- **plans** (`id`, name, price, duration_months, description)
- **users** (`id`, lastname, firstname, email, password_hash, role, discipline, weight_category, created_at, `#plan_id` → plans)
- **coaches** (`id`, lastname, firstname, grade, speciality, bio, photo_url)
- **trainings** (`id`, title, discipline, start_at, end_at, capacity, level, `#coach_id` → coaches)
- **reservations** (`id`, reserved_at, status, `#user_id` → users, `#training_id` → trainings)
- **categories** (`id`, name)
- **articles** (`id`, title, content, image_url, published_at, `#author_id` → users, `#category_id` → categories)
- **comments** (`id`, content, created_at, `#user_id` → users, `#article_id` → articles)
- **contact_messages** (`id`, name, email, subject, message, sent_at)
 
### Contraintes
 
- `users.email` est unique
- `users.plan_id` peut être `NULL` (cardinalité 0,1) ; les autres clés étrangères sont obligatoires
- `reservations` : le couple (`user_id`, `training_id`) est unique, un membre ne réserve qu'une fois la même séance
- `role` : `member` ou `admin`
- `discipline` : `sportif` ou `combat`

# MPD - Club de Sambo (PostgreSQL)

Modèle Physique de Données : 9 tables, avec types PostgreSQL, clés et contraintes.
Le script correspondant est
<img width="3240" height="2440" alt="MPD" src="https://github.com/user-attachments/assets/805f795a-0266-4521-97a2-f5be4a17436b" />


```mermaid
erDiagram
    plans |o--o{ users : "plan_id"
    users ||--o{ reservations : "user_id"
    trainings ||--o{ reservations : "training_id"
    coaches ||--o{ trainings : "coach_id"
    users ||--o{ articles : "author_id"
    categories ||--o{ articles : "category_id"
    users ||--o{ comments : "user_id"
    articles ||--o{ comments : "article_id"

    plans {
        SERIAL id PK
        VARCHAR(50) name "NOT NULL"
        NUMERIC price "(6,2) NOT NULL, >= 0"
        SMALLINT duration_months "NOT NULL, > 0"
        TEXT description
    }
    users {
        SERIAL id PK
        VARCHAR(50) lastname "NOT NULL"
        VARCHAR(50) firstname "NOT NULL"
        VARCHAR(255) email UK "NOT NULL"
        VARCHAR(255) password_hash "NOT NULL, hash bcrypt"
        VARCHAR(10) role "NOT NULL, member ou admin"
        VARCHAR(10) discipline "sportif ou combat"
        VARCHAR(10) weight_category
        TIMESTAMP created_at "DEFAULT NOW()"
        INT plan_id FK "ON DELETE SET NULL"
    }
    coaches {
        SERIAL id PK
        VARCHAR(50) lastname "NOT NULL"
        VARCHAR(50) firstname "NOT NULL"
        VARCHAR(50) grade
        VARCHAR(100) speciality
        TEXT bio
        VARCHAR(255) photo_url
    }
    trainings {
        SERIAL id PK
        VARCHAR(100) title "NOT NULL"
        VARCHAR(10) discipline "NOT NULL, sportif ou combat"
        TIMESTAMP start_at "NOT NULL"
        TIMESTAMP end_at "NOT NULL, > start_at"
        SMALLINT capacity "NOT NULL, > 0"
        VARCHAR(20) level
        INT coach_id FK "NOT NULL, ON DELETE RESTRICT"
    }
    reservations {
        SERIAL id PK
        TIMESTAMP reserved_at "DEFAULT NOW()"
        VARCHAR(10) status "confirmed ou cancelled"
        INT user_id FK "NOT NULL, ON DELETE CASCADE"
        INT training_id FK "NOT NULL, ON DELETE CASCADE"
    }
    categories {
        SERIAL id PK
        VARCHAR(50) name UK "NOT NULL"
    }
    articles {
        SERIAL id PK
        VARCHAR(200) title "NOT NULL"
        TEXT content "NOT NULL"
        VARCHAR(255) image_url
        TIMESTAMP published_at "NULL = brouillon"
        INT author_id FK "NOT NULL, ON DELETE RESTRICT"
        INT category_id FK "NOT NULL, ON DELETE RESTRICT"
    }
    comments {
        SERIAL id PK
        TEXT content "NOT NULL"
        TIMESTAMP created_at "DEFAULT NOW()"
        INT user_id FK "NOT NULL, ON DELETE CASCADE"
        INT article_id FK "NOT NULL, ON DELETE CASCADE"
    }
    contact_messages {
        SERIAL id PK
        VARCHAR(100) name "NOT NULL"
        VARCHAR(255) email "NOT NULL"
        VARCHAR(150) subject
        TEXT message "NOT NULL"
        TIMESTAMP sent_at "DEFAULT NOW()"
    }
```

## Contraintes principales

| Contrainte | Table | Rôle |
|---|---|---|
| `UNIQUE (email)` | users | Un seul compte par adresse email |
| `UNIQUE (user_id, training_id)` | reservations | Impossible de réserver deux fois la même séance |
| `CHECK (role IN ('member','admin'))` | users | Rôles autorisés |
| `CHECK (discipline IN ('sportif','combat'))` | users, trainings | Disciplines autorisées |
| `CHECK (capacity > 0)` | trainings | Une séance a au moins une place |
| `CHECK (end_at > start_at)` | trainings | La fin est après le début |
| `CHECK (status IN ('confirmed','cancelled'))` | reservations | Statuts autorisés |

## Règles de suppression (ON DELETE)

| Règle | Clés étrangères | Effet quand on supprime la ligne parent |
|---|---|---|
| `CASCADE` | reservations, comments | Les lignes liées sont supprimées avec |
| `SET NULL` | users.plan_id | L'utilisateur reste, sans abonnement |
| `RESTRICT` | trainings.coach_id, articles.author_id, articles.category_id | La suppression est refusée tant qu'il reste des lignes liées |

## Choix de types

- `SERIAL` : identifiant généré automatiquement.
- `NUMERIC(6,2)` pour les prix : montant exact, sans erreur d'arrondi.
- `VARCHAR(n)` quand une longueur maximale a du sens (nom, email), `TEXT` pour les contenus longs (article, bio, message).
- `password_hash` : seul le hash bcrypt est stocké, jamais le mot de passe en clair.
