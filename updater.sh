#!/bin/bash
# Loop through all the cluster nodes and update the packages.


function pveUpdate {
   inID=$1

   echo ""
   echo "#--------------------#"
   echo "Host: $1"
   echo "#--------------------#"
   /usr/bin/ssh root@$1 "/usr/bin/apt update; /usr/bin/apt -y dist-upgrade; /usr/bin/apt -y autoremove"
   /usr/bin/ssh root@$1 /usr/bin/sed -Ezi.backup "s/(Ext.Msg.show\(\{\s+title: gettext\('No valid sub)/void\(\{ \/\/\1/g" /usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js
   /usr/bin/ssh root@$1 "/usr/bin/systemctl restart pveproxy.service"

}

dirList=`/usr/bin/ls -1 /etc/pve/nodes/`

for nodes in $dirList
do
   pveUpdate $nodes
done

exit;
