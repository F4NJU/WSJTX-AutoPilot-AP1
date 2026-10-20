# WSJT-X AutoPilot AP1

WSJT-X AutoPilot AP1 est une version Windows non officielle de
**WSJT-X Improved PLUS 3.2.0** adaptée à
[FT8-AutoPilot](https://github.com/F4NJU/FT8-Autopilot).

Elle ajoute quelques commandes UDP permettant à AutoPilot de changer le cycle
TX, la fréquence et l’atténuation audio de WSJT-X. Le décodage et le déroulement
normal des QSO restent ceux de WSJT-X.

## Installation recommandée

1. Télécharger `WSJTX-AutoPilot-AP1-v1.0-Setup.exe` dans la section
   **Releases**.
2. Fermer toutes les fenêtres WSJT-X.
3. Lancer l’installateur.
4. Démarrer **WSJT-X AutoPilot AP1** depuis le menu Démarrer ou le raccourci du
   Bureau.

L’installation utilise son propre dossier et le profil WSJT-X isolé `AP1`.
Elle ne remplace pas une installation WSJT-X standard.

Une archive portable est également disponible. Après extraction, lancer :

```text
bin\wsjtx.exe --rig-name=AP1
```

## Configuration obligatoire

Dans les paramètres de WSJT-X AP1 :

1. Dans **General**, cocher **Double-click on call sets Tx enable**.
2. Dans **Reporting**, régler le serveur UDP sur `127.0.0.1` et le port sur
   `2237`.
3. Toujours dans **Reporting**, cocher **Accept UDP requests**.
4. Utiliser le même port UDP dans FT8-AutoPilot.

Le numéro de révision affiché par WSJT-X doit contenir `260818-AP1`.

## Commandes AP1

| Type | Commande | Fonction |
| ---: | --- | --- |
| 18 | Réservé | Ancienne commande retirée, ne pas réutiliser |
| 19 | `SetTxPeriod` | Choisit le cycle TX First/Even ou Second/Odd |
| 20 | `SetDialFrequency` | Change la fréquence via le fonctionnement normal de WSJT-X |
| 21 | `SetTxAudioAttenuation` | Règle l’atténuation audio TX de 0 à -45 dB |
| 22 | `QueryTxAudioAttenuation` | Demande l’atténuation actuelle |
| 23 | `TxAudioAttenuationState` | Retourne l’atténuation actuelle |

Les commandes sont ignorées si **Accept UDP requests** n’est pas activé.

## Source et compilation

La release contient également l’archive source complète correspondant au
binaire. Les détails techniques et les étapes de compilation sont conservés
dans [BUILD_AP1.md](BUILD_AP1.md) et [AUTOPILOT_PATCH.md](AUTOPILOT_PATCH.md).

## Avertissement

Cette version est une modification non officielle. Elle n’est publiée ni par
l’équipe officielle WSJT-X ni par l’équipe WSJT-X Improved. L’opérateur reste
responsable de la station et de toutes les émissions.

## Licence

GPL-3.0. Voir [LICENSE](LICENSE) et [COPYING](COPYING).
