# Télécommande PowerPoint sur téléphone (Windows)

Ton téléphone devient une télécommande : un gros bouton **SUIVANT**, un bouton **Précédent**, un bouton **Écran noir** et un chronomètre.
Rien à installer : ça utilise PowerShell, déjà présent sur Windows.

## Fichiers
- `Lancer-Telecommande.bat` : double-clique dessus pour démarrer.
- `Telecommande.ps1` : le programme (à garder dans le même dossier que le `.bat`).

## Utilisation
1. Connecte l'ordinateur et le téléphone **au même Wi-Fi**.
2. Double-clique sur **`Lancer-Telecommande.bat`**.
   - Si Windows affiche « Windows a protégé votre ordinateur » : clique sur **Informations complémentaires** puis **Exécuter quand même**.
   - Si le **Pare-feu Windows** demande l'autorisation : coche **Réseaux privés ET Réseaux publics**, puis **Autoriser**.
3. Une fenêtre affiche une adresse du type `http://192.168.1.23:8080/4821`. Tape-la dans le navigateur du téléphone (Chrome ou Safari).
4. Ouvre ta présentation PowerPoint, lance le diaporama (**F5**) et **clique une fois dessus** pour qu'il soit au premier plan.
5. Appuie sur **SUIVANT** sur ton téléphone.

Le chronomètre : un appui le démarre ou le met en pause, un appui long (1 seconde) le remet à zéro.
Le bouton « Écran noir » met l'écran en noir. Appuie encore une fois pour revenir.

## Si ça ne marche pas
- **Le téléphone n'ouvre pas la page** : le Wi-Fi bloque peut-être la communication entre appareils (fréquent à l'école ou en entreprise).
  → Active le **partage de connexion** de ton téléphone, connecte l'ordinateur dessus, puis **relance** le `.bat` (l'adresse change).
- **La page s'ouvre mais les diapos ne bougent pas** : PowerPoint n'est pas au premier plan. Clique une fois sur le diaporama.
- **Tu as cliqué « Annuler » sur le pare-feu** : Panneau de configuration → Pare-feu Windows Defender → « Autoriser une application… » → coche « Windows PowerShell » (Privé et Public).
- **Écran du téléphone qui se verrouille** : avant de présenter, règle la mise en veille du téléphone sur 10 minutes ou plus.

## Conseils
- Fais un essai complet la veille, **sur le lieu de la présentation** si possible.
- Garde quand même les flèches du clavier comme solution de secours.
