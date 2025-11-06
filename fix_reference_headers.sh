#!/bin/bash
# 文件名：fix_reference_headers.sh
# 功能：修复WBBC参考基因组文件的头信息

set -e

REF_DIR="/home/WBBC"
BACKUP_DIR="$REF_DIR/backup"

echo "开始修复参考基因组头信息..."
echo "参考目录: $REF_DIR"

# 创建备份目录
mkdir -p "$BACKUP_DIR"

# 创建头信息文件
cat > wbbc_header.txt << 'EOF'
##fileformat=VCFv4.2
##INFO=<ID=AC,Number=A,Type=Integer,Description="Allele count in genotypes">
##INFO=<ID=AF,Number=A,Type=Float,Description="Allele Frequency">
##INFO=<ID=AN,Number=1,Type=Integer,Description="Total number of alleles in genotypes">
##INFO=<ID=NS,Number=1,Type=Integer,Description="Number of samples with data">
##INFO=<ID=North_AF,Number=A,Type=Float,Description="Allele frequency in North Han Chinese">
##INFO=<ID=North_AN,Number=1,Type=Integer,Description="Total number of alleles in North Han Chinese">
##INFO=<ID=Central_AF,Number=A,Type=Float,Description="Allele frequency in Central Han Chinese">
##INFO=<ID=Central_AN,Number=1,Type=Integer,Description="Total number of alleles in Central Han Chinese">
##INFO=<ID=South_AF,Number=A,Type=Float,Description="Allele frequency in South Han Chinese">
##INFO=<ID=South_AN,Number=1,Type=Integer,Description="Total number of alleles in South Han Chinese">
##INFO=<ID=Lingnan_AF,Number=A,Type=Float,Description="Allele frequency in Lingnan Han Chinese">
##INFO=<ID=Lingnan_AN,Number=1,Type=Integer,Description="Total number of alleles in Lingnan Han Chinese">
##INFO=<ID=RR,Number=1,Type=Integer,Description="Reference homozygous count">
##INFO=<ID=RA,Number=1,Type=Integer,Description="Heterozygous count">
##INFO=<ID=AA,Number=1,Type=Integer,Description="Alternate homozygous count">
##INFO=<ID=DP,Number=1,Type=Integer,Description="Total Depth">
##INFO=<ID=VQSLOD,Number=1,Type=Float,Description="Variant Quality Score Log Odds">
EOF

# 为每个染色体文件添加头信息
for CHR in {1..22} X Y; do
    REF_VCF="$REF_DIR/WBBC.chr${CHR}.GRCh37.vcf.gz"
    
    if [ ! -f "$REF_VCF" ]; then
        echo "警告: 参考文件 $REF_VCF 不存在，跳过"
        continue
    fi
    
    echo "修复染色体 $CHR 的头信息..."
    
    # 备份原文件
    cp "$REF_VCF" "$BACKUP_DIR/"
    cp "$REF_VCF.tbi" "$BACKUP_DIR/" 2>/dev/null || true
    
    # 提取原有头信息中的非INFO部分
    bcftools view -h "$REF_VCF" | grep -v '##INFO=' > existing_header.txt
    
    # 合并头信息
    cat wbbc_header.txt existing_header.txt > new_header.txt
    
    # 重新构建VCF文件
    bcftools reheader -h new_header.txt "$REF_VCF" -o "${REF_VCF%.vcf.gz}_fixed.vcf.gz"
    
    # 替换原文件
    mv "${REF_VCF%.vcf.gz}_fixed.vcf.gz" "$REF_VCF"
    
    # 创建索引
    bcftools index "$REF_VCF"
    
    # 清理临时文件
    rm -f existing_header.txt new_header.txt
done

# 清理
rm -f wbbc_header.txt

echo " 参考基因组头信息修复完成!"
echo "原始文件已备份到: $BACKUP_DIR"
