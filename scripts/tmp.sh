#!/usr/bin/env sh

dir1="/data/home/sczc640/run/yzdai/autodock/conformal/g11tog20_prepared"
dir2="/data/home/sczc640/run/yzdai/autodock/conformal/g21tog30_prepared"

count=$(
  find "$dir1" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | \
  sort | uniq | \
  comm -12 - <(
    find "$dir2" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | uniq
  ) | wc -l
)

echo "重名子文件夹数目: $count"

[ "$count" -eq 0 ] && exit 0

printf "输入 y 确认批量删除: "
read ans

if [ "$ans" = "y" ]; then
  find "$dir1" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | \
  sort | uniq | \
  comm -12 - <(
    find "$dir2" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | uniq
  ) | \
  while IFS= read -r name; do
    rm -rf "$dir2/$name"
  done
  echo "删除完成"
else
  echo "已取消"
fi
