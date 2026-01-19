#!/bin/bash
# Script cài đặt Zabbix Agent 2 cho CentOS 7

set -e

echo "=== Stop zabbix-agent cũ nếu có ==="
systemctl stop zabbix-agent 2>/dev/null || true
systemctl disable zabbix-agent 2>/dev/null || true

echo "=== Disable pgdg repos ==="
yum-config-manager --disable pgdg-common pgdg11 pgdg12 pgdg13 pgdg14 pgdg15 2>/dev/null || true

echo "=== Fix CentOS 7 EOL repos ==="
sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-*.repo
sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*.repo

echo "=== Cài đặt Zabbix repo ==="
rpm -iUvh https://repo.zabbix.com/zabbix/7.2/release/rhel/7/noarch/zabbix-release-latest-7.2.el7.noarch.rpm || true

echo "=== Clean và cài đặt zabbix-agent2 ==="
yum clean all
yum install -y zabbix-agent2
yum install -y zabbix-agent2-plugin-mongodb zabbix-agent2-plugin-mssql zabbix-agent2-plugin-postgresql

echo "=== Start zabbix-agent2 ==="
systemctl restart zabbix-agent2
systemctl enable zabbix-agent2

echo ""
echo "=========================================="
echo "=== VERIFY CÀI ĐẶT ==="
echo "=========================================="

echo ""
echo "--- Zabbix Agent 2 version ---"
zabbix_agent2 --version

echo ""
echo "--- Các plugin đã cài ---"
rpm -qa | grep zabbix-agent2

echo ""
echo "--- Trạng thái service ---"
systemctl status zabbix-agent2 --no-pager

echo ""
echo "--- Port 10050 đang listen ---"
ss -tlnp | grep 10050 || netstat -tlnp | grep 10050

echo ""
echo "=== Hoàn tất! ==="
