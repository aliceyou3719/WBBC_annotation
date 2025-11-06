#!/bin/bash
# 文件名：diagnose_annotation.sh
# 修复版本

echo "检查位点匹配情况:"

# 检查样本文件前5个位点
bcftools view -H annotated_results/ZK011734696.natural_sorted_han_annotated.vcf.gz | head -5 | while read line; do
    chrom=$(echo "$line" | cut -f1)
    pos=$(echo "$line" | cut -f2)
    ref=$(echo "$line" | cut -f4)
    alt=$(echo "$line" | cut -f5)
    
    echo "检查位点: $chrom:$pos $ref>$alt"
    
    # 构建正确的参考文件路径
    ref_file="/home/WBBC/WBBC.${chrom}.GRCh37.vcf.gz"
    
    if [ -f "$ref_file" ]; then
        # 检查参考文件中是否有这个位点
        ref_info=$(bcftools view -r "${chrom}:${pos}-${pos}" "$ref_file" 2>/dev/null | grep -v '^#' | head -1)
        if [ -n "$ref_info" ]; then
            echo "  在参考文件中存在"
            echo "  参考文件INFO: $(echo $ref_info | cut -f8)"
        else
            echo "  在参考文件中不存在"
        fi
    else
        echo "  参考文件不存在: $ref_file"
    fi
    echo "---"
done
