# WBBC Annotation Scripts

A collection of bash scripts for annotating VCF files with WBBC (Westlake BioBank for Chinese) reference data, specifically adding Han Chinese population frequency information.

## Included Scripts

- `annotate_WBBC_frequencies.sh` - Main script for adding Han Chinese frequency annotations
- `fix_reference_chr_names.sh` - Fixes chromosome naming inconsistencies in reference files
- `fix_reference_headers.sh` - Repairs header information in reference VCF files
- `diagnose_annotation.sh` - Diagnostic script for troubleshooting annotation issues
- `fix_chr_sorting.sh` - Corrects chromosome sorting in VCF files

## Usage Requirements

**Citation Required**: If you use these scripts in your research, please cite:

1. **The original WBBC publication**:
   - Li et al. (2021). "The Westlake BioBank for Chinese (WBBC) Pilot Project: Overview and Design". *Journal of Human Genetics*, 66(7), 721-727.
   
2. **This GitHub repository**:
	bibtex
	@software{aliceyou3719_WBBC_annotation_2025,
	author = {Binxin You},
	title = {WBBC Annotation Scripts},
	year = {2025},
	publisher = {GitHub},
	journal = {GitHub repository},
	howpublished = {\url{https://github.com/aliceyou3719/WBBC_annotation}}
	}
## Prerequisites

- bcftools (v1.9 or higher)
- VCF files with GRCh37 coordinates
- WBBC reference files (available upon request from WBBC)

## Installation
git clone https://github.com/aliceyou3719/WBBC_annotation.git
cd WBBC_annotation
chmod +x *.sh


Annotate a VCF file with Han Chinese frequencies
./annotate_WBBC_frequencies.sh sample.vcf.gz output_directory/
## Script Details

### annotate_WBBC_frequencies.sh
Main annotation script that adds Han Chinese population frequency information to VCF files.

Usage:

./annotate_WBBC_frequencies.sh <input_vcf.gz> <output_directory>
### fix_reference_chr_names.sh
Fixes chromosome naming inconsistencies in WBBC reference files.

Usage:
bash
./fix_reference_chr_names.sh
## License

This work is licensed under the Creative Commons Attribution-NonCommercial 4.0 International License. For commercial use, please contact the WBBC consortium.

## Disclaimer

These scripts are provided as-is without warranty. Users are responsible for validating results in their own specific context.

## Support

For questions or issues, please open an issue on GitHub or contact the maintainer.

