local _, addon = ...
local L = addon.Localization.NewLocale("itIT")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

-- [[ Exported at 2026-12-04 08-10-13 ]] --
L["Are you sure you want to hide the options button?"] = [=[Vuoi davvero nascondere il pulsante opzioni?
Per mostrarlo di nuovo, digita /kevu e attiva {option} in {section}.]=]
L["Bulk purchase confirmation"] = "Acquistare %d × %s?"
L["Collected items"] = "Oggetti collezionati"
L["Columns"] = "Colonne"
L["Columns first"] = "Prima colonne"
L["Custom"] = "Personalizzato"
L["Custom color Desc"] = "Imposta il colore degli oggetti collezionati quando l'aspetto è Colore personalizzato."
L["Enter the maximum item level"] = "Inserisci il livello oggetto massimo (0 per disattivare):"
L["Enter the minimum item level"] = "Inserisci il livello oggetto minimo (0 per disattivare):"
L["Gear"] = "Equipaggiamento"
L["Gold total"] = "Oro totale"
L["Have"] = "Posseduto"
L["Hide collected"] = "Nascondi collezionati"
L["Hide sub-optimal armor"] = "Nascondi armature non ottimali"
L["Icon Left click"] = "Apri le opzioni della finestra del mercante"
L["Icon Right click"] = "Apri le opzioni"
L["Make Window Movable"] = "Rendi la finestra spostabile"
L["Make Window Movable Desc"] = "Permette di trascinare la finestra del mercante dallo sfondo nel punto che preferisci. Le altre finestre di Blizzard si aprono ancora accanto al suo posto originale."
L["Mark collected items"] = "Evidenzia gli oggetti collezionati"
L["Mark collected items Desc"] = "Evidenzia gli oggetti collezionati che le opzioni Nascondi collezionati lasciano nell'elenco del mercante. Attivo per impostazione predefinita finché Already Known è caricato."
L["Mark color"] = "Colore"
L["Mark look"] = "Aspetto"
L["Mark look Desc"] = "Imposta come vengono evidenziati gli oggetti collezionati: a colori (verde, o il colore e l'impostazione grigio di Already Known finché è caricato), in grigio come un cimelio conosciuto, o in un colore a scelta."
L["MarkLook_Color"] = "Colore"
L["MarkLook_Custom"] = "Colore personalizzato"
L["MarkLook_Gray"] = "Grigio"
L["Maximum item level"] = "Livello oggetto massimo"
L["Minimum item level"] = "Livello oggetto minimo"
L["Minimum quality"] = "Qualità minima"
L["Movable"] = "Spostabile"
L["Moved by other addon"] = "{addon} sposta la finestra del mercante. Sono le sue impostazioni a decidere se si può trascinare."
L["Need"] = "Necessario"
L["Only usable items"] = "Solo oggetti utilizzabili"
L["Options button"] = "Pulsante opzioni"
L["Plugin_CanIMogIt_Desc"] = [=[Questo plugin corregge la sovrapposizione di icone negli oggetti dei mercanti quando sono applicati diversi filtri.

Non ci sono opzioni.]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Remember Window Position"] = "Ricorda la posizione della finestra"
L["Remember Window Position Desc"] = "Apre la finestra del mercante dove l'hai spostata l'ultima volta, anche dopo un ricaricamento o una disconnessione, su tutti i tuoi personaggi. Senza questa opzione una finestra spostata resta lì fino al prossimo ricaricamento. Disattivarla riporta la finestra dove la mette Blizzard."
L["Reset Position"] = "Ripristina la posizione"
L["Reset Position Desc"] = "Riporta la finestra del mercante dove la mette Blizzard."
L["Reset Position other addon"] = "{addon} lascia una finestra spostata in questa sessione al suo posto fino al prossimo ricaricamento."
L["Resize grip"] = "Ridimensiona"
L["Resize grip Desc"] = "Trascina per aggiungere o togliere colonne e righe."
L["Rows"] = "Righe"
L["Rows first"] = "Prima righe"
L["Set custom"] = "Imposta personalizzato"
L["Show options button"] = "Mostra il pulsante opzioni"
L["Show options button Desc"] = "Mostra / nascondi il pulsante opzioni nella finestra del mercante."
L["Window"] = "Finestra"
L["Buttons"] = "Pulsanti"
L["Columns Desc"] = "Imposta quante colonne di oggetti mostra la finestra del mercante."
L["Currency Abbreviate Desc"] = "Abbrevia le grandi quantità di valuta in migliaia (k) o milioni (m)."
L["Direction Desc"] = "Imposta se gli oggetti del mercante riempiono la griglia riga per riga o colonna per colonna."
L["Filter and search"] = "Filtro e ricerca"
L["Gold total Desc"] = "Mostra quanto costa tutto ciò che è nell'elenco accanto all'oro che hai. Senza questa opzione si vede solo il tuo oro."
L["Grid"] = "Griglia"
L["Hide currencies you have none of Desc"] = "Nasconde le valute che non possiedi. Gli oggetti usati come pagamento si vedono sempre."
L["Housing Quantity Desc"] = "Imposta quante copie di una decorazione devi possedere perché conti come collezionata (da 1 a 999)."
L["Money Abbreviate Desc"] = "Abbrevia le grandi quantità d'oro in migliaia (k) o milioni (m)."
L["Money Colored Desc"] = "Colora le quantità d'oro, argento e rame."
L["Money Gold Only Desc"] = "Nasconde l'argento e il rame."
L["Money Label Desc"] = "Imposta che cosa segue ogni quantità d'oro, argento e rame: niente, una lettera o una moneta."
L["Open options"] = "Apri le opzioni"
L["RememberFilter Desc"] = "Apre ogni mercante con l'ultimo filtro usato. Senza questa opzione un mercante si apre con tutti gli oggetti."
L["RememberSearch Desc"] = "Conserva il testo di ricerca quando apri di nuovo lo stesso mercante."
L["RememberSearchBetweenVendors Desc"] = "Conserva il testo di ricerca anche presso tutti gli altri mercanti."
L["Rows Desc"] = "Imposta quante righe di oggetti mostra la finestra del mercante."
L["Section Bulk"] = "Compra più di una pila alla volta."
L["Section Buttons"] = "L'ingranaggio nella finestra del mercante e l'icona della minimappa."
L["Section Collected"] = "Evidenzia nell'elenco del mercante ciò che hai già."
L["Section Credits"] = "Le persone che hanno aiutato a creare questo addon."
L["Section Filter"] = "Che cosa ricorda la finestra del mercante e quando una decorazione conta come collezionata."
L["Section Grid"] = "Quanti oggetti mostra la finestra del mercante e in quale ordine."
L["Section Plugins"] = "Come Extended Vendor UI funziona con gli altri tuoi addon."
L["Section Profiles"] = "Conserva più gruppi di impostazioni e filtri e passa dall'uno all'altro."
L["Section Tokens"] = "La barra in basso con l'oro e le valute che il mercante chiede."
L["Section Window"] = "Sposta la finestra del mercante e tienila al suo posto."
L["Settings page text"] = "Le opzioni, ognuna con una spiegazione, sono nella finestra propria dell'addon."
L["Settings page ways"] = "Si apre anche con /kevu e con un clic destro sull'icona della minimappa."
L["Thousands Separator Desc"] = "Imposta che cosa separa le migliaia nelle quantità d'oro e di valuta."
L["Token Format Desc"] = "Imposta che cosa mostra la barra per ogni valuta: quanto costano insieme gli oggetti dell'elenco, quanto hai, o entrambi."
L["Vendor window"] = "Finestra del mercante"
L["Arsenals"] = "Arsenali"
L["Both"] = "Entrambi"
L["Bulk Purchase"] = "Acquisto in blocco"
L["Buy"] = "Acquista"
L["Default filters"] = "Filtri predefiniti"
L["Deselect All"] = "Deseleziona tutto"
L["Direction"] = "Direzione"
L["Enable bulk purchase"] = "Attiva l'acquisto in blocco"
L["Enable bulk purchase Desc"] = "Fai clic tenendo premuto Maiusc su un oggetto del mercante per aprire la finestra di acquisto in blocco."
L["Ensembles"] = "Completi"
L["Enter housing quantity"] = "Inserisci la quantità di decorazioni (1-999):"
L["Enter number of columns"] = "Inserisci il numero di colonne (2-99):"
L["Enter number of rows"] = "Inserisci il numero di righe (1-99):"
L["Filters"] = "Filtri"
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI non funziona con l'interfaccia per controller di WoW Forever, quindi non è stato caricato. Per usarlo, disattiva l'interfaccia per controller nella pagina Controller delle opzioni di gioco e digita /reload."
L["ForeverGamepadReload"] = "L'interfaccia per controller di WoW Forever è attiva ed Extended Vendor UI non funziona con essa. Digita /reload per usare la finestra del mercante di Blizzard."
L["Hide currencies you have none of"] = "Nascondi le valute che non possiedi"
L["Housing"] = "Alloggi"
L["Housing Quantity"] = "Quantità di decorazioni"
L["Illusions"] = "Illusioni (sperimentale)"
L["Max"] = "Max"
L["Maximum purchase"] = "Acquisto massimo"
L["Mounts"] = "Cavalcature"
L["Nothing to repair"] = "Niente da riparare"
L["Only show"] = "Mostra solo"
L["Other"] = "Altro"
L["Partial stack"] = "Pila parziale"
L["Pets"] = "Mascotte"
L["Plugin_EllesmereUI_Desc"] = [=[Questo plugin dà agli oggetti del mercante la skin del mercante di EllesmereUI e mostra i livelli oggetto.

Non ci sono opzioni.]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI non funziona con la modalità elenco del mercante di EllesmereUI, quindi non è stato caricato.

Per usare Extended Vendor UI, disattiva Show As List nelle opzioni del mercante di EllesmereUI.]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[Ognuna delle opzioni qui sotto è controllata da ElvUI ed è puramente informativa.

Per cambiarle, vai in Menu di gioco -> ElvUI -> Skins e seleziona le opzioni desiderate. Vedi in ogni opzione qui sotto che cosa selezionare.
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "Skin del mercante"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[Applica la skin di ElvUI alla finestra del mercante.
-> Blizzard + Merchant Frame]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "Skin di altri riquadri"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[Applica la skin di ElvUI al menu dei filtri e al menu delle opzioni.
-> Blizzard + Misc Frames]=]
L["Plugin_ElvUI_SkinTooltip"] = "Skin dei tooltip"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[Applica la skin di ElvUI ai tooltip.
-> Blizzard + Tooltip]=]
L["Plugin_GW2UI_Desc"] = [=[Questo plugin dà agli oggetti del mercante la skin del mercante di GW2 UI.

Non ci sono opzioni.]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_Scrap_Desc"] = [=[Questo plugin tiene il pulsante di Scrap dentro la finestra del mercante, accanto ai pulsanti di riparazione, sui client Classic.

Non ci sono opzioni.]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Plugin_TransmogLootHelper_Desc"] = [=[Questo plugin tiene aggiornate le icone sovrapposte di Transmog Loot Helper sugli oggetti del mercante quando cambia la pagina, il filtro o la ricerca. Richiede Transmog Loot Helper 12.1.5-02 o successivo.

Non ci sono opzioni.]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = "Ricette"
L["Recipes my other characters know"] = "Ricette conosciute dai miei altri personaggi"
L["RememberFilter"] = "Ricorda il filtro"
L["RememberSearch"] = "Ricorda la ricerca"
L["RememberSearchBetweenVendors"] = "Ricorda la ricerca tra i mercanti"
L["Repair all items with guild money"] = "Ripara tutti gli oggetti con il denaro della gilda"
L["Reverse order"] = "Ordine inverso"
L["Select All"] = "Seleziona tutto"
L["Show Hide option"] = "Mostra l'opzione '{hide}'"
L["Show Hide option Desc"] = "Mostra l'opzione '{hide}' nel menu a discesa del {optionsButton}."
L["Show purchase confirmation"] = "Mostra la conferma d'acquisto"
L["Show purchase confirmation Desc"] = "Mostra una finestra di conferma quando acquisti più di una pila."
L["Sort by"] = "Ordina per"
L["Sort_GoldPrice"] = "Prezzo in oro"
L["Sort_Quality"] = "Qualità"
L["Sort_TokenPrice"] = "Prezzo in valute"
L["Sort_Vendor"] = "Ordine del mercante"
L["Stack"] = "Pila"
L["Stack purchase"] = "Acquisto per pila"
L["Stack size"] = "Dimensione della pila"
L["Token Banner"] = "Barra delle valute"
L["Token Format"] = "Formato delle valute"
L["Toys"] = "Giocattoli"
L["Vendor has"] = "Il mercante ha"
L["You can afford"] = "Puoi permetterti"
L["You can fit"] = "Entrano nelle borse"