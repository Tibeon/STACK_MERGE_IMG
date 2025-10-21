// "2024-07-24_ImageDeconvolution - BatchImage treatement - 64bits"
//
// 
// requires("1.48v"); 
   dir = getDirectory("Choose an input Directory ");
   dirout = getDirectory("Choose an output Directory ");
   dirusr = getDirectory("home");
   setBatchMode(true);
   myDir = dirout+"TEMP\\";
   File.makeDirectory(myDir);

   //run("Diffraction PSF 3D", "index=1.0003 numerical=0.75 wavelength=445 longitudinal=1 image=1000 slice=0 width,=840 height,=840 depth,=1 normalization=[Sum of pixel values = 1] title=PSF_DAPI");
   //saveAs(dirout+"\\TEMP\\PSF_DAPI.TIF");
   //close();
   run("Diffraction PSF 3D", "index=1.0003 numerical=0.75 wavelength=525 longitudinal=1 image=1000 slice=0 width,=840 height,=840 depth,=1 normalization=[Sum of pixel values = 1] title=PSF_FITC");
   saveAs(dirout+"\\TEMP\\PSF_FITC.TIF");
   close();
   //run("Diffraction PSF 3D", "index=1.0003 numerical=0.75 wavelength=605 longitudinal=1 image=1000 slice=0 width,=840 height,=840 depth,=1 normalization=[Sum of pixel values = 1] title=PSF_TRED");
   //saveAs(dirout+"\\TEMP\\PSF_TRED.TIF");
   //close();
   run("Diffraction PSF 3D", "index=1.0003 numerical=0.75 wavelength=680 longitudinal=1 image=1000 slice=0 width,=840 height,=840 depth,=1 normalization=[Sum of pixel values = 1] title=PSF_FRED");
   saveAs(dirout+"\\TEMP\\PSF_FRED.TIF");
   close();
   
   count = 0;
   countFiles(dir);
   n = 0;
   processFiles(dir);
   
   function countFiles(dir) {
      list = getFileList(dir);
      for (i=0; i<list.length; i++) {
          if (endsWith(list[i], "/"))
              countFiles(""+dir+list[i]);
          else
              count++;
      }
  }

   function processFiles(dir) {
      list = getFileList(dir);
      for (i=0; i<list.length; i++) {

          if (endsWith(list[i], "/"))
              processFiles(""+dir+list[i]);
          else {
             showProgress(n++, count);
             path = dir+list[i];
             processFile(path);
          }
      }
  }

  function processFile(path) {
    if (endsWith(path, ".tif")) {
	name=File.getName(path);
	parentdir = File.getParent(path);
	dirName = File.getName(parentdir);
	shortname = substring(name,0,indexOf(name,".tif"));
	channel = substring(name,12,indexOf(name,".tif"));
	imgIDnumber = substring(name,0,5);
	timeNumber = substring(name,6,11);
	subDirOut = dirout+dirName+"\\";
   	File.makeDirectory(subDirOut);
		if (channel == "SIR") {
			open(path);	
			//makeRectangle(160, 0, 1024, 1024);
			//run("Crop");
			save(subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"o.TIF");
  			close();
  			
			pathToBlurredImage = subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"o.TIF";
			pathToPsf = dirout+"\\TEMP\\PSF_FRED.TIF";
			pathToDeblurredImage = subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"d.TIF";
			boundary = "REFLEXIVE"; //available options: REFLEXIVE, PERIODIC, ZERO
			resizing = "AUTO"; // available options: AUTO, MINIMAL, NEXT_POWER_OF_TWO
			output = "SAME_AS_SOURCE"; // available options: SAME_AS_SOURCE, BYTE, SHORT, FLOAT  
			precision = "SINGLE"; //available options: SINGLE, DOUBLE
			threshold = "-1"; //if -1, then disabled
			maxIters = "100";
			nOfThreads = "8";
			showIter = "false";
			gamma = "0";
			filterXY = "1.0";
			normalize = "false";
			logMean = "false";
			antiRing = "true";
			changeThreshPercent = "0.000001";
			db = "false";
			detectDivergence = "true";
			call("edu.emory.mathcs.restoretools.iterative.ParallelIterativeDeconvolution2D.deconvolveWPL", pathToBlurredImage, pathToPsf, pathToDeblurredImage, boundary, resizing, output, precision, threshold, maxIters, nOfThreads, showIter, gamma, filterXY, normalize, logMean, antiRing, changeThreshPercent, db, detectDivergence);
			}
		if (channel == "GFP") {
			open(path);	
			//makeRectangle(160, 0, 1024, 1024);
			//run("Crop");
			save(subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"o.TIF");
  			close();
  			
			pathToBlurredImage = subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"o.TIF";
			pathToPsf = dirout+"\\TEMP\\PSF_FITC.TIF";
			pathToDeblurredImage = subDirOut+"\\"+imgIDnumber+"_"+timeNumber+"_"+channel+"d.TIF";
			boundary = "REFLEXIVE"; //available options: REFLEXIVE, PERIODIC, ZERO
			resizing = "AUTO"; // available options: AUTO, MINIMAL, NEXT_POWER_OF_TWO
			output = "SAME_AS_SOURCE"; // available options: SAME_AS_SOURCE, BYTE, SHORT, FLOAT  
			precision = "SINGLE"; //available options: SINGLE, DOUBLE
			threshold = "-1"; //if -1, then disabled
			maxIters = "100";
			nOfThreads = "8";
			showIter = "false";
			gamma = "0";
			filterXY = "1.0";
			normalize = "false";
			logMean = "false";
			antiRing = "true";
			changeThreshPercent = "0.000001";
			db = "false";
			detectDivergence = "true";
			call("edu.emory.mathcs.restoretools.iterative.ParallelIterativeDeconvolution2D.deconvolveWPL", pathToBlurredImage, pathToPsf, pathToDeblurredImage, boundary, resizing, output, precision, threshold, maxIters, nOfThreads, showIter, gamma, filterXY, normalize, logMean, antiRing, changeThreshPercent, db, detectDivergence);
			}
     	}
    }
  //File.delete(dirout+"\\TEMP\\PSF_DAPI.TIF");
  File.delete(dirout+"\\TEMP\\PSF_FITC.TIF");
  //File.delete(dirout+"\\TEMP\\PSF_TRED.TIF");
  File.delete(dirout+"\\TEMP\\PSF_FRED.TIF");
  File.delete(dirout+"\\TEMP");
  selectWindow("Log");
  saveAs("Text", dirout+"\\Log.txt");
