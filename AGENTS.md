# BlockColor — guide pour l'assistant

Jeu Luanti (ex-Minetest) en Lua : bac à sable à 8 couleurs, avec un village
habité et un téléphone en guise de menu. Branche par défaut : `5.0`.

**Avant de chercher dans le code, lire [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**
(carte des fichiers, données sauvegardées, points d'extension, pièges).

## Vérifier (comme la CI)

```powershell
luacheck mods tests tools          # aucune alerte tolérée, même un `if` vide
$f=0; Get-ChildItem tests\*.lua | ForEach-Object { lua "tests\$($_.Name)" *> $null; if($LASTEXITCODE){$f++; $_.Name} }; "failed: $f"
```

La CI exécute les tests avec **Lua 5.1** : pas de syntaxe plus récente.
Les tests se lancent depuis la racine du dépôt.

## Règles

- Textes affichés : en anglais dans le code via `S(...)`, puis traduits dans les
  `locale/*.po` du module (le français au minimum).
- Les identités de villageois `(maison, rôle)` et les identifiants de nœuds sont
  enregistrés dans les mondes des joueurs : ne pas les renommer sans migration.
- Toute évolution de la génération du village passe par un numéro de version
  (`ROAD_VERSION`, `bed_version`…) et ne doit pas écraser les constructions.
- Mettre à jour `docs/ARCHITECTURE.md` quand un fichier, une donnée sauvegardée
  ou un point d'extension change.
