# Meep.GG — les versions

Ce dépôt ne contient **que les installeurs** de [Meep.GG](https://github.com/Kuamyu/Meep.GG).
Le code, lui, vit ailleurs et reste privé.

## Pourquoi un dépôt à part

L'app doit pouvoir lire les versions **sans aucune clé** : autrement il faudrait glisser un secret dans
l'installeur, que n'importe qui pourrait en extraire. Un dépôt public se lit sans rien. C'est la seule
raison de son existence.

## Ce qu'on y trouve

Chaque version apporte deux choses, déposées ensemble par la CI du dépôt privé :

- `Meep.GG-Setup-<version>.exe` — l'installeur Windows ;
- `latest.yml` — le fichier que les Meep déjà installés lisent pour savoir qu'une version existe.

**Pour installer Meep** : prends l'installeur de la [dernière version](../../releases/latest). Ensuite, tu
n'auras plus à revenir : Meep cherche les nouvelles versions tout seul, les télécharge en silence, et les
installe à la fermeture.

## Ne pas pousser ici à la main

Les versions sont déposées par le workflow « Publier une version » du dépôt privé, à chaque poussée sur
`main` qui touche l'app. Un dépôt poussé à la main se désynchronise de ce que l'app attend.

---

*Meep.GG isn't endorsed by Riot Games and doesn't reflect the views or opinions of Riot Games or anyone
officially involved in producing or managing Riot Games properties. Riot Games, and all associated
properties are trademarks or registered trademarks of Riot Games, Inc.*
