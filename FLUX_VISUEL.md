# 📱 Flux visuel de recherche de professeur

## Vue d'ensemble du flux

```
┌─────────────────────────────────────────────────────────────────┐
│                     PAGE D'ACCUEIL PARENT                        │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  🏠 LeGrandProf                          🎧 Assistance │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Bienvenue !                                                     │
│  Trouvez le professeur idéal pour votre enfant                  │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  🔍  Trouver un professeur                             │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Top 8 matières                                                  │
│  [Maths] [Français] [Anglais] [Physique] ...                    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                    [Clic sur "Trouver un professeur"]
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│              ÉCRAN 1: RECHERCHE DE PROFESSEUR                    │
│                                                                  │
│  ← Recherche de professeur                      🎧 Assistance   │
│                                                                  │
│  Trouvez le meilleur professeur                                 │
│  Rapide et facile                                                │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 👤 Prénom de l'élève                                   │    │
│  │    [Jean]                                              │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 🎓 Classe                                              │    │
│  │    [Terminale C ▼]                                     │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 📚 Matières                              [+ Ajouter]   │    │
│  │                                                         │    │
│  │  ┌──────────────────────────────────────────────┐     │    │
│  │  │ Mathématiques                          ✕     │     │    │
│  │  │ Heures/séance: [2h ▼]  Séances: [3 ▼]       │     │    │
│  │  │ Total: 6h/semaine                            │     │    │
│  │  └──────────────────────────────────────────────┘     │    │
│  │                                                         │    │
│  │  ┌──────────────────────────────────────────────┐     │    │
│  │  │ Physique-Chimie                        ✕     │     │    │
│  │  │ Heures/séance: [1h ▼]  Séances: [2 ▼]       │     │    │
│  │  │ Total: 2h/semaine                            │     │    │
│  │  └──────────────────────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 📞 Numéro de téléphone                                 │    │
│  │    [677 12 34 56]                                      │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 📍 Adresse (quartier)                                  │    │
│  │    [Yaoundé, Bastos]                                   │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │ 💰 Prix estimé par mois                                │    │
│  │    64,000 FCFA                                         │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │              Continuer                                  │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                      [Clic sur "Continuer"]
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│              ÉCRAN 2: DISPONIBILITÉS                             │
│                                                                  │
│  ← Disponibilités                           🎧 Assistance       │
│                                                                  │
│  Quels sont les disponibilités de Jean pour les cours ?         │
│                                                                  │
│  ℹ️ Vous devez définir au moins 2 jours de disponibilité       │
│     pour les 2 matières choisies.                               │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ⏰ 2 jours sélectionnés                               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☐ Lundi                                               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☐ Mardi                                               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☑ Mercredi                                     📅     │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☐ Jeudi                                               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☑ Vendredi                                     📅     │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☐ Samedi                                              │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  ☐ Dimanche                                            │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │         Trouver le meilleur prof                       │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                [Clic sur "Trouver le meilleur prof"]
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│              ÉCRAN 3: CONFIRMATION                               │
│                                                                  │
│                                                                  │
│                      ┌─────────────┐                             │
│                      │     ✓       │                             │
│                      │             │                             │
│                      └─────────────┘                             │
│                                                                  │
│              Demande prise en compte !                           │
│                                                                  │
│         Votre demande pour Jean a été bien reçue.                │
│            Nous la traiterons rapidement.                        │
│                                                                  │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  🏠  Retour à l'accueil                                │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │     Voir mes demandes                                  │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Bottom Sheet d'assistance

```
Clic sur l'icône 🎧 depuis n'importe quel écran
                    ↓
┌─────────────────────────────────────────────────────────────────┐
│                                                                  │
│    ┌───────────────────────────────────────────────────┐       │
│    │                                                    │       │
│    │         Besoin d'assistance ?                      │       │
│    │                                                    │       │
│    │  Nos conseillers sont disponibles en direct       │       │
│    │  suivant le programme suivant :                   │       │
│    │                                                    │       │
│    │  Lundi à vendredi : De 9h00 à 17h00               │       │
│    │  Samedi : De 9h00 à 15h00                         │       │
│    │                                                    │       │
│    │  ┌──────────────────────────────────────────┐    │       │
│    │  │  📞  6 77 66 55 44                       │    │       │
│    │  └──────────────────────────────────────────┘    │       │
│    │                                                    │       │
│    │  ┌──────────────────────────────────────────┐    │       │
│    │  │     Laisser un message                   │    │       │
│    │  └──────────────────────────────────────────┘    │       │
│    │                                                    │       │
│    └───────────────────────────────────────────────────┘       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Menu déroulant des classes

```
Clic sur le champ "Classe"
            ↓
┌─────────────────────────────┐
│ Classe                  ▼   │
├─────────────────────────────┤
│ Premier cycle               │
│ ├─ 6ème                     │
│ ├─ 5ème                     │
│ ├─ 4ème                     │
│ └─ 3ème                     │
│                             │
│ Second cycle - Série A      │
│ ├─ 2nde A                   │
│ ├─ 1ère A                   │
│ └─ Terminale A              │
│                             │
│ Second cycle - Série C      │
│ ├─ 2nde C                   │
│ ├─ 1ère C                   │
│ └─ Terminale C          ✓   │
│                             │
│ Second cycle - Série D      │
│ ├─ 1ère D                   │
│ └─ Terminale D              │
└─────────────────────────────┘
```

## Sélection de matières

```
Clic sur "Ajouter" dans la section Matières
                    ↓
┌─────────────────────────────────────┐
│ Sélectionner une matière            │
├─────────────────────────────────────┤
│ Mathématiques                       │
│ Physique-Chimie                     │
│ Sciences de la Vie et de la Terre   │
│ Français                            │
│ Anglais                             │
│ Philosophie                         │
│ Histoire-Géographie                 │
│ Informatique                        │
│ Éducation Physique et Sportive      │
└─────────────────────────────────────┘
                    ↓
            [Sélection d'une matière]
                    ↓
┌─────────────────────────────────────────────────┐
│ Mathématiques                             ✕     │
│                                                  │
│ Heures par séance    Séances/semaine            │
│ ┌──────────┐        ┌──────────┐               │
│ │ 2h    ▼  │        │ 3     ▼  │               │
│ └──────────┘        └──────────┘               │
│                                                  │
│ Total: 6 h/semaine                              │
└─────────────────────────────────────────────────┘
```

## Calcul du prix

```
Configuration:
- Classe: Terminale C (supplément +500 FCFA)
- Matière 1: Mathématiques (2h × 3 séances = 6h/semaine)
- Matière 2: Physique (1h × 2 séances = 2h/semaine)

Calcul:
Tarif de base: 2000 FCFA/heure
Supplément Terminale: +500 FCFA/heure
Tarif final: 2500 FCFA/heure

Total heures/semaine: 6h + 2h = 8h
Prix par semaine: 2500 × 8 = 20,000 FCFA
Prix mensuel (4 semaines): 20,000 × 4 = 80,000 FCFA

┌────────────────────────────────────┐
│ 💰 Prix estimé par mois            │
│    80,000 FCFA                     │
└────────────────────────────────────┘
```

## Validation des disponibilités

```
Nombre de matières sélectionnées: 2
Nombre minimum de jours requis: 2

Scénario 1: 1 jour sélectionné ❌
┌────────────────────────────────────────────────┐
│ ⚠️ Veuillez sélectionner au moins 2 jours     │
└────────────────────────────────────────────────┘

Scénario 2: 2 jours sélectionnés ✅
┌────────────────────────────────────────────────┐
│ ✓ 2 jours sélectionnés                         │
│ Vous pouvez continuer                          │
└────────────────────────────────────────────────┘
```

## Légende des icônes

- 🏠 Accueil
- 🎧 Assistance
- 👤 Utilisateur
- 🎓 Classe/École
- 📚 Matières/Livres
- 📞 Téléphone
- 📍 Localisation
- 💰 Prix/Argent
- ⏰ Temps/Horaire
- 📅 Calendrier
- ✓ Succès/Validation
- ✕ Fermer/Supprimer
- ☐ Case non cochée
- ☑ Case cochée
- ▼ Menu déroulant
- ← Retour
- ℹ️ Information
- ⚠️ Avertissement

## Points clés du flux

1. **Simplicité**: Suppression du champ "Nom de l'élève"
2. **Flexibilité**: Sélection multiple de matières
3. **Précision**: Configuration détaillée par matière
4. **Transparence**: Calcul automatique du prix
5. **Assistance**: Aide disponible à tout moment
6. **Validation**: Messages adaptatifs et clairs
7. **Confirmation**: Retour facile à l'accueil

## Temps estimé du flux

- Écran 1 (Recherche): 2-3 minutes
- Écran 2 (Disponibilités): 1 minute
- Écran 3 (Confirmation): 10 secondes

**Total: ~4 minutes** pour une demande complète

## Avantages du nouveau flux

✅ Plus rapide (moins de champs)
✅ Plus flexible (plusieurs matières)
✅ Plus précis (configuration détaillée)
✅ Plus transparent (prix estimé)
✅ Plus accessible (assistance intégrée)
✅ Plus intuitif (validation intelligente)

---

*Ce document présente visuellement le flux complet de recherche de professeur avec toutes les modifications implémentées.*
