---
title: Introduction à SQL
sub_title: "Cours 5 — CTE, Vues & Bases distantes"
author: Kevin Michoud
theme:
  name: light
  override:
    default:
      margin:
        percent: 4
options:
  end_slide_shorthand: true
---

# Rappel

**Cours 1** — Interroger (`SELECT`, `WHERE`, `ORDER BY`, …)

**Cours 2** — Relier (`JOIN`, clés étrangères, relations)

**Cours 3** — Concevoir (`CREATE TABLE`, types, contraintes)

**Cours 4** — Écrire (`INSERT`, `UPDATE`, `DELETE`, triggers)

**Aujourd'hui** — CTE, Vues, et bases de données distantes

---

# Plan du cours

1. **CTE** — Common Table Expressions
2. **Vues** — Requêtes sauvegardées
3. **Bases distantes** — Se connecter à un serveur
4. **TP** — Pratique sur une vraie base partagée

---

# CTE — C'est quoi ?

Une **CTE** (Common Table Expression) est une sous-requête **nommée** et **temporaire**.

Elle existe uniquement le temps de la requête.

Pourquoi ? Pour rendre les requêtes complexes **lisibles**.

---

# Notre base de démo

Ouvrez `demo_cte.db` dans DB Browser. Trois tables :

```
departements : id, nom
employes     : id, prenom, nom, id_departement, salaire
ventes       : id, id_employe, montant, date_vente
```

8 employés, 3 départements, 13 ventes.

```bash +exec
sqlite3 -header -column demo_cte.db "SELECT * FROM employes;"
```

---

13 ventes

```bash +exec
sqlite3 -header -column demo_cte.db "SELECT * FROM ventes;"
```

---

# CTE — Syntaxe

```sql
WITH nom_cte AS (
    SELECT ...
)
SELECT * FROM nom_cte;
```

On définit la CTE avec `WITH ... AS (...)`,
puis on l'utilise comme une table normale.

---

# CTE — Sans CTE (sous-requête)

Total des ventes par employé, avec le nom :

```bash +exec
sqlite3 -header -column demo_cte.db "
SELECT prenom, nom, total
FROM (
    SELECT id_employe, SUM(montant) AS total
    FROM ventes
    GROUP BY id_employe
) sub
JOIN employes e ON e.id = sub.id_employe
ORDER BY total DESC;
"
```

Ça marche... mais la sous-requête imbriquée est vite illisible.

---

# CTE — Même requête, plus claire

```bash +exec
sqlite3 -header -column demo_cte.db "
WITH totaux AS (
    SELECT id_employe, SUM(montant) AS total
    FROM ventes
    GROUP BY id_employe
)
SELECT e.prenom, e.nom, t.total
FROM totaux t
JOIN employes e ON e.id = t.id_employe
ORDER BY t.total DESC;
"
```

On lit de haut en bas :

1. D'abord on calcule les totaux
2. Puis on joint et on affiche

---

# CTE — Plusieurs CTE

On peut chaîner plusieurs CTE, séparées par des virgules :

```bash +exec
sqlite3 -header -column demo_cte.db "
WITH total_ventes AS (
    SELECT id_employe, SUM(montant) AS total
    FROM ventes
    GROUP BY id_employe
),
top_vendeurs AS (
    SELECT e.prenom, e.nom, d.nom AS dept, tv.total
    FROM total_ventes tv
    JOIN employes e ON e.id = tv.id_employe
    JOIN departements d ON d.id = e.id_departement
    WHERE tv.total > 2000
)
SELECT * FROM top_vendeurs ORDER BY total DESC;
SELECT * FROM moyenne_dept;
"
```

Chaque CTE peut utiliser les précédentes.

---

# CTE — Meilleur vendeur par département

```bash +exec
sqlite3 -header -column demo_cte.db "
WITH totaux AS (
    SELECT id_employe, SUM(montant) AS total
    FROM ventes
    GROUP BY id_employe
)
SELECT d.nom AS departement, e.prenom, e.nom, t.total
FROM totaux t
JOIN employes e ON e.id = t.id_employe
JOIN departements d ON d.id = e.id_departement
ORDER BY d.nom, t.total DESC;
"
```

La CTE fait le calcul lourd, le `SELECT` final assemble.

---

# CTE — À retenir

- `WITH ... AS (...)` avant le `SELECT`
- La CTE **n'existe pas** après la requête
- Plusieurs CTE possibles, séparées par `,`
- Plus lisible qu'une sous-requête imbriquée
- Pas de gain de performance, juste de la **clarté**

---

# Vues — C'est quoi ?

Une **vue** est une requête **sauvegardée** dans la base.

Elle se comporte comme une **table virtuelle**.

À chaque `SELECT` sur la vue, la requête est **réexécutée**.

---

# Vues — Syntaxe

Créer :

```sql
CREATE VIEW ma_vue AS
    SELECT ...;
```

Utiliser (comme une table) :

```sql
SELECT * FROM ma_vue;
```

Supprimer :

```sql
DROP VIEW ma_vue;
```

---

# Vues — Exemple

```bash +exec
sqlite3 -header -column demo_cte.db "
CREATE VIEW IF NOT EXISTS vue_equipe_ventes AS
SELECT
    e.prenom, e.nom,
    d.nom AS departement,
    e.salaire
FROM employes e
JOIN departements d ON d.id = e.id_departement;
SELECT * FROM vue_equipe_ventes;
"
```

Plus besoin de réécrire la jointure à chaque fois.

---

# Vues — Avec une CTE dedans

On peut combiner CTE et vue :

```bash +exec
sqlite3 -header -column demo_cte.db "
CREATE VIEW IF NOT EXISTS vue_classement_vendeurs AS
WITH totaux AS (
    SELECT id_employe, SUM(montant) AS total_ventes
    FROM ventes
    GROUP BY id_employe
)
SELECT e.prenom, e.nom, d.nom AS departement, t.total_ventes
FROM totaux t
JOIN employes e ON e.id = t.id_employe
JOIN departements d ON d.id = e.id_departement
ORDER BY t.total_ventes DESC;
SELECT * FROM vue_classement_vendeurs;
"

```

La CTE est recalculée à chaque appel de la vue.

---

# Vues — À quoi ça sert ?

- **Simplifier** : une jointure complexe devient un simple `SELECT *`
- **Réutiliser** : la même requête accessible par tout le monde
- **Sécuriser** : on peut donner accès à une vue sans donner accès aux tables
- **Abstraire** : les utilisateurs n'ont pas besoin de connaître le schéma

---

# Vues — À retenir

- `CREATE VIEW` sauvegarde la requête, pas les données
- La vue est recalculée à chaque appel
- On peut y mettre des `JOIN`, `GROUP BY`, CTE...
- `DROP VIEW` pour la supprimer
- Ce n'est **pas** une table : on ne peut pas `INSERT` dedans (en général)

---

# CTE vs Vue — Résumé

|                  | CTE                   | Vue                |
| ---------------- | --------------------- | ------------------ |
| **Durée de vie** | Une seule requête     | Permanente         |
| **Stockée**      | Non                   | Oui (dans la base) |
| **Réutilisable** | Non                   | Oui                |
| **Syntaxe**      | `WITH ... AS`         | `CREATE VIEW`      |
| **Usage**        | Clarifier une requête | Simplifier l'accès |

---

# Bases de données distantes

Jusqu'ici : **SQLite**, un fichier local sur votre machine.

En entreprise : la base est sur un **serveur**.

Plusieurs utilisateurs s'y connectent **en même temps**.

---

# Local vs Distant

|                      | SQLite                     | MySQL / MariaDB / PostgreSQL |
| -------------------- | -------------------------- | ---------------------------- |
| **Où**               | Fichier `.db` sur votre PC | Serveur distant              |
| **Utilisateurs**     | 1 seul                     | Plusieurs simultanés         |
| **Accès**            | Terminal / DB Browser      | Client SQL / Interface web   |
| **Authentification** | Aucune                     | Login + mot de passe         |
| **Réseau**           | Non                        | Oui                          |

---

# phpMyAdmin

**phpMyAdmin** = interface web pour gérer MySQL / MariaDB.

Comme DB Browser, mais dans un navigateur, et connecté à un serveur.

---

# phpMyAdmin — Les onglets

Au niveau de la **base** :

- **Structure** : liste des tables (= `SHOW TABLES`)
- **SQL** : écrire des requêtes (c'est là qu'on travaille)
- **Rechercher** : formulaire de recherche
- **Exporter / Importer** : sauvegarder ou charger des données

Au niveau d'une **table** :

- **Parcourir** : voir les données (= `SELECT *`)
- **Structure** : colonnes et types (= `DESCRIBE`)
- **Insérer** : formulaire pour ajouter une ligne

---

# phpMyAdmin — L'onglet SQL

C'est votre éditeur de requêtes.

On écrit du SQL, on clique **Exécuter**, on voit le résultat.

Exactement comme le terminal SQLite,
mais dans le navigateur.

On pourrait tout faire via les boutons...
mais on écrit le SQL pour **apprendre** et **comprendre**.

---

# Différences MySQL vs SQLite

Quelques petites différences de syntaxe :

|                         | SQLite              | MySQL / MariaDB     |
| ----------------------- | ------------------- | ------------------- |
| `PRAGMA foreign_keys`   | Nécessaire          | Pas besoin (activé) |
| Guillemets identifiants | `"table"`           | \`table\`           |
| `AUTOINCREMENT`         | Implicite           | `AUTO_INCREMENT`    |
| Types stricts           | Non (typage souple) | Oui                 |
| `SHOW TABLES`           | `.tables`           | `SHOW TABLES;`      |
| `DESCRIBE`              | `.schema table`     | `DESCRIBE table;`   |

Le SQL standard (`SELECT`, `JOIN`, `WHERE`...) reste le même.

---

# Base partagée — Attention

Quand vous êtes plusieurs sur la même base :

- Vos `INSERT` sont visibles par **tout le monde**
- Vos `UPDATE` modifient les données **pour tout le monde**
- Vos `DELETE` suppriment **pour tout le monde**

→ Soyez prudents avec les requêtes d'écriture !

---

# ACID — Les garanties d'une base de données

Quand plusieurs personnes utilisent la même base,
comment éviter le chaos ?

Les bases de données sérieuses (MySQL, PostgreSQL)
garantissent **4 propriétés** : **ACID**.

---

# A — Atomicité

Une transaction est **tout ou rien**.

Si vous faites un virement bancaire :

1. Retirer 100€ du compte A
2. Ajouter 100€ au compte B

Si l'étape 2 échoue, l'étape 1 est **annulée**.
Pas de demi-transaction.

---

# C — Cohérence (Consistency)

La base passe d'un **état valide** à un autre **état valide**.

Les contraintes (`NOT NULL`, `FOREIGN KEY`, `CHECK`)
sont toujours respectées.

Si une transaction viole une contrainte → elle est annulée.

---

# I — Isolation

Deux utilisateurs modifient la base **en même temps**.

Exemple : Alice et Bob lisent le stock d'un produit (10 unités).
Alice en retire 3, Bob en retire 5.

**Sans isolation** : les deux lisent 10, Alice écrit 7, Bob écrit 5.
→ On a perdu le retrait d'Alice.

**Avec isolation** : la base traite les transactions **une par une**.
Alice : 10 → 7, puis Bob : 7 → 2. Résultat correct.

---

# D — Durabilité

Une fois qu'une transaction est **validée** (commit),
les données sont **sauvegardées** de manière permanente.

Même en cas de coupure de courant.

---

# ACID — Résumé

| Lettre | Propriété  | En un mot           |
| ------ | ---------- | ------------------- |
| **A**  | Atomicité  | Tout ou rien        |
| **C**  | Cohérence  | Toujours valide     |
| **I**  | Isolation  | Pas d'interférence  |
| **D**  | Durabilité | Sauvegarde garantie |

SQLite : ACID en mode mono-utilisateur.
MySQL / PostgreSQL : ACID **même avec des centaines d'utilisateurs**.

C'est pour ça qu'on utilise un serveur de base de données.

---

# C'est parti pour le TP

Connectez-vous à :

```
https://beta-seed.unistra.fr/phpmyadmin/
```

**Identifiant** : votre prénom (minuscules, sans espaces ni apostrophes)

**Mot de passe** : `2026-04-02`

Base de données : `notation`

---
