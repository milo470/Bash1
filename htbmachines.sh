#!/bin/bash

#Colours
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

#Variables Globales
MAIN_URL="https://htbmachines.github.io/bundle.js"
#curl -s X GET https://htbmachines.github.io/bundle.js > bundle.js

function ctrl_c(){
  echo -e "\n\n${redColour}[!] Saliendo...."
  tput cnorm
  exit 1
}
  
  
#Ctrl+c
trap ctrl_c INT

function helpPanel ()
{
  echo -e "${yellowColour}\n\n Bienvenido a la busqueda de maquinas${endColour}"
  echo -e "\n\t ${grayColour}-----PANEL DE AYUDA-------${endColour}"
  echo -e "\t ${purpleColour}u)${endColour}${grayColour}Actualizar base de maquinas y archivos necesarios${endColour}"
  echo -e "\t ${purpleColour}m)${endColour}${grayColour}Buscar por un nombre de máquina${endColour}"
  echo -e "\t ${purpleColour}i)${endColour}${grayColour}Buscar por la IP de la máquina${endColour}"
  echo -e "\t ${purpleColour}y)${endColour}${grayColour}Obtener enlace del video de resolucion de la máquina${endColour}"
  echo -e "\t ${purpleColour}d)${endColour}${grayColour}Obtener las maquinas con cierta dificultad${endColour}"
  echo -e "\t ${purpleColour}o)${endColour}${grayColour}Buscar por sistema operativo${endColour}"
  echo -e "\t ${purpleColour}h)${endColour}${grayColour}Abrir panel de ayuda${endColour}"

  
}

function updateFiles(){
  echo -e "\nRealizando comprobacion de archivos.....\n"
  sleep 1
  if [ ! -f bundle.js ]; then
    tput civis
    curl -s "$MAIN_URL" > bundle.js
    js-beautify bundle.js | sponge bundle.js
    echo -e "\nTodos los archivos fueron descargados"
    tput cnorm
  else
    tput civis
    echo -e "\nComprobando si hay actualizaciones...."
    curl -s "$MAIN_URL" > bundle_temp.js
    js-beautify bundle_temp.js | sponge bundle_temp.js
    hash_temp_file=$(md5sum bundle_temp.js | awk '{print $1}')
    hash_file=$(md5sum bundle.js | awk '{print $1}')
    #echo "Hash original $hash_file"
    #echo "Hash temporal $hash_temp_file"
    if [ "$hash_file" == "$hash_temp_file" ]; then
      echo -e "\nNo hay actualizaciones pendientes"
      rm -r bundle_temp.js
    else
      tpur civis
      echo "Hay actualizaciones"
      rm -r bundle.js
      mv bundle_temp.js bundle.js
      echo -e "\nArchivos actualizados correctamente"
      tput cnorm
    fi
    tput cnorm
  fi
  
}

function searchMachine(){
  machineName="$1"
  echo -e "${yellowColour}\n------Listando propiedades de la máquina${endColour} ${redColour}$machineName${endColour}${yellowColour}----------${endColour}\n"
  properties="$(cat bundle.js | awk "/name: \"$machineName\"/,/resuelta:/" | grep -vE "id:|sku:|resuelta" | tr -d '"' | tr -d ',' | sed 's/^ *//')"
  if [ ! "$properties" ];then
    echo -e "\nNO EXISTE LA MAQUINA ${machineName}"
  else
  echo -e "\n$properties"
  fi
}

function searchIP(){
  ipAddress="$1"
  echo -e "${yellowColour}\n------Buscando máquina por IP: ${endColour} ${redColour}$ipAddress${endColour}${yellowColour}----------${endColour}\n"
  machineName="$(cat bundle.js | grep "ip: \"$ipAddress\"" -B 3 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',')"
  if [ ! "$machineName" ];then
    echo -e "\n NO EXISTE LA MAQUINA CON LA IP ${ipAddress}"
  else
    echo "La máquina correspondiente a la IP:${ipAddress} es ${machineName}"
    searchMachine "$machineName"
  fi

  

}

function getYoutubeLink(){
  machineName="$1"
  link="$(cat bundle.js | awk "/name: \"${machineName}\"/,/resuelta:/" | grep -vE "id:|sku:|resuelta" | tr -d '"' | tr -d ',' | sed 's/^ *//' | grep youtube | awk 'NF{print $NF}')"
  if [ "$link" ];then
    echo -e "\nEl link de la resolucion es:\n${link}"
  else
    echo -e "\nLA MAQUINA ${machineName} NO EXISTE"
  fi
}

function getMachinesDifficulty(){
  difficulty="$1"
  machines="$(cat bundle.js | grep "dificultad: \"${difficulty}\"" -B 5 | grep "name:" | sed 's/^ *//' | tr -d ',' | tr -d '"' | awk 'NF{print $NF}' | column)"
  #ESTO SIRVE SI SE BUSCA LA DIFICULTAD DE UNA MAQUINA XD
  #machineName="$1"
  #difficulty="$(cat bundle.js | awk "/name: \"${machineName}\"/,/resuelta:/" | grep "dificultad: " | tr -d '"' | tr -d ',' |  sed 's/^ *//' | awk 'NF{print $NF}')"
  if [ "$machines" ]; then
    echo -e "\nLas máquinas de dificultad ${difficulty} son:\n${machines}"
  else
    echo -e "\nLA DIFICULTAD ${difficulty} NO EXISTE"
  fi
}

function getOperativeSystem(){
  opSystem=$1
  System="$(cat bundle.js | grep "so: \"${opSystem}\"" -B 4 | grep "name: " | sed 's/^ *//' | tr -d '"' | tr -d ',' | awk 'NF{print$NF}' | column)"
  if [ "$System" ]; then
    echo -e "Las máquinas con SO: ${opSystem}} son:\n${System}"
  else
    echo "No existen maquinas listadas con el SO ${opSystem}"
  fi
}

function getOsAndDifficulty(){
  difficulty="$1"
  opSystem="$2"
  fil="$(cat bundle.js | grep "\"$opSystem"\" -C 4 | grep "\"$difficulty"\" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"
  if [ "$fil" ];then
    echo -e "Las maquinas con SO: ${opSystem} y dificultad ${difficulty} son:\n${fil}"
  else
    echo "No hay maquinas con los datos especificados"
  fi
}

#Indicadores
declare -i parameter_counter=0
declare -i cont_dif=0
declare -i cont_os=0

#Esta funcion atrapa el comando que se esta estableciendo y valida, si es m busca una maquina, si es h envia al panel de ayuda
while getopts "m:hui:y:d:o:" arg; do 
  case "$arg" in
    m) machineName="$OPTARG";let parameter_counter+=1;;
    h) ;;
    u) let parameter_counter+=2;;
    i) ipAddress="$OPTARG";let parameter_counter+=3;;
    y) machineName="$OPTARG"; let parameter_counter+=4;;
    d) difficulty="$OPTARG"; cont_dif=1; let parameter_counter+=5;;
    o) opSystem="$OPTARG"; cont_os=1; let parameter_counter+=6;;
    *) ;;
  esac
done

#Valida
if [[ $parameter_counter -eq 1 ]]; then
  searchMachine "$machineName"
elif [ $parameter_counter -eq 2 ]; then
  updateFiles
elif [ $parameter_counter -eq 3 ];then
  searchIP "$ipAddress"
elif [ $parameter_counter -eq 4 ];then
  getYoutubeLink "$machineName"
elif [ $parameter_counter -eq 5 ];then
  getMachinesDifficulty "$difficulty"
elif [ $parameter_counter -eq 6 ];then
  getOperativeSystem "$opSystem"  
elif  [ $cont_dif -eq 1 ] && [ $cont_os -eq 1 ] ;then
  getOsAndDifficulty "$difficulty" "$opSystem"    
else
  helpPanel
fi
