// "2022-02-02_ImageDeconvolution - BatchImage treatement - 64bits"
//
// 
// requires("1.53c"); 
   DirIn = getDirectory("Choose an input Directory ");
   DirOut = getDirectory("Choose an output Directory ");
   DirUsr = getDirectory("home");
   setBatchMode(true);

   myDir = DirOut+"TEMP\\";
   File.makeDirectory(myDir);

   run("Diffraction PSF 3D", "index=1.515 numerical=1.40 wavelength=450 longitudinal=1 image=103.58 slice=250 width,=1024 height,=1024 depth,=31 normalization=[Sum of pixel values = 1] title=PSF_DAPI");
   saveAs(DirOut+"\\TEMP\\PSF_DAPI.TIF");
   close();
   run("Diffraction PSF 3D", "index=1.515 numerical=1.40 wavelength=525 longitudinal=1 image=103.58 slice=250 width,=1024 height,=1024 depth,=31 normalization=[Sum of pixel values = 1] title=PSF_FITC");
   saveAs(DirOut+"\\TEMP\\PSF_FITC.TIF");
   close();
   run("Diffraction PSF 3D", "index=1.515 numerical=1.40 wavelength=595 longitudinal=1 image=103.58 slice=250 width,=1024 height,=1024 depth,=31 normalization=[Sum of pixel values = 1] title=PSF_TRED");
   saveAs(DirOut+"\\TEMP\\PSF_TRED.tif");
   close();
      
   count = 0;
   countFiles(DirIn);
   n = 0;
   processFiles(DirIn);
   
   function countFiles(DirIn) {
      list = getFileList(DirIn);
      for (i=0; i<list.length; i++) {
          if (endsWith(list[i], "/"))
              countFiles(""+DirIn+list[i]);
          else
              count++;
      }
  }

   function processFiles(DirIn) {
      list = getFileList(DirIn);
      for (i=0; i<list.length; i++) {

          if (endsWith(list[i], "/"))
              processFiles(""+DirIn+list[i]);
          else {
             showProgress(n++, count);
             path = DirIn+list[i];
             processFile(path);
          }
      }
  }

  function processFile(path) {
    if (endsWith(path, ".nd2")) {
	name=File.getName(path);
	parentdir = File.getParent(path);
	dirName = File.getName(parentdir);
	shortname = substring(name,0,indexOf(name,".nd2"));
	subDirOut = DirOut+dirName+"\\";
	expCondDirOut = subDirOut+shortname+"\\";
   	File.makeDirectory(subDirOut);
   	File.makeDirectory(expCondDirOut);
   	run("Bio-Formats Importer", "open=path open_all_series autoscale color_mode=Default view=Hyperstack stack_order=XYCZT");
   	for (i=0; i<10; i++) {
		run("Split Channels");

	// TRED : AF568 >> Mitochondria //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
		run("16-bit");
		run("Multiply...", "value=16 stack");
		setSlice(15);
		setMinAndMax(0, 65535);
		save(expCondDirOut+"\\"+i+"_TREDo.tif");
   		close();
   	
   	//if (endsWith(path, "DAPI.TIF")) {
			//open(path);	
			//makeRectangle(160, 0, 1024, 1024);
			//run("Crop");
			//save(subDirOut+"\\"+shortname+"o.TIF");
			//for (i=0; i<19; i++) {
          	//run("Duplicate...", " "); 
          	//}
          	//run("Images to Stack", "name=Stack title=[] use");
          	//saveAs(DirOut+"\\TEMP\\DAPI.TIF");
  			//close();
  			
		pathToBlurredImage = expCondDirOut+"\\"+i+"_TREDo.tif";     // DirIn+"\\TEMP\\+shortname+_TRED.TIF"; // pathToBlurredImage = DirOut+"\\TEMP\\DAPI.TIF";
		pathToPsf = DirOut+"\\TEMP\\PSF_TRED.tif";  
		pathToDeblurredImage = expCondDirOut+"\\"+i+"_TREDd.tif";	//pathToDeblurredImage = DirOut+"\\TEMP\\DAPI_DECONV.TIF";	
		boundary = "REFLEXIVE"; //available options: REFLEXIVE, PERIODIC, ZERO
		resizing = "AUTO"; // available options: AUTO, MINIMAL, NEXT_POWER_OF_TWO
		output = "FLOAT"; // available options: SAME_AS_SOURCE, BYTE, SHORT, FLOAT  
		precision = "SINGLE"; //available options: SINGLE, DOUBLE
		threshold = "-1"; //if -1, then disabled
		maxIters = "20";
		nOfThreads = "16";
		showIter = "false";
		gamma = "0";
		filterXY = "1.0";
		filterZ = "1.0";
		normalize = "true";
		logMean = "false";
		antiRing = "true";
		changeThreshPercent = "0.1";
		db = "false";
		detectDivergence = "true";
		call("edu.emory.mathcs.restoretools.iterative.ParallelIterativeDeconvolution3D.deconvolveWPL", pathToBlurredImage, pathToPsf, pathToDeblurredImage, boundary, resizing, output, precision, threshold, maxIters, nOfThreads, showIter, gamma, filterXY, filterZ, normalize, logMean, antiRing, changeThreshPercent, db, detectDivergence);
		open(expCondDirOut+"\\"+i+"_TREDd.tif");
		setSlice(15);
		resetMinAndMax();
		run("16-bit");
		setSlice(15);
		resetMinAndMax();
		save(expCondDirOut+"\\"+i+"_TREDd.tif");
		close();
		//setMinAndMax(0, 65536);
		//File.delete(DirOut+"\\TEMP\\"+shortname+"_"+i+"_TRED.tif");
			//open(DirOut+"\\TEMP\\DAPI_DECONV.TIF");	
			//run("Grouped ZProjector", "group=20 projection=[Max Intensity]");
			
			//save(subDirOut+"\\"+shortname+"d.TIF");
			//close();
			//close();
			//File.delete(DirOut+"\\TEMP\\DAPI_DECONV.TIF");
   	
   	//if (endsWith(path, "DAPI.TIF")) {
			//open(path);	
			//makeRectangle(160, 0, 1024, 1024);
			//run("Crop");
			//save(subDirOut+"\\"+shortname+"o.TIF");
			//for (i=0; i<19; i++) {
          	//run("Duplicate...", " "); 
          	//}
          	//run("Images to Stack", "name=Stack title=[] use");
          	//saveAs(DirOut+"\\TEMP\\DAPI.TIF");
  			//close();

  	// FITC : AF488 nm >> BrdU/dsDNA labelling //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
		run("16-bit");
		run("Multiply...", "value=16 stack");
		setSlice(15);
		setMinAndMax(0, 65535);
		save(expCondDirOut+"\\"+i+"_FITCo.tif");
   		close();
  	
		pathToBlurredImage = expCondDirOut+"\\"+i+"_FITCo.tif";     // DirIn+"\\TEMP\\+shortname+_TRED.TIF"; // pathToBlurredImage = DirOut+"\\TEMP\\DAPI.TIF";
		pathToPsf = DirOut+"\\TEMP\\PSF_FITC.tif";  
		pathToDeblurredImage = expCondDirOut+"\\"+i+"_FITCd.tif";	//pathToDeblurredImage = DirOut+"\\TEMP\\DAPI_DECONV.TIF";	
		boundary = "REFLEXIVE"; //available options: REFLEXIVE, PERIODIC, ZERO
		resizing = "AUTO"; // available options: AUTO, MINIMAL, NEXT_POWER_OF_TWO
		output = "FLOAT"; // available options: SAME_AS_SOURCE, BYTE, SHORT, FLOAT  
		precision = "SINGLE"; //available options: SINGLE, DOUBLE
		threshold = "-1"; //if -1, then disabled
		maxIters = "20";
		nOfThreads = "16";
		showIter = "false";
		gamma = "0";
		filterXY = "1.0";
		filterZ = "1.0";
		normalize = "true";
		logMean = "false";
		antiRing = "true";
		changeThreshPercent = "0.1";
		db = "false";
		detectDivergence = "true";
		call("edu.emory.mathcs.restoretools.iterative.ParallelIterativeDeconvolution3D.deconvolveWPL", pathToBlurredImage, pathToPsf, pathToDeblurredImage, boundary, resizing, output, precision, threshold, maxIters, nOfThreads, showIter, gamma, filterXY, filterZ, normalize, logMean, antiRing, changeThreshPercent, db, detectDivergence);
		open(expCondDirOut+"\\"+i+"_FITCd.tif");
		setSlice(15);
		resetMinAndMax();
		run("16-bit");
		setSlice(15);
		resetMinAndMax();
		save(expCondDirOut+"\\"+i+"_FITCd.tif");
		close();
		//File.delete(DirOut+"\\TEMP\\"+shortname+"_"+i+"_FITC.tif");

	// DAPI //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
		run("16-bit");
		run("Multiply...", "value=16 stack");
		setSlice(15);
		setMinAndMax(0, 65535);
		save(expCondDirOut+"\\"+i+"_DAPIo.tif");
   		close();
  	
		pathToBlurredImage = expCondDirOut+"\\"+i+"_DAPIo.tif";     // DirIn+"\\TEMP\\+shortname+_TRED.TIF"; // pathToBlurredImage = DirOut+"\\TEMP\\DAPI.TIF";
		pathToPsf = DirOut+"\\TEMP\\PSF_DAPI.tif";  
		pathToDeblurredImage = expCondDirOut+"\\"+i+"_DAPId.tif";	//pathToDeblurredImage = DirOut+"\\TEMP\\DAPI_DECONV.TIF";	
		boundary = "REFLEXIVE"; //available options: REFLEXIVE, PERIODIC, ZERO
		resizing = "AUTO"; // available options: AUTO, MINIMAL, NEXT_POWER_OF_TWO
		output = "FLOAT"; // available options: SAME_AS_SOURCE, BYTE, SHORT, FLOAT  
		precision = "SINGLE"; //available options: SINGLE, DOUBLE
		threshold = "-1"; //if -1, then disabled
		maxIters = "2";
		nOfThreads = "16";
		showIter = "false";
		gamma = "0";
		filterXY = "1.0";
		filterZ = "1.0";
		normalize = "true";
		logMean = "false";
		antiRing = "true";
		changeThreshPercent = "0.1";
		db = "false";
		detectDivergence = "true";
		call("edu.emory.mathcs.restoretools.iterative.ParallelIterativeDeconvolution3D.deconvolveWPL", pathToBlurredImage, pathToPsf, pathToDeblurredImage, boundary, resizing, output, precision, threshold, maxIters, nOfThreads, showIter, gamma, filterXY, filterZ, normalize, logMean, antiRing, changeThreshPercent, db, detectDivergence);
		open(expCondDirOut+"\\"+i+"_DAPId.tif");
		setSlice(15);
		resetMinAndMax();
		run("16-bit");
		setSlice(15);
		resetMinAndMax();
		//setMinAndMax(0, 65535);	
		save(expCondDirOut+"\\"+i+"_DAPId.tif");
		close();
		//File.delete(DirOut+"\\TEMP\\"+shortname+"_"+i+"_DAPI.tif");
			}

		}
  }
  //  }
  File.delete(DirOut+"\\TEMP\\PSF_DAPI.TIF");
  File.delete(DirOut+"\\TEMP\\PSF_FITC.TIF");
  File.delete(DirOut+"\\TEMP\\PSF_TRED.TIF");
  File.delete(DirOut+"\\TEMP");
  selectWindow("Log");
  saveAs("Text", DirOut+"\\Log.txt");
