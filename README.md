# 🚕 Downtown Cab Co. — Script Taxi FiveM

Script taxi complet pour FiveM avec PDA, compteur Schmidt Model G4, PNJ passagers, historique et paiement.

---

## 📁 Structure

```
taxi_script/
├── fxmanifest.lua
├── taxi_billing.sql          ← À importer dans votre BDD
├── shared/
│   └── config.lua            ← Configuration centrale
├── client/
│   ├── main.lua              ← Service, notifications, touches
│   ├── pda.lua               ← Gestion PDA HTML
│   ├── taximeter.lua         ← Calcul compteur
│   └── npc.lua               ← Spawn PNJ trottoir & course
├── server/
│   ├── main.lua              ← Logique courses, appels, paiements
│   └── billing.lua           ← Facturation & historique SQL
└── html/
    ├── index.html
    ├── css/style.css
    └── js/
        ├── app.js
        └── taximeter.js
```

---

## ⚙️ Installation

### 1. Base de données
Importez `taxi_billing.sql` dans votre base de données FiveM.

### 2. Dépendances requises
- **oxmysql** (ou adaptez les appels MySQL)
- **ESX** ou **QBCore** (adaptez les paiements dans `server/main.lua`)

### 3. Dossier ressource
Placez le dossier `taxi_script` dans votre dossier `resources/`.

### 4. server.cfg
```cfg
ensure taxi_script
```

---

## 🎮 Utilisation

| Touche | Action |
|--------|--------|
| **F6** | Ouvrir le menu emploi (PDA) |
| **Y** | Accepter un appel PNJ |
| **N** | Refuser un appel PNJ |

### Workflow complet
1. Appuyer sur **F6** → Menu emploi
2. Cliquer **"Prendre le service"** → Vous êtes en service
3. Attendre un appel PNJ (notification au-dessus de la minimap)
4. **Y** pour accepter → Blip de prise en charge apparaît
5. Rejoindre le PNJ (sur trottoir) → Il monte automatiquement
6. Le **compteur Schmidt G4** se déclenche automatiquement
7. Conduire à la destination → PNJ descend → **Paiement automatique**

---

## 💰 Tarification

| Paramètre | Valeur par défaut |
|-----------|-------------------|
| Tarif au km | **$150/km** |
| Forfait prise en charge | **$5** |
| Pourboire | **5–20%** aléatoire |
| Part chauffeur | **50%** |
| Part société | **50%** |

Modifiable dans le PDA ou dans `shared/config.lua`.

---

## 📱 PDA - Pages disponibles

- **Menu emploi** : Prise/fin de service
- **Tarif : Distance** : Modifier le tarif au km
- **Tarif : Forfait** : Modifier la prise en charge
- **Historique** : Liste des 50 dernières courses avec :
  - Nom du client
  - Date de facturation
  - Montant total, pourboire, part chauffeur/société
  - Mode de paiement (cash / carte)
  - Nom du chauffeur

---

## 🏦 Modes de paiement

### Cash (par défaut)
Le PNJ paie en liquide à la descente avec pourboire aléatoire.

### Carte bancaire
Déclenché via `TriggerServerEvent('taxi:cardPayment', callId, price, km)`.
Débite directement depuis le compte bancaire du joueur.

---

## 🔧 Adaptation framework

### ESX
Les paiements utilisent `xPlayer.addMoney()` et `xPlayer.removeAccountMoney('bank', ...)`.

### QBCore
Remplacez dans `server/main.lua` :
```lua
-- ESX
local xPlayer = ESX.GetPlayerFromId(src)
xPlayer.addMoney(amount)

-- QBCore
local Player = QBCore.Functions.GetPlayer(src)
Player.Functions.AddMoney('cash', amount)
```

---

## 🗺️ PNJ - Zones de spawn

Les PNJ spawment **sur les trottoirs** grâce aux zones safe configurées dans `Config.SafeSpawnZones`.
Ajoutez des coords trottoir dans `shared/config.lua` pour enrichir les points de spawn.

---

## 📊 Historique SQL

```sql
SELECT * FROM taxi_billing ORDER BY id DESC;
```

Colonnes disponibles :
`id, driver_identifier, driver_name, client_name, destination, km, fare, tip, total, driver_share, company_share, date, payment_method`
