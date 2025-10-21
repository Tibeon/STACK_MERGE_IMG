// Macro ImageJ pour fusionner des images _GFPo_stack.tiff et _SIRo_stack.tiff
// Canal vert: _GFPo_stack.tiff
// Canal rouge: _SIRo_stack.tiff

// Demander le répertoire contenant les images
print("Veuillez sélectionner le dossier contenant les images _GFPo_stack.tiff et _SIRo_stack.tiff");
dirIn = getDirectory("Choisir le dossier");

// Obtenir la liste des fichiers dans le dossier
files = getFileList(dirIn);

// Trouver les noms des fichiers correspondants
conditionName = "";
for (i = 0; i < files.length; i++) {
    if (endsWith(files[i], "_GFPo_stack.tiff")) {
        conditionName = substring(files[i], 0, lengthOf(files[i]) - lengthOf("_GFPo_stack.tiff"));
        break;
    }
}

if (conditionName == "") {
    print("Erreur: Aucun fichier _GFPo_stack.tiff trouvé dans le dossier");
    exit();
}

// Vérifier la présence des fichiers nécessaires
if (!(File.exists(dirIn + conditionName + "_GFPo_stack.tiff") && File.exists(dirIn + conditionName + "_SIRo_stack.tiff"))) {
    print("Erreur: Les fichiers " + conditionName + "_GFPo_stack.tiff et " + conditionName + "_SIRo_stack.tiff ne sont pas présents dans le dossier sélectionné");
    exit();
}

// Charger les images
open(dirIn + conditionName + "_GFPo_stack.tiff");
open(dirIn + conditionName + "_SIRo_stack.tiff");

// Fusionner les canaux
run("Merge Channels...", "c1=" + conditionName + "_SIRo_stack.tiff c2=" + conditionName + "_GFPo_stack.tiff create keep");

// Sauvegarder l'image fusionnée
dirOut = dirIn;
saveAs("Tiff", dirOut + conditionName + "_fusion_stack.tiff");

// Fermer toutes les images
close(conditionName + "_GFPo_stack");
close(conditionName + "_SIRo_stack");
print("Fusion terminée avec succès!");
print("L'image fusionnée a été sauvegardée dans : " + dirOut + conditionName + "_fusion_stack.tiff");

// Demander les répertoires d'entrée et de sortie
dirIn = getDirectory("Choisir le dossier contenant les sous-dossiers");
dirOut = getDirectory("Choisir le dossier de sortie");

// Obtenir la liste des sous-dossiers
setBatchMode(true);
list = getFileList(dirIn);

for (i = 0; i < list.length; i++) {
    if (File.isDirectory(dirIn + list[i])) {
        // Pour chaque sous-dossier (condition expérimentale)
        conditionDir = dirIn + list[i];
        conditionName = list[i];
        
        // Obtenir la liste des fichiers dans le sous-dossier
        files = getFileList(conditionDir);
        
        // Créer une liste des identifiants uniques
        ids = newArray();
        for (j = 0; j < files.length; j++) {
            if (endsWith(files[j], "_GFPo.tif")) {
                id = substring(files[j], 0, 5);
                idFound = false;
                for (l = 0; l < ids.length; l++) {
                    if (ids[l] == id) {
                        idFound = true;
                        break;
                    }
                }
                if (!idFound) {
                    ids[ids.length] = id;
                }
            }
        }
        
        // Pour chaque identifiant, créer une stack
        for (k = 0; k < ids.length; k++) {
            currentId = ids[k];
            
            // Créer une nouvelle image RGB
            open(conditionDir + currentId + "_00001_GFPo.tif");
            run("8-bit");
            run("RGB Color");
            
            // Pour chaque temps (de 00001 à 00010)
            for (t = 1; t <= 10; t++) {
                timeStr = "0000" + toString(t);
                timeStr = substring(timeStr, lengthOf(timeStr)-4);
                
                // Charger les images GFPo et SIRo
                gfpFile = currentId + "_" + timeStr + "_GFPo.tif";
                sirFile = currentId + "_" + timeStr + "_SIRo.tif";
                
                if (File.exists(conditionDir + gfpFile) && File.exists(conditionDir + sirFile)) {
                    // Ouvrir l'image existante
                    open(conditionDir + gfpFile);
                    run("8-bit");
                    
                    // Ouvrir l'image SIRo
                    open(conditionDir + sirFile);
                    run("8-bit");
                    
                    // Fusionner les canaux
                    run("RGB Color");
                    
                    // Ajouter l'image à la stack
                    run("Add Slice");
                    
                    // Fermer les images temporaires
                    close();
                    close();
                }
            }
            
            // Sauvegarder la stack
            outputPath = dirOut + conditionName + "_" + currentId + "_stack.tif";
            saveAs("Tiff", outputPath);
            close();
        }
    }
}
