#!/bin/bash
# 文件名：fix_reference_chr_names.sh
# 功能：将参考文件内部的染色体名称从数字改为chr前缀

set -e
export PATH="/home/ubuntu/anaconda3/envs/bcftools_env/bin:$PATH"

REF_DIR="/home/WBBC"
BACKUP_DIR="$REF_DIR/backup_internal_fix"

echo "开始修复参考文件内部染色体命名..."
mkdir -p "$BACKUP_DIR"

# 处理所有参考文件
for file in "$REF_DIR"/WBBC.chr*.GRCh37.vcf.gz; do
    if [ ! -f "$file" ]; then
        continue
    fi
    
    filename=$(basename "$file")
    echo "处理文件: $filename"
    
    # 备份原文件
    cp "$file" "$BACKUP_DIR/"
    cp "$file.tbi" "$BACKUP_DIR/" 2>/dev/null || true
    
    # 从文件名中提取染色体编号
    if [[ "$filename" =~ WBBC\.chr([0-9XY]+)\.GRCh37\.vcf\.gz ]]; then
        chr="${BASH_REMATCH[1]}"
        echo "检测到染色体: $chr"
        
        # 使用bcftools重命名内部染色体
        bcftools annotate --rename-chrs <(echo "$chr chr$chr") "$file" -Oz -o "${file}.fixed"
        
        # 替换原文件
        mv "${file}.fixed" "$file"
        bcftools index "$file"
        
        echo "  修复完成"
        
        # 验证
        echo "验证: $(bcftools view -H "$file" | head -1 | cut -f1)"
    else
        echo "  无法解析文件名格式"
    fi
    echo "---"
done

echo "内部染色体命名修复完成!"
