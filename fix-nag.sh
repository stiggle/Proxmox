!/bin/bash
# Update the system javascript library to void the subscription nag

FILETOMOD="/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js"

### 7.1 and up
sed -Ezi.backup "s/(Ext.Msg.show\(\{\s+title: gettext\('No valid sub)/void\(\{ \/\/\1/g" $FILETOMOD && systemctl restart pveproxy.service 
