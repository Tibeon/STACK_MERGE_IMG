// StackMaker_BT_Merge_v2.ijm
// Version améliorée pour le traitement de time-lapse microscopy

// Importer Bio-Formats
run("Bio-Formats Macro Extensions");

// Fonction principale pour traiter un sous-répertoire
function processDirectory(currentDir, outputDir) {
    // Vérifier si le répertoire existe
    if (!File.exists(currentDir)) {
        print("Erreur: Le répertoire " + currentDir + " n'existe pas");
        return;
    }

    // Extraire le nom du sous-répertoire
    dirName = File.getName(currentDir.substring(0, currentDir.length - 1));
    print("Traitement du répertoire: " + dirName);

    // Trouver tous les fichiers SIRo et GFPo
    sirFiles = newArray();
    gfpFiles = newArray();
    
    items = getFileList(currentDir);
    for (i = 0; i < items.length; i++) {
        filePath = currentDir + items[i];
        if (endsWith(items[i], "SIRo.tif") || endsWith(items[i], "SIRo.tiff")) {
            sirFiles = newArray(filePath);
        } else if (endsWith(items[i], "GFPo.tif") || endsWith(items[i], "GFPo.tiff")) {
            gfpFiles = newArray(filePath);
        }
    }

    // Vérifier que nous avons les fichiers nécessaires
    if (sirFiles.length == 0 || gfpFiles.length == 0) {
        print("Erreur: Pas assez de fichiers dans " + currentDir);
        return;
    }

    // Vérifier que nous avons le même nombre de fichiers pour chaque canal
    if (sirFiles.length != gfpFiles.length) {
        print("Erreur: Le nombre de fichiers SIRo et GFPo ne correspond pas dans " + currentDir);
        return;
    }

    // Trier les fichiers par temps (2e groupe de 5 chiffres)
    function sortByTime(files) {
        // Créer un tableau temporaire avec les temps
        tempFiles = newArray();
        
        // Extraire les temps et les chemins
        for (i = 0; i < files.length; i++) {
            fileName = File.getName(files[i]);
            time = substring(fileName, 6, 11);
            tempFiles = newArray(time + "_" + files[i]);
        }
        
        // Trier le tableau temporaire
        tempFiles = sort(tempFiles);
        
        // Créer le tableau trié
        sortedFiles = newArray();
        for (i = 0; i < tempFiles.length; i++) {
            // Extraire le chemin
            path = substring(tempFiles[i], 12);
            sortedFiles = newArray(path);
        }
        return sortedFiles;
    }

    sirFiles = sortByTime(sirFiles);
    gfpFiles = sortByTime(gfpFiles);

    // Créer les stacks pour chaque canal
    function createStack(files, channelName) {
        for (i = 0; i < files.length; i++) {
            run("Bio-Formats Importer", "open=[" + files[i] + "] autoscale view=Hyperstack stack_order=XYCZT");
        }
        run("Concatenate...", "all_open open");
        saveAs("Tiff", outputDir + "\\" + dirName + "_" + channelName + "_stack.tiff");
        close("*");
    }

    print("Création des stacks pour " + dirName);
    createStack(sirFiles, "SIRo");
    createStack(gfpFiles, "GFPo");

    // Fusionner les stacks
    run("Bio-Formats Importer", "open=[" + outputDir + "\\" + dirName + "_SIRo_stack.tiff] autoscale view=Hyperstack stack_order=XYCZT");
    run("Bio-Formats Importer", "open=[" + outputDir + "\\" + dirName + "_GFPo_stack.tiff] autoscale view=Hyperstack stack_order=XYCZT");
    
    // Fusionner les canaux
    run("Merge Channels...", "c1=Red c2=Green create keep");
    saveAs("Tiff", outputDir + "\\" + dirName + "_merge_stack.tiff");
    close("*");
    
    print("Terminé pour " + dirName);
}

// Fonction récursive pour parcourir les sous-répertoires
function processSubdirectories(rootDir, outputDir) {
    items = getFileList(rootDir);
    
    for (i = 0; i < items.length; i++) {
        itemPath = rootDir + items[i];
        
        if (File.isDirectory(itemPath)) {
            processDirectory(itemPath, outputDir);
        }
    }
}

// Programme principal
function main() {
    // Demander les répertoires
    inputDir = getDirectory("Choisir le répertoire principal contenant les sous-répertoires");
    outputDir = getDirectory("Choisir le répertoire de sortie");
    
    if (inputDir == "" || outputDir == "") {
        print("Annulation du traitement");
        return;
    }
    
    print("=== Début du traitement ===");
    print("Répertoire d'entrée: " + inputDir);
    print("Répertoire de sortie: " + outputDir);
    
    setBatchMode(true);
    processSubdirectories(inputDir, outputDir);
    setBatchMode(false);
    
    print("=== Fin du traitement ===");
}

// Exécuter le programme principal
main();
