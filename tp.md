# TP SQL

## Base de donnees distante, CTE et Vues

_Avril 2026_

---

## Partie 1 : Se connecter a la base distante

Jusqu'ici, vous avez travaille avec des bases de donnees locales (sur votre propre machine). Aujourd'hui, vous allez vous connecter a une base de donnees hebergee sur un serveur distant. C'est comme cela que ca fonctionne en entreprise : la base est sur un serveur, et plusieurs utilisateurs s'y connectent en meme temps.

**Connexion :** Ouvrez votre navigateur et allez sur :

```
https://beta-seed.unistra.fr/phpmyadmin/
```

**Identifiant :** votre prenom (en minuscules, sans espaces ni apostrophes)

**Mot de passe :** `2026-04-02`

Une fois connecte, selectionnez la base de donnees :

```
notation
```

> **Important :** Vous partagez tous la meme base. Vos modifications seront visibles par tout le monde. Soyez prudents !

### Qu'est-ce que phpMyAdmin ?

phpMyAdmin est une interface web qui permet de gerer une base de donnees MySQL/MariaDB depuis un navigateur, sans avoir besoin d'un terminal. En entreprise, on utilise souvent ce genre d'outil pour administrer les bases de donnees.

Une fois connecte et apres avoir selectionne la base `notation`, vous verrez plusieurs onglets en haut de page :

- **Structure** : affiche la liste des tables, leurs colonnes, types, cles, etc. C'est l'equivalent visuel de `SHOW TABLES` et `DESCRIBE`.
- **SQL** : un editeur de texte ou vous pouvez ecrire et executer des requetes SQL. C'est l'onglet que nous allons utiliser le plus souvent.
- **Rechercher** : permet de faire des recherches dans les tables via un formulaire, sans ecrire de SQL.
- **Inserer** : un formulaire pour ajouter des lignes dans une table, equivalent a un `INSERT INTO` sans ecrire la requete.
- **Exporter / Importer** : pour sauvegarder ou charger des donnees (en SQL, CSV, etc.).

Quand vous cliquez sur une table dans le panneau de gauche, vous accedez a d'autres onglets :

- **Parcourir (Browse)** : affiche le contenu de la table, comme un `SELECT *`. Vous pouvez trier les colonnes en cliquant dessus.
- **Structure** : montre les colonnes de la table, leurs types, et permet de les modifier via l'interface.
- **SQL** : meme editeur, mais pre-cible sur cette table.

> **Pour ce TP**, on va principalement utiliser l'onglet **SQL** pour ecrire nos requetes a la main. Mais gardez en tete que beaucoup d'operations (inserer une ligne, voir le contenu d'une table, modifier une colonne) peuvent aussi se faire via les boutons de l'interface. L'avantage du SQL : c'est reproductible, precis, et ca marche partout, pas seulement dans phpMyAdmin.

---

## Partie 2 : Decouvrir la base

Avant de modifier quoi que ce soit, prenons le temps d'explorer ce qui existe deja.

**1.** Affichez la liste de toutes les tables de la base.

```sql
SHOW TABLES;
```

**2.** Regardez la structure de la table `etudiants`.

```sql
DESCRIBE etudiants;
```

**3.** Faites la meme chose pour les tables `cours`, `inscriptions`, et `notes`.

_Indice : Utilisez DESCRIBE pour chacune._

**4.** Affichez tous les cours disponibles.

```sql
SELECT * FROM cours;
```

**5.** Affichez la liste de tous les etudiants deja inscrits.

```sql
SELECT * FROM etudiants;
```

**6.** Combien y a-t-il d'etudiants dans la base ?

_Indice : Utilisez COUNT(\*)._

---

## Partie 3 : Vous inscrire

Maintenant, ajoutez-vous dans la base en tant qu'etudiant.

**7.** Inserez-vous dans la table `etudiants`.

```sql
INSERT INTO etudiants (nom, prenom, email)
VALUES ('VotreNom', 'VotrePrenom', 'votre.email@etu.unistra.fr');
```

**8.** Verifiez que vous apparaissez bien dans la table.

```sql
SELECT * FROM etudiants WHERE prenom = 'VotrePrenom';
```

**9.** Notez votre `id`, vous en aurez besoin. Inscrivez-vous a 2 cours de votre choix.

_Indice : Regardez d'abord les id des cours avec `SELECT _ FROM cours`, puis :\*

```sql
INSERT INTO inscriptions (id_etudiant, id_cours, date_inscription)
VALUES (votre_id, id_du_cours, CURDATE());
```

**10.** Verifiez vos inscriptions.

```sql
SELECT * FROM inscriptions WHERE id_etudiant = votre_id;
```

**11.** Notez les `id` de vos inscriptions. Ajoutez-vous au moins 2 notes par cours (une note d'ecrit et une d'oral par exemple). Les notes vont de 0 a 20.

```sql
INSERT INTO notes (id_inscription, note, type_note, coefficient, date_evaluation)
VALUES (votre_id_inscription, 14.5, 'écrit', 2, CURDATE());
```

_Indice : Les types possibles sont 'écrit', 'oral', et 'partiel'. Inventez des notes realistes !_

**12.** Verifiez que vos notes sont bien enregistrees.

```sql
SELECT * FROM notes WHERE id_inscription IN (vos_id_inscriptions);
```

**13.** Le professeur est genereux : ajoutez 2 points a toutes vos notes. Puis verifiez le resultat.

```sql
UPDATE notes
SET note = note + 2
WHERE id_inscription IN (vos_id_inscriptions);
```

_Attention : une note ne peut pas depasser 20 ! Si besoin, vous pouvez utiliser la fonction LEAST() :_

```sql
UPDATE notes
SET note = LEAST(note + 2, 20)
WHERE id_inscription IN (vos_id_inscriptions);
```

---

## Partie 4 : Requetes de lecture

Ecrivez les requetes suivantes. Vous pouvez les tester dans l'onglet SQL de phpMyAdmin.

**14.** Affichez le nom et prenom de tous les etudiants, tries par nom.

_Indice : SELECT ... FROM ... ORDER BY ..._

**15.** Affichez le nombre d'etudiants inscrits dans chaque cours (nom du cours + nombre).

_Indice : Jointure entre inscriptions et cours, puis GROUP BY._

**16.** Affichez tous les etudiants qui sont inscrits au cours de votre choix (avec le nom du cours dans le resultat).

_Indice : Jointure entre etudiants, inscriptions et cours._

**17.** Affichez les etudiants qui ne sont inscrits a aucun cours.

_Indice : LEFT JOIN ... WHERE ... IS NULL_

---

## Partie 5 : Les CTE (Common Table Expressions)

Une CTE (Common Table Expression) permet de definir une sous-requete temporaire, nommee, que l'on peut reutiliser dans la requete principale. C'est plus lisible qu'une sous-requete imbriquee.

**Syntaxe :**

```sql
WITH nom_cte AS (
    SELECT ...
)
SELECT * FROM nom_cte;
```

**18.** Creez une CTE qui donne le nombre d'inscriptions par etudiant, puis affichez uniquement les etudiants qui ont 2 inscriptions ou plus.

_Indice : WITH nb_inscriptions AS (SELECT id_etudiant, COUNT(\*) AS total FROM inscriptions GROUP BY id_etudiant) SELECT ..._

**19.** Creez une CTE qui calcule la moyenne ponderee (par les coefficients) des notes de chaque inscription. Puis affichez le nom de l'etudiant, le cours, et sa moyenne.

_Indice : SUM(note \* coefficient) / SUM(coefficient)_

**20.** En utilisant une CTE, affichez le cours qui a le plus d'inscrits.

---

## Partie 6 : Les Vues

Une vue est une requete sauvegardee qui se comporte comme une table virtuelle. A chaque fois qu'on l'interroge, la requete est reexecutee. C'est utile pour simplifier des requetes complexes et pour controler l'acces aux donnees.

> **Convention de nommage :** Comme vous partagez tous la meme base, prefixez vos vues avec votre prenom pour eviter les conflits. Par exemple : `vue_abla_inscriptions`, `vue_nicolas_moyennes`, etc.

**Syntaxe :**

```sql
CREATE VIEW vue_votre_prenom_nom_vue AS
    SELECT ...;
```

Ensuite on peut l'utiliser comme une table :

```sql
SELECT * FROM vue_votre_prenom_nom_vue;
```

**21.** Creez une vue `vue_votre_prenom_inscriptions_details` qui affiche pour chaque inscription : le prenom et nom de l'etudiant, le nom du cours, et la date d'inscription.

_Indice : Jointure entre etudiants, inscriptions et cours._

**22.** Utilisez votre vue pour afficher toutes les inscriptions triees par nom de cours.

```sql
SELECT * FROM vue_votre_prenom_inscriptions_details ORDER BY nom_cours;
```

**23.** Creez une vue `vue_votre_prenom_moyennes` qui affiche pour chaque etudiant et chaque cours sa moyenne ponderee. Utilisez une CTE a l'interieur de la vue.

_Indice : CREATE VIEW vue_votre_prenom_moyennes AS WITH ... AS (...) SELECT ..._

**24.** A partir de votre vue des moyennes, affichez les etudiants qui ont une moyenne superieure a 12 dans au moins un cours.

**25.** Supprimez une de vos vues.

```sql
DROP VIEW vue_votre_prenom_nom_vue;
```

---

## Bonus

**26.** Creez une vue qui combine CTE et jointures pour afficher un "releve de notes" complet : nom de l'etudiant, cours, chaque note avec son type et coefficient, et la moyenne ponderee du cours.

**27.** Affichez toutes les vues qui existent dans la base. Combien y en a-t-il ?

_Indice : SHOW FULL TABLES WHERE Table_type = 'VIEW';_

---

## Partie 7 : ACID

Les bases de donnees relationnelles garantissent 4 proprietes essentielles, resumees par l'acronyme **ACID** :

- **Atomicite** : une transaction est "tout ou rien". Si une partie echoue, tout est annule.
- **Coherence** : la base passe toujours d'un etat valide a un autre etat valide. Les contraintes sont toujours respectees.
- **Isolation** : les transactions concurrentes ne s'interferent pas. Chaque utilisateur voit un etat coherent.
- **Durabilite** : une fois une transaction validee (commit), les donnees sont sauvegardees de maniere permanente, meme en cas de panne.

C'est pour ces raisons qu'on utilise un serveur de base de donnees (MySQL, PostgreSQL) plutot qu'un simple fichier SQLite quand plusieurs utilisateurs travaillent en meme temps.

**28.** Testez l'atomicite : essayez d'inserer deux lignes dans `etudiants` en une seule requete, dont une avec un email `NULL` (interdit par le schema). Que se passe-t-il ? Les deux lignes sont-elles inserees ?

```sql
INSERT INTO etudiants (nom, prenom, email) VALUES
('Test1', 'Alice', 'alice@test.fr'),
('Test2', 'Bob', NULL);
```

**29.** Verifiez avec `SELECT * FROM etudiants WHERE nom LIKE 'Test%';`. Si rien n'apparait, c'est l'atomicite en action : tout ou rien.
