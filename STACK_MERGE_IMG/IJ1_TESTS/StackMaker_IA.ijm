// Demander le répertoire principal et le répertoire de sortie
inputDir = getDirectory("Choisir le répertoire principal contenant les sous-répertoires");
outputDir = getDirectory("Choisir le répertoire de sortie");

// Importer Bio-Formats
run("Bio-Formats Macro Extensions");

// Fonction récursive pour parcourir les répertoires
function processDirectory(currentDir, outputBaseDir) {
    items = getFileList(currentDir);
    GFP_files = newArray();
    SIR_files = newArray();

    for (i = 0; i < items.length; i++) {
        itemPath = currentDir + items[i];
        if (File.isDirectory(itemPath)) {
            processDirectory(itemPath, outputBaseDir);
        } else if (endsWith(items[i], "o.tif") || endsWith(items[i], "o.tiff")) {
            if (indexOf(items[i], "GFPo") != -1) {
                GFP_files = Array.concat(GFP_files, itemPath);
            } else if (indexOf(items[i], "SIRo") != -1) {
                SIR_files = Array.concat(SIR_files, itemPath);
            }
        }
    }

    // Debug : Affiche le nombre de fichiers trouvés
    print("Dans " + currentDir + " : " + GFP_files.length + " GFPo et " + SIR_files.length + " SIRo trouvés.");

    if (GFP_files.length > 0 && SIR_files.length > 0) {
        // Trier les fichiers par numéro
        GFP_files = sortFilesByNumber(GFP_files);
        SIR_files = sortFilesByNumber(SIR_files);

        // Vérifier l'égalité des nombres d'images
        if (GFP_files.length != SIR_files.length) {
            print("Erreur: Nombre d'images GFPo/SIRo différent dans " + currentDir);
            return;
        }

        // Créer les stacks
        GFP_stack = createChannelStack(GFP_files, "GFP_stack");
        SIR_stack = createChannelStack(SIR_files, "SIR_stack");

        // Fusionner les canaux (rouge = SIRo, vert = GFPo)
        run("Merge Channels...", "c1=[" + SIR_stack + "] c2=[" + GFP_stack + "] create");
        mergedTitle = "Merged";
        rename(mergedTitle);
        run("RGB Color");

        // Sauvegarder
        dirName = File.getName(currentDir.substring(0, currentDir.length - 1));
        saveAs("Tiff", outputBaseDir + dirName + ".tiff");
        
        // Nettoyage
        close(GFP_stack);
        close(SIR_stack);
        close(mergedTitle);
    }
}

// Fonction de tri des fichiers par numéro
function sortFilesByNumber(files) {
    for (i = 0; i < files.length; i++) {
        for (j = i+1; j < files.length; j++) {
            if (extractNumber(files[i]) > extractNumber(files[j])) {
                temp = files[i];
                files[i] = files[j];
                files[j] = temp;
            }
        }
    }
    return files;
}

function extractNumber(path) {
    matches = split(File.getName(path), "[^0-9]");
    for (i=0; i<matches.length; i++) {
        if (matches[i].length > 0) return parseInt(matches[i]);
    }
    return 0;
}

function createChannelStack(filePaths, stackTitle) {
    for (i = 0; i < filePaths.length; i++) {
        run("Bio-Formats Importer", "open=[" + filePaths[i] + "] autoscale color_mode=Grayscale");
        if (i == 0) {
            rename(stackTitle);
        } else {
            run("Add Image...", "image=[" + getTitle() + "] stack=[" + stackTitle + "]");
            close();
        }
    }
    return stackTitle;
}

// Initialisation
setBatchMode(false); // Pour debug, mettez true si tout fonctionne
processDirectory(inputDir, outputDir);
setBatchMode(false);
