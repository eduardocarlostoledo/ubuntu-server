# Usa la versión LTS de Ubuntu como base
FROM ubuntu:24.04

# Define el puerto que SSH usará dentro del contenedor
EXPOSE 22

# Evitar prompts interactivos durante la instalación
ENV DEBIAN_FRONTEND=noninteractive

# Instala SSH, crea directorios y establece permisos
RUN apt-get update && \
    apt-get install -y openssh-server -qq && \
    mkdir -p /run/sshd && \
    # Crea la carpeta de claves SSH para root y establece permisos 700
    mkdir -p /root/.ssh && \
    chmod 700 /root/.ssh 

# Inyección de la Clave Pública SSH
# Usamos ARG para la clave (se podría omitir si la clave es fija)
# Pero es más fácil de leer así
ARG SSH_PUBLIC_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFs/QmtJdD/kJWahwiQvOCF6K0+/0J5knymNJSr0tly4 labisolglow@gmail.com"

# Escribe la clave en el archivo authorized_keys y establece permisos 600
RUN echo "$SSH_PUBLIC_KEY" > /root/.ssh/authorized_keys && \
    chmod 600 /root/.ssh/authorized_keys

# **CRUCIAL:** Permite el login como root (necesario para SSH en contenedores)
# Esto garantiza que el servidor SSH acepte la conexión 'root@...'
RUN echo "PermitRootLogin yes" >> /etc/ssh/sshd_config && \
    echo "PasswordAuthentication no" >> /etc/ssh/sshd_config

# Establece el punto de entrada para que el contenedor siempre inicie el servicio SSH
# El flag -D mantiene el proceso en primer plano, esencial para Docker
CMD ["/usr/sbin/sshd", "-D"]