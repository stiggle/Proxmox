#!/bin/bash
# Loop through all the cluster nodes and update the packages.


function pveUpdate {
   inID=$1

   echo ""
   echo "#--------------------#"
   echo "Host: $1"
   echo "#--------------------#"
   /usr/bin/ssh root@$1 "/usr/bin/apt-get update; /usr/bin/apt-get -y dist-upgrade; /usr/bin/apt-get -y autoremove; /usr/local/bin/fix-nag.sh"

}

dirList=`/usr/bin/ls -1 /etc/pve/nodes/`

for nodes in $dirList
do
   pveUpdate $nodes
done

exit;
