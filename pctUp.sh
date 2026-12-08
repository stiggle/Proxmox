#!/bin/bash
# Loop through all the configured LXC Containers
# Detect if they are running
# Run the configured linux versions updates 

function pctDebian {
# apt based systems 

    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "
    eval "$inSSH /usr/sbin/pct exec $inID -- apt update"
    eval "$inSSH /usr/sbin/pct exec $inID -- apt -y dist-upgrade"
    eval "$inSSH /usr/sbin/pct exec $inID -- apt -y autoremove"
}

function pctFedora {
# yum based systems

    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "
    eval "$inSSH /usr/sbin/pct exec $inID -- yum -y update"
    eval "$inSSH /usr/sbin/pct exec $inID -- yum -y autoremove" 
}

function pctSuse {
# zypper/yast based systems

    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "

    eval "$inSSH /usr/sbin/pct exec $inID -- zypper -n dist-upgrade"
}

function pctArch {
# Pacman based systems

    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "

    eval "$inSSH /usr/sbin/pct exec $inID -- pacman -Syu"
}

function pctUnknown {
# Unknown system - unable to update

    inNode=$1
    inID=$2

    echo "LXC Container $inID is an unknown type and needs to be updated manually."
}

function pctUpdate {
# Check the /etc/os-release file for the LXC OS Type

    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "

# First check the ID_LIKE field
    inLIKE=`$inSSH /usr/sbin/pct exec $inID -- grep ID_LIKE /etc/os-release | cut -c9- | sed -e 's/\"//g' | sed -e 's/rhel//g' | sed -e 's/centos//g' | sed -e 's/ //g'`

# If there is no content for ID_LIKE, check the ID field
    if [ "$inLIKE" = "" ]; then
        inLIKE=`$inSSH /usr/sbin/pct exec $inID -- grep ID= /etc/os-release | grep -v _ID= | cut -c4- | sed -e '/\"//g'` 
    fi

echo "OS: $inLIKE"
echo "#-----------"

# Run the OS specific update
    case $inLIKE in
       "debian" | "ubuntu" )
           pctDebian $inNode $inID ;;
       "rhel" | "fedora" | "centos" | "ol" | "rocky" )
           pctFedora $inNode $inID ;;
       "suse" )
           echo 
           pctSuse $inNode $inID ;;
       "arch" )
           pctArch $inNode $inID ;;
      *) 
           pctUnknown $inNode $inID ;;
    esac
}

function pctCheck {
# Check to see if the LXC is running
    inNode=$1
    inID=$2
    inSSH="/usr/bin/ssh root@$inNode "
    
    echo "#-----------"
    echo "Node:     $1"
    echo "LXC:      $2"

    inHostname=`$inSSH "/usr/bin/grep -i "hostname" /etc/pve/lxc/${inID}.conf | cut -c11- | uniq "`
    echo "HOSTNAME: $inHostname"

    inStatus=`$inSSH "/usr/sbin/pct list | grep  $inID | cut -c12-18"`
    if [ "$inStatus" = "running" ]; then
       echo "STATUS: Running"
       pctUpdate $inNode $inID
    else
       echo "STATUS:   Off"
       echo "#-----------"
    fi
}

function lxcUpdate {
    inNode=$1
    inSSH="/usr/bin/ssh root@$inNode "

    dirList=`$inSSH "/usr/bin/ls -1 /etc/pve/lxc/ | /usr/bin/sed -e 's/\.conf$//'"`

    for lxc in $dirList
    do
        pctCheck $inNode $lxc
    done
}

if [ $# -eq 1 ]
then  
   nodeList=$1
else
   nodeList=`/usr/bin/ls -1 /etc/pve/nodes/`
fi

for nodes in $nodeList
do
   lxcUpdate $nodes
done

exit;
