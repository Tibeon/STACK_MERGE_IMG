// Demander le répertoire principal et le répertoire de sortie
inputDir = getDirectory("Choisir le répertoire principal contenant les sous-répertoires");
outputDir = getDirectory("Choisir le répertoire de sortie");

// Importer Bio-Formats
run("Bio-Formats Macro Extensions");

// Fonction récursive pour parcourir les répertoires
function processDirectory_SIRo(currentDir, outputBaseDir) {
    items = getFileList(currentDir);
    filePaths = newArray();

    for (i = 0; i < items.length; i++) {
        itemPath = currentDir + items[i];

        if (File.isDirectory(itemPath)) {
            processDirectory_SIRo(itemPath, outputBaseDir); // On garde le même outputDir
        } else if (endsWith(items[i], "o.tif") || endsWith(items[i], "o.tiff")) {
            filePaths = Array.concat(filePaths, itemPath);
        }
    }

    // Si des fichiers SIRo.tiff ont été trouvés, ouvrir en composite et assembler
    if (filePaths.length > 0) {
        // Extraire le nom du sous-répertoire courant (sans slash final)
        dirName = File.getName(currentDir.substring(0, currentDir.length - 1));
        for (j = 0; j < filePaths.length; j++) {
			if (endsWith(filePaths[j], "SIRo.tif") || endsWith(filePaths[j], "SIRo.tiff")) {
        	run("Bio-Formats Importer", "open=[" + filePaths[j] + "] autoscale view=Hyperstack stack_order=XYCZT"); //color_mode=Composite
        	}
        }
        run("Concatenate...", "all_open open");
        saveAs("Tiff", outputBaseDir + "/" + dirName + "_SIRo_stack.tiff");
        close("*"); 
    }
         //run("RGB Color", "frames");
         //saveAs("Tiff", outputBaseDir + "/" + dirName + "_stack.tiff");
         //close("*");
}

// Fonction récursive pour parcourir les répertoires
function processDirectory_GFPo(currentDir, outputBaseDir) {
    items = getFileList(currentDir);
    filePaths = newArray();

    for (i = 0; i < items.length; i++) {
        itemPath = currentDir + items[i];

        if (File.isDirectory(itemPath)) {
            processDirectory_GFPo(itemPath, outputBaseDir); // On garde le même outputDir
        } else if (endsWith(items[i], "o.tif") || endsWith(items[i], "o.tiff")) {
            filePaths = Array.concat(filePaths, itemPath);
        }
    }

    // Si des fichiers GFPo.tiff ont été trouvés, ouvrir en composite et assembler
    if (filePaths.length > 0) {
        // Extraire le nom du sous-répertoire courant (sans slash final)
        dirName = File.getName(currentDir.substring(0, currentDir.length - 1));
        for (j = 0; j < filePaths.length; j++) {
			if (endsWith(filePaths[j], "GFPo.tif") || endsWith(filePaths[j], "GFPo.tiff")) {
        	run("Bio-Formats Importer", "open=[" + filePaths[j] + "] autoscale view=Hyperstack stack_order=XYCZT"); //color_mode=Composite
        	}
        }
        run("Concatenate...", "all_open open");
        saveAs("Tiff", outputBaseDir + "/" + dirName + "_GFPo_stack.tiff");
        close("*"); 
    }
         //run("RGB Color", "frames");
         //saveAs("Tiff", outputBaseDir + "/" + dirName + "_stack.tiff");
         //close("*");
}

// Initialisation
setBatchMode(false);
processDirectory_SIRo(inputDir, outputDir);
processDirectory_GFPo(inputDir, outputDir);

   count = 0;
   countFiles(outputDir);
   n = 0;
   processFiles(outputDir);
   
   function countFiles(outputDir) {
      list = getFileList(outputDir);
      for (i=0; i<list.length; i++) {
          if (endsWith(list[i], "/"))
              countFiles(""+outputDir+list[i]);
          else
              count++;
      }
  }
   function processFiles(outputDir) {
      list = getFileList(outputDir);
      for (i=0; i<list.length; i++) {
	path = outputDir+list[i];
	name=File.getName(path);
	shortname = substring(name,0,indexOf(name,".tif"));
	condtname = substring(name,0,4);
	open(path);
	File.delete(path);
	path = outputDir+list[i+1];
	open(path);
	File.delete(path);
	run("Merge Channels...", "c1=" + condtname + "_SIRo_stack.tiff c2=" + condtname + "_GFPo_stack.tiff");
	save(outputDir+"\\"+shortname+"RGB.TIF");
  	close();
	i=i+1;	

          }
      }

setBatchMode(false);
