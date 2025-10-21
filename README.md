# Stack Merge Image

Image processing tools for merging and manipulating image stacks using ImageJ/Fiji and Python.

## Project Structure

```
STACK_MERGE_IMG/
├── StackMerge_Img.py                    # Main Python script for image stack merging
├── IJ1_TESTS/                           # ImageJ macro tests
│   ├── StackMaker_BT.ijm                # Basic stack maker
│   ├── StackMaker_BT2.ijm               # Stack maker variant 2
│   ├── StackMaker_BT_Merge.ijm          # Stack maker with merge
│   ├── StackMaker_BT_Merge_v2.ijm       # Stack maker merge version 2
│   ├── StackMaker_IA.ijm                # ImageJ Analysis stack maker
│   └── fusion_images_3D.ijm             # 3D image fusion
└── PREVIOUS_EXEMPLES/                   # Reference examples
    ├── StackMaker.ijm                   # Original stack maker
    ├── NikonA1_Img_Deconv_3D_2-20-20_3Ch_16w.ijm
    └── PC_SpinDisk_Img_Deconvolution_WPL.ijm
```

## Requirements

### For Python Script
- Python 3.6+
- Image processing libraries (e.g., PIL, scikit-image, numpy)

### For ImageJ Macros
- ImageJ or Fiji
- Appropriate plugins for image processing

## Usage

### Python Script
```bash
python StackMerge_Img.py
```

### ImageJ Macros
1. Open ImageJ or Fiji
2. Go to `Plugins > Macros > Edit...`
3. Open the desired `.ijm` file
4. Run the macro

## Features

- Image stack creation and manipulation
- Multi-channel image merging
- 3D image fusion
- Deconvolution support
- Batch processing capabilities

## Notes

- Test macros in `IJ1_TESTS/` are for development and validation
- Reference examples in `PREVIOUS_EXEMPLES/` show previous implementations
- Macros are compatible with ImageJ 1.x syntax

## License

Image processing tools for research and analysis purposes.
