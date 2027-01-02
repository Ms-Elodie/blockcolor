# Architecture de BlockColor (version 2.5)

Les numéros de ligne sont volontairement absents : chercher le nom de la fonction.
Fonctionnalités vues du joueur : [README.md](../README.md).
Règles du village : [mods/world/bc_city/README.txt](../mods/world/bc_city/README.txt).

## 1. Arborescence

| Dossier | Contenu |
|---|---|
| `mods/base` | `bc_color` (palette), `bc_core` (joueur, terrain, ciel, interface commune) |
| `mods/blocks` | formes : escaliers, pentes, portes, grilles, arches, bicolores, passerelles, tuyaux |
| `mods/decor` | lits, meubles, panneaux, torches, balises, fleurs, drapeaux, trampoline |
| `mods/learning` | blocs lettres et chiffres |
| `mods/nature` | animaux, oiseaux, arbres, eau colorée |
| `mods/player` | téléphone, personnage, maison, tournevis, trophées, invulnérabilité |
| `mods/vehicles` | voitures, wagonnets, bateau, montgolfière, aéroglisseur, vaisseau, surf |
| `mods/world` | `bc_city` (village), `bc_music`, `bc_worldedge` (monde « rond ») |
| `tests` | scripts Lua autonomes qui simulent le moteur |
| `tools` | générateurs de modèles 3D et de textures |
| `menu` | visuels du menu Luanti |

Chaque mod a un `mod.conf` (dépendances), un `init.lua`, et souvent `textures/`,
`models/`, `locale/`.

## 2. Socle

### bc_color
Les 8 couleurs : `black, blue, green, white, orange, red, yellow, pink`.
La table globale `source_list` (`{id, nom, hex, r, g, b}`) sert aux autres mods
pour enregistrer une variante par couleur. Réglages `color1` à `color8`.
Nœuds nommés `mod:forme_couleur` (ex. `bc_color:white`, `bc_beds:bed_top_red`).

### bc_core (table globale `bc_core`)
- `init.lua` : style des formulaires, `gui_phone` / `gui_phone_end`, fonds
  d'écran, `text_scale`, `phone_layout`, heure (`clock_text`, `is_night`).
- `player.lua` : modèles, animations, danses, s'asseoir, dormir, monter à bord
  (`player_set_animation`, `player_sit`, `player_sleep`, `player_board`…).
- `mapgen.lua` : un pays par couleur et l'île de la ville (`country_at`,
  `on_city_island`). `lands.lua` : nom et curiosité de chaque pays.
- `looks.lua` : coiffures, chapeaux, lunettes, motifs (`bc_core.looks`), partagés
  avec `models/build_character.lua`.
- `aliases.lua` : anciens noms de blocs (compatibilité des vieux mondes).

## 3. Le village : `mods/world/bc_city`

### Chargement
`init.lua` crée la table `city`, relit la sauvegarde, puis chaque fichier est un
`return function(city) ... end` qui ajoute ses fonctions, dans cet ordre :
layout, environment, forest, mountain, dialogue, walking, residents, driving,
roads, blocks, town, dialogue_editor, phonebook, ambience, interface.
Une fonction d'un fichier chargé plus tard n'est utilisable qu'à l'exécution.
La table est exposée en `blockcolor_city`.

### Rôle des fichiers

| Fichier | Rôle | Fonctions clés |
|---|---|---|
| `world/town.lua` | création des villes, maisons, bâtiments publics, apparition des habitants, mises à niveau | `create`, `build_site`, `settle`, `census`, `set_population_limit` |
| `world/households.lua` | familles, prénoms, couples, emménagements | `identities`, `partner_of`, `is_single`, `compatible`, `home_of`, `move_in` |
| `world/layout.lua` | plans des maisons (standard, cabin, bungalow), meubles, lits | `at`, `put`, `build_house`, `set_parent_bed`, `add_child_bed` |
| `world/environment.lua` | routes, terrain, paysage rural | `build_environment`, `lay_roads`, `upgrade_roads`, `can_build_at` |
| `world/forest.lua`, `mountain.lua` | forêt, parcs, montagnes | `build_forest`, `build_parks`, `build_mountains` |
| `world/world_state.lua` | lecture de la sauvegarde, mode île | |
| `life/residents.lua` | entité `bc_city:resident`, routines, besoins, chemins, dialogue, noms | `order`, `find_resident`, `portrait`, `villager_name` |
| `life/schedule.lua` | journée : travail/école, sorties du soir, retour quand il pleut | `schedule_task`, `workplace`, `is_away` |
| `life/walking.lua` | piétons et passages cloutés | `walk_route`, `jaywalks` |
| `life/dialogue.lua`, `dialogue_editor.lua` | réponses d'Elodie, édition | `chat_reply`, `rename_mayor` |
| `life/phonebook.lua` | actions du téléphone sur les villageois, même non chargés | `contacts`, `reach`, `call_resident`, `move_together`, `can_match` |
| `life/ambience.lua` | sons et météo | `set_weather` |
| `traffic/driving.lua` | métiers, parkings, garages, voitures des villageois | `job_of`, `start_trip`, `build_parking`, `build_garages` |
| `traffic/roads.lua` | routes hors boucles de quartier | `road_routes`, `next_node` |
| `traffic/blocks.lua` | kit routier du joueur (feux, panneaux, marquages) | `light_is_red`, `obey_road` |
| `ui/interface.lua` | écrans et fenêtre de la ville | `show_generation_screen` |

### Données

Stockage du mod : clé `city` = `{sites, island_world}`, clé `bonds` (amitié par
villageois). `city.save()` sérialise chaque `site` en entier.

Un `site` : `id`, `origin`, `blocks` (4 quartiers), `houses`, `public_buildings`,
`partners`, `residence`, `newcomers`, `mayor_spawned`, `parking`, `garages`, et
des marqueurs de version (`road_version`, `bed_version`, `parking_version`,
`garage_version`, `forest_version`, `mountain_version`, `parks_version`).

### Identité d'un villageois
- 16 maisons (4 familles × 4 quartiers). Identité = `(maison, rôle)` : elle donne
  le prénom, le métier, l'âge et le numéro, même après un déménagement.
- Rôle 1 et 2 : adultes ; 3 : enfant ; 4 : la maire Elodie (maison 3).
- Maisons des quartiers 2 et 4 : un seul parent (40 habitants au départ).
- `residence["h:r"]` = maison actuelle ; `partners["h:r"]` = `"h:r"` du
  partenaire ; un nouveau venu a une maison d'identité `16 + n`.
- Toujours passer par `home_of` / `home_house`, jamais `site.houses[resident.house]`.
- Contact (`census`) : `id` = `"ville:prénom d'origine"`, `name` (affiché),
  `house`, `role`, `gender`, `couple`, `partner`, `single`, `job`, `number`,
  `home`, couleurs. `city.contacts()` ajoute `pos`.

## 4. Le téléphone : `mods/player/bc_phone`

Remplace l'inventaire (`inventory_plus.get_formspec(player, page)`).

- `menu.lua` : écran d'accueil, pages, chargement des applications, aiguillage
  des boutons (`register_on_player_receive_fields`).
- `apps/` : une application par fichier. `builder/` : pinceau, palette, annuler,
  modèles à construire, bombes de peinture. `catalog/` : listes des blocs.

### Contrat d'une application
Le module renvoie `{draw(formspec, player, wide), handle(player, fields)}` et est
inscrit dans la table `app_menus` de `menu.lua`, sous le nom de la page.
`handle` renvoie `true` si la page doit être redessinée. `wide` = écran paysage.
Les jeux (`games.lua`) ont leur propre aiguillage.

### Web simulé (`apps/web.lua`)
Liste `sites` sur la page d'accueil (`web_site_<id>`). Sous-sites chargés avec un
objet `ui = {card, text}` : `social.lua` (MonBloc), `dating.lua` (BlocCœur),
`quiz.lua`. `web.open_profile(player, id)` ouvre un profil depuis Contacts.
Aucune connexion réelle ; les enfants n'ont pas de profil.

### Blockcolor Social (`apps/net.lua`, `net/`)
Site « Blockcolor Social » du navigateur (`web_site_net`), entièrement hors
ligne. `apps/net.lua` dessine et traite les écrans (connexion, fil, blogs, mon
blog, billet) ; `net/init.lua` assemble les modules, chargés une seule fois par
`web.lua` :
- `net/store.lua` : une table sérialisée dans le `ModStorage` de `bc_phone`
  (clé `db` : `accounts`, `blogs`, `feed`, `next_id`), sauvegardée 2 s après un
  changement et à l'arrêt. Les modules qui modifient les données appellent
  `store.touch(blog)`.
- `net/auth.lua` : en serveur, le mot de passe du jeu est vérifié avec
  l'entrée SRP du `get_auth_handler()` ; en solo (`is_singleplayer`) ou pour un
  compte sans mot de passe, le joueur crée un profil local (pseudo unique + mot
  de passe ou PIN de 4 à 8 chiffres, stocké en SRP, jamais en clair). 5 échecs
  verrouillent 60 s ; la session expire après 30 min d'inactivité.
- `net/content.lua` : blogs (titre, thème parmi les 8 couleurs, billets, 
  commentaires fermables, modération par le propriétaire), statuts, likes. Un
  billet publié est ajouté au fil ; ses likes et commentaires sont ceux du
  billet (mêmes depuis le blog et depuis le fil).
- `net/bbcode.lua` : `[b] [i] [color=…] [pos=x,y,z] [blog=pseudo]` vers du
  hypertexte (liens `tp_x_y_z`, `blog_nom`) ou du HTML échappé. `[pos]` ne
  téléporte qu'en solo ou avec le privilège `teleport` (délai de 5 s).
- `net/export.lua` : écrit `bc_web/index.html`, `style.css` et
  `blog_<pseudo>.html` dans le dossier du monde (`safe_file_write`), après
  chaque changement (délai de 5 s) et à l'arrêt. Le HTML n'a ni script ni
  ressource externe.
Les services publics du fil HTML viennent de `services.entries()`.

## 5. Tests

Pas de moteur : chaque test définit de faux `core` / `minetest`, `vector`, puis
charge les fichiers avec `dofile`. Conséquences :
- un nouveau `dofile` ou appel moteur dans `bc_city` oblige à compléter les
  simulations (`core.get_modpath` ; `city_sites.lua` filtre les `dofile` permis) ;
- `phone_menu.lua` fournit de faux villageois et vérifie que rien ne dépasse de
  l'écran.

| Domaine | Tests |
|---|---|
| Téléphone | `phone_menu`, `net_social` (Blockcolor Social : BBCode, profil, blogs, HTML) |
| Habitants, foyers | `city_residents`, `city_schedule`, `city_households`, `city_walking`, `villager_looks`, `elodie_editor` |
| Circulation | `city_driving`, `city_traffic`, `road_blocks` |
| Génération | `city_generation`, `city_sites`, `city_forest`, `island_worldgen`, `buried_trees`, `city_world_state` |
| Divers | `city_access`, `city_teleport`, `city_ambience`, `animals`, `awards_popup`, `doors_registration`, `lands_and_prompts`, `no_damage`, `sky_clouds` |

Un test simulé ne prouve pas le rendu : pour l'interface ou la génération,
vérifier aussi dans Luanti, sur une **copie** du monde.

## 6. Fichiers générés

Ne pas retoucher à la main, relancer le générateur :

| Générateur | Produit | Lancer depuis |
|---|---|---|
| `tools/build_models.lua` | maillages des blocs et décors | racine |
| `tools/build_textures.lua` | textures de petite taille | racine |
| `tools/build_vehicles.lua` | véhicules ouverts | racine |
| `mods/base/bc_core/models/build_character.lua` | personnages et animations | son dossier |
| `mods/base/bc_core/build_sky.lua` | soleil, lune, nuages | son dossier |
| `mods/player/bc_phone/build_icons.lua` | icônes blanches, blocs lettres | son dossier |

Sous Windows, les générateurs écrivent en LF : vérifier `git status` avant de
commiter.

## 7. Où modifier quoi

| Besoin | Endroit |
|---|---|
| Nouvelle application du téléphone | `bc_phone/apps/` + `app_menus` et boutons dans `menu.lua` |
| Nouveau site web | `apps/web.lua` (`sites`, dessin, boutons) |
| Prénoms, familles, couples | `world/households.lua` |
| Meubles et plans des maisons | `world/layout.lua` |
| Activités et comportements | `life/residents.lua` |
| Horaires et sorties des villageois | `life/schedule.lua` |
| Métiers et véhicules des villageois | `traffic/driving.lua` |
| Nouveau bloc coloré | boucle sur `source_list` dans le mod concerné, puis `bc_phone/catalog/` |
| Traductions | `locale/<mod>.<langue>.po` et `template.pot` |

À l'exécution, Blockcolor Social écrit aussi `<monde>/bc_web/*.html` : fichiers
du monde, à ne pas versionner.
