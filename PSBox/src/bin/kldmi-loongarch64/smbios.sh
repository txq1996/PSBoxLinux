DIR="$(dirname "$0")"

echo "DMI Type $1:"
$DIR/dmidecode -t $1 -u |  sed -z 's/.*Header and Data://' | sed -z 's/Strings.*//' | sed -z 's/\t*//g'
$DIR/dmidecode -t $1 |  sed -z 's/.*bytes//'