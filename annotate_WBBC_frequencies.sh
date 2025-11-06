#!/bin/bash
# 文件名：annotate_WBBC_frequencies.sh
# 功能：将样本VCF文件与参考基因组比对，添加汉族频率信息

set -e  # 遇到错误立即退出
export PATH="/home/ubuntu/anaconda3/envs/bcftools_env/bin:$PATH"

# 参数检查
if [ $# -ne 2 ]; then
    echo "用法: $0 <样本VCF.gz文件> <输出目录>"
    echo "示例: $0 22Y04046MM0.natural_sorted.vcf.gz annotated_results/"
    exit 1
fi

SAMPLE_VCF="$1"
OUTPUT_DIR="$2"
REF_DIR="/home/WBBC"  # 参考基因组目录

# 检查输入文件是否存在
if [ ! -f "$SAMPLE_VCF" ]; then
    echo "错误: 输入文件 $SAMPLE_VCF 不存在"
    exit 1
fi

# 获取样本文件名（不含扩展名）
SAMPLE_NAME=$(basename "$SAMPLE_VCF" .vcf.gz)

# 路径规范化
OUTPUT_DIR=$(echo "$OUTPUT_DIR" | sed 's:/*$::')  # 移除结尾的斜杠
OUTPUT_VCF="${OUTPUT_DIR}/${SAMPLE_NAME}_han_annotated.vcf.gz"

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

# 临时目录
TEMP_DIR="$OUTPUT_DIR/temp_${SAMPLE_NAME}"
mkdir -p "$TEMP_DIR"

echo "开始处理样本: $SAMPLE_NAME"
echo "参考基因组目录: $REF_DIR"
echo "输出目录: $OUTPUT_DIR"
echo "输出文件: $OUTPUT_VCF"

# 按染色体处理
for CHR in {1..22} X Y; do
    REF_VCF="$REF_DIR/WBBC.chr${CHR}.GRCh37.vcf.gz"
    
    if [ ! -f "$REF_VCF" ]; then
        echo "警告: 参考文件 $REF_VCF 不存在，跳过染色体 $CHR"
        continue
    fi
    
    echo "处理染色体 $CHR..."
    
    # 提取当前染色体的样本数据
    bcftools view -r "chr$CHR" "$SAMPLE_VCF" -Oz -o "$TEMP_DIR/sample_chr${CHR}.vcf.gz"
    bcftools index "$TEMP_DIR/sample_chr${CHR}.vcf.gz"
    
    # 添加汉族频率信息
    bcftools annotate -a "$REF_VCF" \
        -c "INFO/North_AF,INFO/Central_AF,INFO/South_AF,INFO/Lingnan_AF,INFO/North_AN,INFO/Central_AN,INFO/South_AN,INFO/Lingnan_AN" \
        "$TEMP_DIR/sample_chr${CHR}.vcf.gz" \
        -Oz -o "$TEMP_DIR/annotated_chr${CHR}.vcf.gz"
    
    bcftools index "$TEMP_DIR/annotated_chr${CHR}.vcf.gz"
done

# 合并所有染色体
echo "合并所有染色体..."
ANNOTATED_FILES=($TEMP_DIR/annotated_chr*.vcf.gz)

if [ ${#ANNOTATED_FILES[@]} -eq 0 ]; then
    echo "错误: 没有找到注释后的染色体文件"
    exit 1
fi

echo "合并文件到: $OUTPUT_VCF"
bcftools concat "${ANNOTATED_FILES[@]}" -Oz -o "$OUTPUT_VCF"

# 检查合并后的文件
if [ ! -f "$OUTPUT_VCF" ]; then
    echo "错误: 合并后的文件未生成: $OUTPUT_VCF"
    exit 1
fi

# 创建索引
echo "创建索引..."
bcftools index "$OUTPUT_VCF"

# 清理临时文件
rm -rf "$TEMP_DIR"

echo ""
echo "处理完成!"
echo "输出文件: $OUTPUT_VCF"
echo "索引文件: $OUTPUT_VCF.tbi"

# 验证结果
echo ""
echo "验证结果 - 查看添加的汉族频率信息:"
bcftools view -H "$OUTPUT_VCF" | \
    head -1 | \
    awk '{print $8}' | \
    tr ';' '\n' | \
    grep -E "North_AF|Central_AF|South_AF|Lingnan_AF|North_AN|Central_AN|South_AN|Lingnan_AN" | \
    head -50
