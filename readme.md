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
