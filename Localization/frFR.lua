local _, addon = ...
local L = addon.Localization.NewLocale("frFR")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

-- [[ Exported at 2026-12-04 08-10-13 ]] --
L["Are you sure you want to hide the options button?"] = [=[Voulez-vous vraiment masquer le bouton des options ?
Pour l'afficher à nouveau, tapez /kevu et activez {option} sous {section}.]=]
L["Bulk purchase confirmation"] = "Acheter %d × %s ?"
L["Collected items"] = "Objets collectés"
L["Columns"] = "Colonnes"
L["Columns first"] = "Colonnes d'abord"
L["Custom"] = "Personnalisé"
L["Custom color Desc"] = "Définit la couleur des objets collectés quand l'apparence est Couleur personnalisée."
L["Default filters"] = "Filtres par défaut"
L["Deselect All"] = "Tout désélectionner"
L["Enter the maximum item level"] = "Saisissez le niveau d'objet maximum (0 pour désactiver) :"
L["Enter the minimum item level"] = "Saisissez le niveau d'objet minimum (0 pour désactiver) :"
L["Filters"] = "Filtres"
L["Gear"] = "Équipement"
L["Gold total"] = "Total d'or"
L["Have"] = "Possédé"
L["Hide collected"] = "Masquer les collectés"
L["Hide sub-optimal armor"] = "Masquer les armures non optimales"
L["Icon Left click"] = "Ouvrir les options de la fenêtre du marchand"
L["Icon Right click"] = "Ouvrir les options"
L["Make Window Movable"] = "Rendre la fenêtre déplaçable"
L["Make Window Movable Desc"] = "Permet de faire glisser la fenêtre du marchand par son fond à l'endroit de votre choix. Les autres fenêtres de Blizzard s'ouvrent toujours à côté de son ancienne place."
L["Mark collected items"] = "Marquer les objets collectés"
L["Mark collected items Desc"] = "Marque les objets collectés que les options Masquer les collectés laissent dans la liste du marchand. Activé par défaut tant qu'Already Known est chargé."
L["Mark color"] = "Couleur"
L["Mark look"] = "Apparence"
L["Mark look Desc"] = "Définit comment les objets collectés sont marqués : en couleur (vert, ou la couleur et le réglage gris d'Already Known tant qu'il est chargé), en gris comme un objet d'héritage connu, ou dans une couleur de votre choix."
L["MarkLook_Color"] = "Couleur"
L["MarkLook_Custom"] = "Couleur personnalisée"
L["MarkLook_Gray"] = "Gris"
L["Maximum item level"] = "Niveau d'objet maximum"
L["Minimum item level"] = "Niveau d'objet minimum"
L["Minimum quality"] = "Qualité minimale"
L["Mounts"] = "Montures"
L["Movable"] = "Déplaçable"
L["Moved by other addon"] = "{addon} déplace la fenêtre du marchand. Ses propres réglages décident si elle peut être déplacée."
L["Need"] = "Requis"
L["Only show"] = "Afficher uniquement"
L["Only usable items"] = "Objets utilisables uniquement"
L["Other"] = "Autre"
L["Pets"] = "Mascottes"
L["Plugin_CanIMogIt_Desc"] = [=[Ce plugin corrige les icônes de superposition sur les articles des marchands lorsque différents filtres sont appliqués.
Il n'y a pas d'options.]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Remember Window Position"] = "Mémoriser la position de la fenêtre"
L["Remember Window Position Desc"] = "Ouvre la fenêtre du marchand là où vous l'avez déplacée en dernier, même après un rechargement ou une déconnexion, sur tous vos personnages. Sans cette option, une fenêtre déplacée y reste jusqu'au prochain rechargement. La désactiver remet la fenêtre à la place où Blizzard la met."
L["Reset Position"] = "Réinitialiser la position"
L["Reset Position Desc"] = "Remet la fenêtre du marchand à la place où Blizzard la met."
L["Reset Position other addon"] = "{addon} garde une fenêtre qu'il a déplacée pendant cette session à sa place jusqu'au prochain rechargement."
L["Resize grip"] = "Redimensionner"
L["Resize grip Desc"] = "Faites glisser pour ajouter ou retirer des colonnes et des lignes."
L["Rows"] = "Lignes"
L["Rows first"] = "Lignes d'abord"
L["Select All"] = "Tout sélectionner"
L["Set custom"] = "Valeur personnalisée"
L["Toys"] = "Jouets"
L["Window"] = "Fenêtre"
L["Buttons"] = "Boutons"
L["Columns Desc"] = "Définit le nombre de colonnes d'objets affichées dans la fenêtre du marchand."
L["Currency Abbreviate Desc"] = "Abrège les grands montants de monnaie en milliers (k) ou en millions (m)."
L["Direction Desc"] = "Définit si les objets du marchand remplissent la grille ligne par ligne ou colonne par colonne."
L["Filter and search"] = "Filtre et recherche"
L["Gold total Desc"] = "Affiche le coût de tout ce qui est dans la liste à côté de votre or. Sans cette option, seul votre or est affiché."
L["Grid"] = "Grille"
L["Hide currencies you have none of Desc"] = "Masque les monnaies que vous n'avez pas. Les objets qui servent de paiement sont toujours affichés."
L["Housing Quantity Desc"] = "Définit combien d'exemplaires d'une décoration vous devez posséder pour qu'elle compte comme collectée (1 à 999)."
L["Money Abbreviate Desc"] = "Abrège les grands montants d'or en milliers (k) ou en millions (m)."
L["Money Colored Desc"] = "Colore les montants d'or, d'argent et de cuivre."
L["Money Gold Only Desc"] = "Masque l'argent et le cuivre."
L["Money Label Desc"] = "Définit ce qui suit chaque montant d'or, d'argent et de cuivre : rien, une lettre ou une pièce."
L["Open options"] = "Ouvrir les options"
L["RememberFilter Desc"] = "Ouvre chaque marchand avec le dernier filtre utilisé. Sans cette option, un marchand s'ouvre avec tous ses objets."
L["RememberSearch Desc"] = "Garde votre texte de recherche quand vous ouvrez à nouveau le même marchand."
L["RememberSearchBetweenVendors Desc"] = "Garde aussi votre texte de recherche chez tous les autres marchands."
L["Rows Desc"] = "Définit le nombre de lignes d'objets affichées dans la fenêtre du marchand."
L["Section Bulk"] = "Acheter plus d'une pile à la fois."
L["Section Buttons"] = "L'engrenage dans la fenêtre du marchand et l'icône de la minicarte."
L["Section Collected"] = "Marquer dans la liste du marchand ce que vous avez déjà."
L["Section Credits"] = "Les personnes qui ont aidé à faire cet addon."
L["Section Filter"] = "Ce que la fenêtre du marchand retient, et quand une décoration compte comme collectée."
L["Section Grid"] = "Combien d'objets la fenêtre du marchand affiche, et dans quel ordre."
L["Section Plugins"] = "Comment Extended Vendor UI fonctionne avec vos autres addons."
L["Section Profiles"] = "Garder plusieurs jeux de réglages et de filtres, et passer de l'un à l'autre."
L["Section Tokens"] = "La barre du bas avec l'or et les monnaies que le marchand demande."
L["Section Window"] = "Déplacer la fenêtre du marchand et la garder à sa place."
L["Settings page text"] = "Les options, chacune avec une explication, sont dans la fenêtre propre à l'addon."
L["Settings page ways"] = "Elle s'ouvre aussi avec /kevu et avec un clic droit sur l'icône de la minicarte."
L["Thousands Separator Desc"] = "Définit ce qui sépare les milliers dans les montants d'or et de monnaie."
L["Token Format Desc"] = "Définit ce que la barre affiche pour chaque monnaie : le coût total des objets de la liste, ce que vous avez, ou les deux."
L["Vendor window"] = "Fenêtre du marchand"
L["Arsenals"] = "Arsenaux"
L["Both"] = "Les deux"
L["Bulk Purchase"] = "Achat en gros"
L["Buy"] = "Acheter"
L["Direction"] = "Direction"
L["Enable bulk purchase"] = "Activer l'achat en gros"
L["Enable bulk purchase Desc"] = "Maj-cliquez sur un objet du marchand pour ouvrir la fenêtre d'achat en gros."
L["Ensembles"] = "Ensembles"
L["Enter housing quantity"] = "Saisissez la quantité de décorations (1-999) :"
L["Enter number of columns"] = "Saisissez le nombre de colonnes (2-99) :"
L["Enter number of rows"] = "Saisissez le nombre de lignes (1-99) :"
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI ne fonctionne pas avec l'interface manette de WoW Forever, il n'est donc pas chargé. Pour l'utiliser, désactivez l'interface manette sur la page Manette des options du jeu et tapez /reload."
L["ForeverGamepadReload"] = "L'interface manette de WoW Forever est activée, et Extended Vendor UI ne fonctionne pas avec elle. Tapez /reload pour utiliser la fenêtre du marchand de Blizzard."
L["Hide currencies you have none of"] = "Masquer les monnaies que vous n'avez pas"
L["Housing"] = "Logis"
L["Housing Quantity"] = "Quantité de décorations"
L["Illusions"] = "Illusions (expérimental)"
L["Max"] = "Max."
L["Maximum purchase"] = "Achat maximum"
L["Nothing to repair"] = "Rien à réparer"
L["Options button"] = "Bouton des options"
L["Partial stack"] = "Pile partielle"
L["Plugin_EllesmereUI_Desc"] = [=[Ce plugin donne aux objets du marchand l'apparence de marchand d'EllesmereUI et affiche les niveaux d'objet.

Il n'y a pas d'options.]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI ne fonctionne pas avec le mode liste du marchand d'EllesmereUI, il n'est donc pas chargé.

Pour utiliser Extended Vendor UI, désactivez Show As List dans les options de marchand d'EllesmereUI.]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[Chacune des options ci-dessous est contrôlée par ElvUI et n'est affichée qu'à titre d'information.

Pour les modifier, allez dans Menu du jeu -> ElvUI -> Skins et cochez les options voulues. Voyez pour chaque option ci-dessous ce qu'il faut cocher.
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "Apparence du marchand"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[Applique l'apparence d'ElvUI à la fenêtre du marchand.
-> Blizzard + Merchant Frame]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "Apparence des autres cadres"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[Applique l'apparence d'ElvUI au menu des filtres et au menu des options.
-> Blizzard + Misc Frames]=]
L["Plugin_ElvUI_SkinTooltip"] = "Apparence de l'infobulle"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[Applique l'apparence d'ElvUI aux infobulles.
-> Blizzard + Tooltip]=]
L["Plugin_GW2UI_Desc"] = [=[Ce plugin donne aux objets du marchand l'apparence de marchand de GW2 UI.

Il n'y a pas d'options.]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_Scrap_Desc"] = [=[Ce plugin garde le bouton de Scrap dans la fenêtre du marchand, à côté des boutons de réparation, sur les clients Classic.

Il n'y a pas d'options.]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Plugin_TransmogLootHelper_Desc"] = [=[Ce plugin garde à jour les icônes de superposition de Transmog Loot Helper sur les objets du marchand quand la page, le filtre ou la recherche change. Il nécessite Transmog Loot Helper 12.1.5-02 ou une version plus récente.

Il n'y a pas d'options.]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = "Recettes"
L["Recipes my other characters know"] = "Recettes que mes autres personnages connaissent"
L["RememberFilter"] = "Mémoriser le filtre"
L["RememberSearch"] = "Mémoriser la recherche"
L["RememberSearchBetweenVendors"] = "Mémoriser la recherche entre les marchands"
L["Repair all items with guild money"] = "Réparer tous les objets avec l'argent de la guilde"
L["Reverse order"] = "Ordre inverse"
L["Show Hide option"] = "Afficher l'option « {hide} »"
L["Show Hide option Desc"] = "Affiche l'option « {hide} » dans le menu déroulant du {optionsButton}."
L["Show options button"] = "Afficher le bouton des options"
L["Show options button Desc"] = "Affiche / masque le bouton des options dans la fenêtre du marchand."
L["Show purchase confirmation"] = "Afficher la confirmation d'achat"
L["Show purchase confirmation Desc"] = "Affiche une fenêtre de confirmation quand vous achetez plus d'une pile."
L["Sort by"] = "Trier par"
L["Sort_GoldPrice"] = "Prix en or"
L["Sort_Quality"] = "Qualité"
L["Sort_TokenPrice"] = "Prix en monnaies"
L["Sort_Vendor"] = "Ordre du marchand"
L["Stack"] = "Pile"
L["Stack purchase"] = "Achat par pile"
L["Stack size"] = "Taille de la pile"
L["Token Banner"] = "Barre des monnaies"
L["Token Format"] = "Format des monnaies"
L["Vendor has"] = "Le marchand a"
L["You can afford"] = "Vous pouvez payer"
L["You can fit"] = "Tient dans vos sacs"