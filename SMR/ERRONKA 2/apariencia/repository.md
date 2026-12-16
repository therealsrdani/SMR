
### COMANDOS INICIO
    sudo apt update
    sudo apt install git rsync -y

### CREACIÓN DE CARPETA
    sudo mkdir -p /opt/pixie
    sudo chown $USER:$USER /opt/pixie

### CLONACIÓN REPOSITORIO
    git clone https://github.com/therealsrdani/SMR.git /opt/pixie

### COPIA DE ARCHIVOS
    sudo rsync -rtv --no-owner --no-group \
    /opt/pixie/SMR/SMR/ERRONKA 2/Web 1.0/ /var/www/publica/

    sudo rsync -rtv --no-owner --no-group \
    /opt/pixie/SMR/SMR/ERRONKA 2/Intranet/ /var/www/intranet/

### ACTUALIZAR CAMBIOS EN VSC
    git add .
    git commit -m "cambios"
    git push

### ACTUALIZAR CAMBIOS EN RASPBERRY PI
    cd /opt/mi-proyecto
    git pull --ff-only

### TRAS CAMBIOS
    sudo rsync -rtv --no-owner --no-group \
    /opt/pixie/SMR/SMR/ERRONKA 2/Web 1.0/ /var/www/publica/

    sudo rsync -rtv --no-owner --no-group \
    /opt/pixie/SMR/SMR/ERRONKA 2/Intranet/ /var/www/intranet/