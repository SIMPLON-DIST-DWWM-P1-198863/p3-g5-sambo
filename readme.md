# frontoffice
 
- `npm create vite@latest frontoffice`
- vider les fichiers inutiles
 
## Styles globaux
 
Deux fichiers CSS, dans `frontoffice/src/styles`, s'appliquent à tout le site :
 
| Fichier | Rôle |
| --- | --- |
| [`reset.css`](frontoffice/src/styles/reset.css) | Retire les styles par défaut du navigateur : marges, puces des listes, soulignement des liens, police des champs et des boutons |
| [`variables.css`](frontoffice/src/styles/variables.css) | Charte graphique : polices Google Fonts, couleurs, tailles, espacements, grille et bordures, puis styles de base de `body`, `h1`, `h2` et `h3` |
 
Ils sont importés dans `frontoffice/src/main.tsx`, avant `App`, pour que les styles des composants passent après :
 
```tsx
import "./styles/reset.css";
import "./styles/variables.css";
import App from "./App.tsx";
```
 
L'ordre compte : `variables.css` vient après `reset.css`, car il redéfinit l'interligne du `body`.
 
Dans les composants, utiliser les variables plutôt que des valeurs écrites en dur, et de préférence les couleurs par rôle (`--color-primary`) plutôt que par teinte (`--color-blue`) :
 
```css
.button {
  padding: var(--space-sm) var(--space-md);
  border-radius: var(--radius);
  color: var(--color-white);
  background-color: var(--color-primary);
}
 
.button:hover {
  background-color: var(--color-primary-hover);
}
```
 
Les tailles de titres et la grille s'adaptent à l'écran :
 
| Écran | Largeur | Colonnes | Marges | `h1` |
| --- | --- | --- | --- | --- |
| Bureau | à partir de 1200 px | 12 | 120 px | 56 px |
| Tablette | de 768 à 1199 px | 12 | 40 px | 56 px |
| Mobile | moins de 768 px | 4 | 20 px | 40 px |

[# backoffice]

# api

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

# Conception
 
## Zoning
 
Organisation des grandes zones de chaque page : [`docs/zoning`](docs/zoning)
 
<!-- images du zoning ici -->
 
## Wireframes
 
Structure détaillée des pages, sans les couleurs ni les visuels : [`docs/wireframe`](docs/wireframe)
 
<!-- images des wireframes ici -->
 
## Charte graphique
 
Maquettée sur Penpot : [`docs/graphic_charter`](docs/graphic_charter)
 
<!-- images de la charte ici -->
 
| Élément | Valeur | Utilisation |
| --- | --- | --- |
| Bleu veste | `#1f3f94` | Boutons, liens, sambo sportif |
| Rouge veste | `#c3272b` | Logo, sambo combat, suppression |
| Nuit | `#121a2e` | Titres et textes |
| Gris fond | `#f3f5f9` | Fond de section |
| Blanc | `#ffffff` | Fond de page |
| Barlow Condensed | 600, 700 | Titres |
| Barlow | 400, 500, 600 | Textes |
 
Les couleurs, tailles et espacements sont définis dans [`variables.css`](frontoffice/src/styles/variables.css).
 
# Structure du projet
 
```
p3-g5-sambo/
├── api/            API Express et TypeScript
├── data/           script SQL de la base (tables et données de test)
├── docs/           zoning, wireframes et charte graphique
├── frontoffice/    site React, Vite et TypeScript
└── readme.md
```
 
# Installation
 
## Prérequis
 
- Node.js et npm
- PostgreSQL (développé avec la version 17)
- Git
 
## 1. Récupérer le projet
 
```bash
git clone git@github.com:SIMPLON-DIST-DWWM-P1-198863/p3-g5-sambo.git
cd p3-g5-sambo
```
 
## 2. Créer la base de données
 
Se connecter avec l'administrateur PostgreSQL :
 
```bash
psql -U postgres
```
 
Puis créer l'utilisateur et la base (`\password` demande le mot de passe à choisir) :
 
```sql
CREATE ROLE sambo_club_user WITH LOGIN;
\password sambo_club_user
CREATE DATABASE sambo_club OWNER sambo_club_user;
\q
```
 
Créer les tables et insérer les données de test, depuis la racine du projet :
 
```bash
psql -U sambo_club_user -d sambo_club -v ON_ERROR_STOP=1 -1 -f data/schema.sql
```
 
Sous Windows, définir d'abord l'encodage pour éviter les problèmes d'accents :
 
- PowerShell : `$env:PGCLIENTENCODING = "UTF8"`
- Git Bash : `export PGCLIENTENCODING=UTF8`
 
>  `schema.sql` supprime puis recrée toutes les tables : le relancer efface les données existantes.
 
## 3. Lancer l'API
 
```bash
cd api
npm install
```
 
Copier `.env.sample` vers `.env`, puis renseigner `DB_PASSWORD` :
 
| Variable | Valeur en local |
| --- | --- |
| `API_PORT` | `3000` |
| `DB_HOST` | `localhost` |
| `DB_PORT` | `5432` |
| `DB_DATABASE` | `sambo_club` |
| `DB_USER` | `sambo_club_user` |
| `DB_PASSWORD` | mot de passe choisi à l'étape 2 |
 
```bash
npx tsx src/index.ts
```
 
L'API répond sur http://localhost:3000.
 
## 4. Lancer le site
 
Dans un second terminal, depuis la racine du projet :
 
```bash
cd frontoffice
npm install
```
 
Copier `.env.sample` vers `.env` :
 
| Variable | Valeur en local |
| --- | --- |
| `VITE_API_URL` | `http://localhost:3000` |
 
```bash
npm run dev
```
 
Le site est accessible sur http://localhost:5173.
