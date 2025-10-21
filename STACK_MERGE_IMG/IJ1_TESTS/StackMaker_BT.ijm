// Demander le répertoire principal et le répertoire de sortie
inputDir = getDirectory("Choisir le répertoire principal contenant les sous-répertoires");
outputDir = getDirectory("Choisir le répertoire de sortie");

// Importer Bio-Formats
run("Bio-Formats Macro Extensions");

// Fonction récursive pour parcourir les répertoires
function processDirectory(currentDir, outputBaseDir) {
    items = getFileList(currentDir);
    filePaths = newArray();

    for (i = 0; i < items.length; i++) {
        itemPath = currentDir + items[i];

        if (File.isDirectory(itemPath)) {
            processDirectory(itemPath, outputBaseDir); // On garde le même outputDir
        } else if (endsWith(items[i], "o.tif") || endsWith(items[i], "o.tiff")) {
            filePaths = Array.concat(filePaths, itemPath);
        }
    }

    // Si des fichiers .tiff ont été trouvés, ouvrir en composite et assembler
    if (filePaths.length > 0) {
        // Extraire le nom du sous-répertoire courant (sans slash final)
        dirName = File.getName(currentDir.substring(0, currentDir.length - 1));
        for (j = 0; j < filePaths.length; j++) {
        	 if (endsWith(items[i], "SIRo.tif") || endsWith(items[i], "SIRo.tiff")) {
            run("Bio-Formats Importer", "open=[" + filePaths[j] + "] autoscale color_mode=Composite view=Hyperstack stack_order=XYCZT");
           	run("Concatenate...", "all_open open");
           	}
         }
        //run("RGB Color", "frames");
        saveAs("Tiff", outputBaseDir + "/" + dirName + "_stack.tiff");
        close("*");
    }
}

// Initialisation
setBatchMode(false);
processDirectory(inputDir, outputDir);
setBatchMode(false);
