#!/bin/bash
set -e

INPUT="$1"
OUTPUT="$2"
TEMP_DIR="temp_chr_files_$$"

echo "输入文件: $INPUT"
echo "输出文件: $OUTPUT"

# 检查输入文件
[ ! -f "$INPUT" ] && { echo "错误: 输入文件不存在"; exit 1; }

# 创建临时目录
mkdir -p "$TEMP_DIR"

# 明确定义染色体顺序
CHROM_ORDER=("chr1" "chr2" "chr3" "chr4" "chr5" "chr6" "chr7" "chr8" "chr9" "chr10" 
             "chr11" "chr12" "chr13" "chr14" "chr15" "chr16" "chr17" "chr18" "chr19" "chr20" 
             "chr21" "chr22" "chrX" "chrY")

echo "按染色体分割文件..."
for chr in "${CHROM_ORDER[@]}"; do
    output_file="$TEMP_DIR/${chr}.vcf.gz"
    echo "处理: $chr"
    
    bcftools view -r "$chr" "$INPUT" -Oz -o "$output_file" 2>/dev/null || continue
    [ -s "$output_file" ] && bcftools index "$output_file" && echo "  ✓ $chr 完成" || echo "  ⚠ $chr 无数据"
done

echo "按正确顺序合并染色体..."
concat_files=()
for chr in "${CHROM_ORDER[@]}"; do
    file="$TEMP_DIR/${chr}.vcf.gz"
    [ -f "$file" ] && concat_files+=("$file")
done

[ ${#concat_files[@]} -eq 0 ] && { echo "错误: 没有找到有效的染色体文件"; rm -rf "$TEMP_DIR"; exit 1; }

bcftools concat "${concat_files[@]}" -Oz -o "$OUTPUT"
bcftools index "$OUTPUT"

# 正确的验证方法
echo "验证最终染色体顺序:"
echo "文件中染色体出现的实际顺序:"
zcat "$OUTPUT" | grep -v '^#' | awk '!seen[$1]++' | cut -f1

echo "文件开头位置:"
zcat "$OUTPUT" | grep -v '^#' | head -3 | cut -f1-2

echo "文件结尾位置:"
zcat "$OUTPUT" | grep -v '^#' | tail -3 | cut -f1-2

# 清理
rm -rf "$TEMP_DIR"

echo "完成! 输出文件: $OUTPUT"
